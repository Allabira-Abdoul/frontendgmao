import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import '../domain/models/work_order.dart';
import '../adapters/driving/state/maintenance_notifier.dart';
import '../../assets/adapters/driving/state/asset_notifier.dart';
import '../../users/adapters/driving/state/user_notifier.dart';
import 'calendar_view.dart';
import '../domain/models/defect_alert.dart';

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  late final MaintenanceNotifier _notifier;
  int _viewIndex = 0; // 0 = Kanban, 1 = Calendar

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<MaintenanceNotifier>();
    _notifier.addListener(_onStateChanged);
    _notifier.fetchWorkOrders();
    _notifier.fetchDefectAlerts();
  }

  @override
  void dispose() {
    _notifier.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance & Work Orders'),
        actions: [
          ToggleButtons(
            isSelected: [_viewIndex == 0, _viewIndex == 1, _viewIndex == 2],
            onPressed: (index) {
              setState(() {
                _viewIndex = index;
              });
            },
            children: const [
              Tooltip(message: 'Kanban View', child: Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.view_kanban))),
              Tooltip(message: 'Calendar View', child: Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.calendar_month))),
              Tooltip(message: 'Defect Alerts', child: Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.warning, color: Colors.orange))),
            ],
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => _showWorkOrderFormDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('New Order'),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _notifier.fetchWorkOrders,
          ),
        ],
      ),
      body: _notifier.isLoading && _notifier.workOrders.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                if (_viewIndex == 2) {
                  return _buildDefectAlertsView();
                }
                // If width is > 800, render Desktop UI, else Mobile List
                if (constraints.maxWidth > 800) {
                  if (_viewIndex == 1) {
                    return CalendarView(
                      workOrders: _notifier.workOrders,
                      schedules: _notifier.allSchedules,
                      onWorkOrderTapped: (wo) => _showWorkOrderFormDialog(context, order: wo),
                    );
                  }
                  return _buildKanbanBoard(_notifier.workOrders);
                } else {
                  return _buildTechnicianTaskList(_notifier.workOrders);
                }
              },
            ),
    );
  }

  // --- Mobile Technician View ---
  Widget _buildTechnicianTaskList(List<WorkOrder> workOrders) {
    if (workOrders.isEmpty) {
      return const Center(child: Text('No work orders assigned.'));
    }

    // Sort: PENDING first, IN_PROGRESS second, COMPLETED last. Then by Priority.
    final priorityScore = {'CRITICAL': 4, 'HIGH': 3, 'MEDIUM': 2, 'LOW': 1};
    final sortedOrders = List<WorkOrder>.from(workOrders)..sort((a, b) {
      if (a.status == 'COMPLETED' && b.status != 'COMPLETED') return 1;
      if (a.status != 'COMPLETED' && b.status == 'COMPLETED') return -1;
      
      final pA = priorityScore[a.priority] ?? 0;
      final pB = priorityScore[b.priority] ?? 0;
      return pB.compareTo(pA); // Descending priority
    });

    return ListView.builder(
      itemCount: sortedOrders.length,
      itemBuilder: (context, index) {
        final wo = sortedOrders[index];
        final isCritical = wo.priority == 'CRITICAL';
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: isCritical ? 4 : 1,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: isCritical ? Colors.red : Colors.transparent, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(
                  Icons.warning,
                  color: isCritical ? Colors.red : Colors.grey,
                  size: 32,
                ),
                title: Text(wo.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Asset: ${wo.assetName}'),
                    Text('Status: ${wo.status}'),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right, size: 32),
                onTap: () {
                  context.push('/work-orders/${wo.id}/execute');
                },
              ),
              if (wo.status != 'COMPLETED')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/work-orders/${wo.id}/execute');
                      },
                      icon: Icon(wo.status == 'IN_PROGRESS' ? Icons.play_arrow : Icons.build),
                      label: Text(wo.status == 'IN_PROGRESS' ? 'RESUME WORK' : 'START WORK'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: wo.status == 'IN_PROGRESS' ? Colors.blue : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // --- Desktop Kanban View ---
  Widget _buildKanbanBoard(List<WorkOrder> workOrders) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildKanbanColumn('To Do', 'PENDING', workOrders)),
        Expanded(child: _buildKanbanColumn('In Progress', 'IN_PROGRESS', workOrders)),
        Expanded(child: _buildKanbanColumn('Done', 'COMPLETED', workOrders)),
      ],
    );
  }

  Widget _buildKanbanColumn(String title, String status, List<WorkOrder> workOrders) {
    final columnOrders = workOrders.where((wo) => wo.status == status).toList();

    return DragTarget<WorkOrder>(
      onAcceptWithDetails: (details) {
        final draggedOrder = details.data;
        if (draggedOrder.status != status) {
          _notifier.updateWorkOrderStatus(draggedOrder.id, status);
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty ? Colors.blue.withOpacity(0.1) : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blueGrey[800],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: Text(
                  '$title (${columnOrders.length})',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: columnOrders.length,
                  itemBuilder: (context, index) {
                    final wo = columnOrders[index];
                    return InkWell(
                      onTap: () => _showWorkOrderFormDialog(context, order: wo),
                      child: Draggable<WorkOrder>(
                        data: wo,
                        feedback: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 300,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                            child: Text(wo.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.5,
                          child: _buildKanbanCard(wo),
                        ),
                        child: _buildKanbanCard(wo),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKanbanCard(WorkOrder wo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(wo.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Asset: ${wo.assetName}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: wo.priority == 'CRITICAL' ? Colors.red : Colors.orange,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    wo.priority,
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    border: Border.all(color: Colors.blue.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    wo.type,
                    style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    border: Border.all(color: Colors.purple.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    wo.maintenanceCategory,
                    style: const TextStyle(color: Colors.purple, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showWorkOrderFormDialog(BuildContext context, {WorkOrder? order}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _WorkOrderFormDialog(notifier: _notifier, workOrder: order),
    );
  }

  // --- Defect Alerts View ---
  Widget _buildDefectAlertsView() {
    final alerts = _notifier.defectAlerts;
    if (alerts.isEmpty) {
      return const Center(child: Text('No defect alerts found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (alert.imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      alert.imageUrl,
                      width: 150,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 150,
                          height: 100,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        );
                      },
                    ),
                  )
                else
                  Container(
                    width: 150,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(alert.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Chip(
                            label: Text(alert.status, style: const TextStyle(fontSize: 12, color: Colors.white)),
                            backgroundColor: alert.status == 'PENDING' ? Colors.orange : (alert.status == 'APPROVED' ? Colors.green : Colors.red),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Asset: ${alert.assetName}', style: const TextStyle(fontWeight: FontWeight.w500)),
                      Text('Reported By: ${alert.reportedByName} at ${alert.createdAt.toString().substring(0, 16)}'),
                      const SizedBox(height: 8),
                      Text(alert.description),
                      const SizedBox(height: 16),
                      if (alert.status == 'PENDING')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => _reviewDefect(alert.id, 'REJECTED'),
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text('Reject', style: TextStyle(color: Colors.red)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _reviewDefect(alert.id, 'APPROVED'),
                              icon: const Icon(Icons.check),
                              label: const Text('Approve -> Work Order'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _reviewDefect(String id, String status) {
    showDialog(
      context: context,
      builder: (context) {
        String notes = '';
        return AlertDialog(
          title: Text(status == 'APPROVED' ? 'Approve Defect' : 'Reject Defect'),
          content: TextField(
            decoration: const InputDecoration(labelText: 'Review Notes (Optional)'),
            onChanged: (v) => notes = v,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _notifier.reviewDefectAlert(id, status, reviewNotes: notes.isNotEmpty ? notes : null);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}

class _WorkOrderFormDialog extends StatefulWidget {
  final WorkOrder? workOrder;
  final MaintenanceNotifier notifier;

  const _WorkOrderFormDialog({this.workOrder, required this.notifier});

  @override
  State<_WorkOrderFormDialog> createState() => _WorkOrderFormDialogState();
}

class _WorkOrderFormDialogState extends State<_WorkOrderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late String _assetId;
  late String _priority;
  late String _assignedTo;
  late String _status;
  late String _type;
  late String _maintenanceCategory;
  late String _maintenanceType;
  DateTime? _scheduledAt;
  bool _isMetricMeasurement = false;
  bool _isLoading = false;
  
  late AssetNotifier _assetNotifier;
  late UserNotifier _userNotifier;

  @override
  void initState() {
    super.initState();
    _assetNotifier = GetIt.I<AssetNotifier>();
    _userNotifier = GetIt.I<UserNotifier>();
    if (_assetNotifier.equipmentInstances.isEmpty) {
      _assetNotifier.fetchAll();
    }
    if (_userNotifier.users.isEmpty) {
      _userNotifier.fetchAll();
    }

    _title = widget.workOrder?.title ?? '';
    _description = widget.workOrder?.description ?? '';
    _assetId = widget.workOrder?.assetId ?? '';
    _priority = widget.workOrder?.priority ?? 'MEDIUM';
    _assignedTo = widget.workOrder?.assignedToId ?? '';
    _status = widget.workOrder?.status ?? 'PENDING';
    _type = widget.workOrder?.type ?? 'INTERVENTION';
    _maintenanceCategory = widget.workOrder?.maintenanceCategory ?? 'CORRECTIVE';
    _maintenanceType = widget.workOrder?.maintenanceType ?? 'CURATIVE';
    _scheduledAt = widget.workOrder?.scheduledAt;
    _isMetricMeasurement = widget.workOrder?.isMetricMeasurement ?? false;
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      if (widget.workOrder == null) {
        await widget.notifier.createWorkOrder(
          title: _title,
          description: _description.isNotEmpty ? _description : null,
          assetId: _assetId,
          priority: _priority,
          assignedTo: _assignedTo.isNotEmpty ? _assignedTo : null,
          type: _type,
          maintenanceCategory: _type == 'INSPECTION' ? null : _maintenanceCategory,
          maintenanceType: _type == 'INSPECTION' ? null : _maintenanceType,
          scheduledAt: _scheduledAt,
          isMetricMeasurement: _isMetricMeasurement,
        );
      } else {
        await widget.notifier.updateWorkOrder(
          widget.workOrder!.id,
          title: _title,
          description: _description.isNotEmpty ? _description : null,
          assetId: _assetId,
          priority: _priority,
          assignedTo: _assignedTo.isNotEmpty ? _assignedTo : null,
          type: _type,
          maintenanceCategory: _type == 'INSPECTION' ? null : _maintenanceCategory,
          maintenanceType: _type == 'INSPECTION' ? null : _maintenanceType,
          scheduledAt: _scheduledAt,
          isMetricMeasurement: _isMetricMeasurement,
          status: _status,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.workOrder != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Work Order' : 'Create Work Order'),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'At least 2 characters required' : null,
                  onSaved: (v) => _title = v!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  onSaved: (v) => _description = v ?? '',
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: _assetNotifier,
                  builder: (context, _) {
                    return DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: _assetId.isNotEmpty ? _assetId : null,
                      decoration: const InputDecoration(labelText: 'Asset'),
                      items: _assetNotifier.equipmentInstances.map((e) {
                        return DropdownMenuItem(value: e.id, child: Text('${e.code} - ${e.equipmentModel?.name ?? 'Unknown'}', overflow: TextOverflow.ellipsis));
                      }).toList(),
                      onChanged: (v) => setState(() => _assetId = v!),
                      onSaved: (v) => _assetId = v!,
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: _userNotifier,
                  builder: (context, _) {
                    return DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: _assignedTo.isNotEmpty ? _assignedTo : null,
                      decoration: const InputDecoration(labelText: 'Assigned To'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('None')),
                        ..._userNotifier.users.map((u) {
                          return DropdownMenuItem(value: u.id, child: Text(u.fullName, overflow: TextOverflow.ellipsis));
                        }),
                      ],
                      onChanged: (v) => setState(() => _assignedTo = v ?? ''),
                      onSaved: (v) => _assignedTo = v ?? '',
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _type,
                        decoration: const InputDecoration(labelText: 'Type'),
                        items: const [
                          DropdownMenuItem(value: 'INTERVENTION', child: Text('Intervention', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'INSPECTION', child: Text('Inspection', overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() => _type = v!),
                        onSaved: (v) => _type = v!,
                      ),
                    ),
                    if (_type != 'INSPECTION') ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: _maintenanceCategory,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: const [
                            DropdownMenuItem(value: 'CORRECTIVE', child: Text('Corrective', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'PREVENTIVE', child: Text('Preventive', overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (v) => setState(() => _maintenanceCategory = v!),
                          onSaved: (v) => _maintenanceCategory = v!,
                        ),
                      ),
                    ],
                  ],
                ),
                if (_type != 'INSPECTION') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _maintenanceType,
                    decoration: const InputDecoration(labelText: 'Maintenance Type'),
                    items: const [
                      DropdownMenuItem(value: 'PALLIATIVE', child: Text('Palliative')),
                      DropdownMenuItem(value: 'CURATIVE', child: Text('Curative')),
                      DropdownMenuItem(value: 'SYSTEMATIC', child: Text('Systematic')),
                      DropdownMenuItem(value: 'CONDITIONAL', child: Text('Conditional')),
                      DropdownMenuItem(value: 'PREDICTIVE', child: Text('Predictive')),
                    ],
                    onChanged: (v) => setState(() => _maintenanceType = v!),
                    onSaved: (v) => _maintenanceType = v!,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _scheduledAt ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            setState(() => _scheduledAt = date);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Scheduled At (Optional)'),
                          child: Text(_scheduledAt?.toString().split(' ')[0] ?? 'Select Date'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SwitchListTile(
                        title: const Text('Metric Measurement'),
                        value: _isMetricMeasurement,
                        onChanged: (v) => setState(() => _isMetricMeasurement = v),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _priority,
                        decoration: const InputDecoration(labelText: 'Priority'),
                        items: const [
                          DropdownMenuItem(value: 'LOW', child: Text('Low')),
                          DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                          DropdownMenuItem(value: 'HIGH', child: Text('High')),
                          DropdownMenuItem(value: 'CRITICAL', child: Text('Critical')),
                        ],
                        onChanged: (v) => setState(() => _priority = v!),
                        onSaved: (v) => _priority = v!,
                      ),
                    ),
                    if (isEdit) const SizedBox(width: 12),
                    if (isEdit) Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(value: 'PENDING', child: Text('Pending')),
                          DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Progress')),
                          DropdownMenuItem(value: 'COMPLETED', child: Text('Completed')),
                          DropdownMenuItem(value: 'CANCELLED', child: Text('Cancelled')),
                        ],
                        onChanged: (v) => setState(() => _status = v!),
                        onSaved: (v) => _status = v!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading 
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(isEdit ? 'Save Changes' : 'Create Order'),
        ),
      ],
    );
  }
}

