import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:frontend/core/theme.dart';
import 'package:frontend/core/widgets/error_retry_widget.dart';
import 'package:frontend/features/work_orders/domain/models/work_order.dart';
import 'package:frontend/features/work_orders/adapters/driving/state/work_order_notifier.dart';

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  late final WorkOrderNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<WorkOrderNotifier>();
    _notifier.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_notifier.state == WorkOrderState.initial) {
        _notifier.fetchWorkOrders();
      }
    });
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: isDesktop ? _buildDesktopTopBar(theme) : null,
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) {
          if (_notifier.state == WorkOrderState.loading) {
            return const Center(child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
            ));
          }
          if (_notifier.state == WorkOrderState.error) {
            return ErrorRetryWidget(
              message: _notifier.errorMessage ?? 'Failed to load work orders.',
              onRetry: () => _notifier.fetchWorkOrders(),
            );
          }

          if (isDesktop) {
            return _buildDesktopKanbanBoard(theme);
          } else {
            return _buildMobileTasksList(theme);
          }
        },
      ),
    );
  }

  PreferredSizeWidget _buildDesktopTopBar(ThemeData theme) {
    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      title: Row(
        children: [
          Text(
            'Active Work Orders',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 8, color: AppTheme.primaryGreen),
                SizedBox(width: 4),
                Text('Live Sync', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
      actions: [
        Center(
          child: ElevatedButton.icon(
            onPressed: () => _showWorkOrderFormDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Order'),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 300,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search ID, Asset...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: theme.cardTheme.color,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopKanbanBoard(ThemeData theme) {
    final pending = _notifier.workOrders.where((w) => w.status == 'PENDING').toList();
    final inProgress = _notifier.workOrders.where((w) => w.status == 'IN_PROGRESS').toList();
    final completed = _notifier.workOrders.where((w) => w.status == 'COMPLETED').toList();

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildKanbanColumn('PENDING', pending, Colors.blue)),
          const SizedBox(width: 24),
          Expanded(child: _buildKanbanColumn('IN PROGRESS', inProgress, AppTheme.primaryGreen)),
          const SizedBox(width: 24),
          Expanded(child: _buildKanbanColumn('COMPLETED', completed, AppTheme.statusOnline)),
        ],
      ),
    );
  }

  Widget _buildKanbanColumn(String title, List<WorkOrder> orders, Color accentColor) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: accentColor),
                    const SizedBox(width: 8),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('${orders.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return _buildKanbanCard(orders[index], accentColor);
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildKanbanCard(WorkOrder order, Color accentColor) {
    return InkWell(
      onTap: () => _showWorkOrderFormDialog(context, order: order),
      borderRadius: BorderRadius.circular(8),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accentColor, width: 4)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('#${order.id.split('-').first.toUpperCase()}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  _buildPriorityPill(order.priority),
                ],
              ),
              const SizedBox(height: 12),
              Text(order.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.precision_manufacturing, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(child: Text('Asset: ${order.asset.name}', style: const TextStyle(color: Colors.grey, fontSize: 12), overflow: TextOverflow.ellipsis)),
                ],
              ),
              if (order.interventions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('${order.interventions.length} interventions logged', style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: OutlinedButton.icon(
                      onPressed: () => _showInterventionFormDialog(context, order),
                      icon: const Icon(Icons.handyman, size: 14),
                      label: const Text('Log Work', style: TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        minimumSize: Size.zero,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.grey),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            _formatDate(order.createdAt),
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityPill(String priority) {
    Color color;
    Color bgColor;

    switch (priority) {
      case 'CRITICAL':
        color = AppTheme.statusCritical;
        bgColor = AppTheme.statusCriticalBg;
        break;
      case 'HIGH':
        color = AppTheme.primaryGreenDark;
        bgColor = AppTheme.statusWarningBg; // approximate
        break;
      case 'MEDIUM':
        color = AppTheme.statusWarning;
        bgColor = AppTheme.statusWarningBg;
        break;
      default:
        color = Colors.grey;
        bgColor = Colors.grey.withValues(alpha: 0.2);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Text(priority, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMobileTasksList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My Tasks', style: theme.textTheme.titleLarge),
              Text('${_notifier.workOrders.length} Pending', style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _notifier.workOrders.length,
            itemBuilder: (context, index) {
              final order = _notifier.workOrders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(
                      color: order.status == 'IN_PROGRESS' ? AppTheme.primaryGreen : (order.status == 'PENDING' ? AppTheme.statusCritical : AppTheme.statusOnline),
                      width: 4,
                    )),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('WO-${order.id.split('-').first.toUpperCase()}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          _buildMobileStatusPill(order.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(order.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.precision_manufacturing, size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Asset: ${order.asset.name}', style: const TextStyle(color: Colors.grey), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (order.status == 'IN_PROGRESS')
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.timer_outlined, size: 14),
                                  SizedBox(width: 4),
                                  Text('En cours', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                            )
                          else
                            Text('Due: ${_formatDate(order.createdAt)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                          
                          ElevatedButton(
                            onPressed: () => _showWorkOrderFormDialog(context, order: order),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: order.status == 'IN_PROGRESS' ? Colors.black : Colors.white,
                              foregroundColor: order.status == 'IN_PROGRESS' ? Colors.white : Colors.black,
                              side: order.status == 'IN_PROGRESS' ? BorderSide.none : const BorderSide(color: Colors.grey),
                            ),
                            child: const Text('Update'),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMobileStatusPill(String status) {
    Color color;
    Color bgColor;

    if (status == 'IN_PROGRESS') {
      color = Colors.white;
      bgColor = AppTheme.primaryGreen;
    } else if (status == 'PENDING') {
      color = AppTheme.statusCritical;
      bgColor = Colors.transparent;
    } else {
      color = AppTheme.statusOnline;
      bgColor = Colors.transparent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Text(
        status.replaceAll('_', ' '), 
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('HH:mm').format(date);
  }

  void _showWorkOrderFormDialog(BuildContext context, {WorkOrder? order}) {
    showDialog(
      context: context,
      builder: (ctx) => _WorkOrderFormDialog(notifier: _notifier, workOrder: order),
    );
  }

  void _showInterventionFormDialog(BuildContext context, WorkOrder order) {
    showDialog(
      context: context,
      builder: (ctx) => _InterventionFormDialog(notifier: _notifier, workOrder: order),
    );
  }
}

class _WorkOrderFormDialog extends StatefulWidget {
  final WorkOrder? workOrder;
  final WorkOrderNotifier notifier;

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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _title = widget.workOrder?.title ?? '';
    _description = widget.workOrder?.description ?? '';
    _assetId = widget.workOrder?.asset.id ?? '';
    _priority = widget.workOrder?.priority ?? 'MEDIUM';
    _assignedTo = widget.workOrder?.assignedTo?.id ?? '';
    _status = widget.workOrder?.status ?? 'PENDING';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      if (widget.workOrder == null) {
        await widget.notifier.createOrder(
          title: _title,
          description: _description.isNotEmpty ? _description : null,
          assetId: _assetId,
          priority: _priority,
          assignedTo: _assignedTo.isNotEmpty ? _assignedTo : null,
        );
      } else {
        await widget.notifier.updateOrder(
          widget.workOrder!.id,
          title: _title,
          description: _description.isNotEmpty ? _description : null,
          status: _status,
          priority: _priority,
          assignedTo: _assignedTo.isNotEmpty ? _assignedTo : null,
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
      title: Text(isEdit ? 'Modifier le bon de travail' : 'Créer un bon de travail'),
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
                  decoration: const InputDecoration(labelText: 'Titre'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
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
                TextFormField(
                  initialValue: _assetId,
                  decoration: const InputDecoration(labelText: 'Asset ID (UUID)'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onSaved: (v) => _assetId = v!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _assignedTo,
                  decoration: const InputDecoration(labelText: 'Assigned To (User UUID)'),
                  onSaved: (v) => _assignedTo = v ?? '',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _priority,
                        decoration: const InputDecoration(labelText: 'Priorité'),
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
                        decoration: const InputDecoration(labelText: 'Statut'),
                        items: const [
                          DropdownMenuItem(value: 'PENDING', child: Text('En attente')),
                          DropdownMenuItem(value: 'IN_PROGRESS', child: Text('En cours')),
                          DropdownMenuItem(value: 'COMPLETED', child: Text('Terminé')),
                          DropdownMenuItem(value: 'CANCELLED', child: Text('Annulé')),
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
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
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

class _InterventionFormDialog extends StatefulWidget {
  final WorkOrder workOrder;
  final WorkOrderNotifier notifier;

  const _InterventionFormDialog({required this.workOrder, required this.notifier});

  @override
  State<_InterventionFormDialog> createState() => _InterventionFormDialogState();
}

class _InterventionFormDialogState extends State<_InterventionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _description = '';
  String _performedBy = 'c3b99db1-d419-48e0-bb15-081079d38bb1'; // Fallback
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    
    setState(() => _isLoading = true);
    try {
      await widget.notifier.logIntervention(
        widget.workOrder.id,
        description: _description,
        performedBy: _performedBy,
      );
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
    return AlertDialog(
      title: const Text('Log Intervention'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Work Description'),
                maxLines: 3,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _description = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _performedBy,
                decoration: const InputDecoration(labelText: 'Performed By (User UUID)'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _performedBy = v!,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading 
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save Intervention'),
        ),
      ],
    );
  }
}
