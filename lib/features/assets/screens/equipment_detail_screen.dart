import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme.dart';
import '../adapters/driving/state/asset_notifier.dart';
import '../domain/models/equipment_instance.dart';
import '../domain/models/part_instance.dart';
import 'widgets/consume_part_dialog.dart';
import '../../maintenance/adapters/driving/state/maintenance_notifier.dart';
import '../../maintenance/domain/models/maintenance_schedule.dart';
import '../../maintenance/domain/models/counter_reading.dart';
import '../../maintenance/screens/widgets/report_defect_dialog.dart';

class EquipmentDetailScreen extends StatefulWidget {
  final String equipmentId;

  const EquipmentDetailScreen({super.key, required this.equipmentId});

  @override
  State<EquipmentDetailScreen> createState() => _EquipmentDetailScreenState();
}

class _EquipmentDetailScreenState extends State<EquipmentDetailScreen> with SingleTickerProviderStateMixin {
  late final AssetNotifier _notifier;
  EquipmentInstance? _equipment;
  bool _isLoading = true;
  String? _error;
  late final TabController _tabController;
  late final MaintenanceNotifier _maintenanceNotifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<AssetNotifier>();
    _maintenanceNotifier = GetIt.I<MaintenanceNotifier>();
    _tabController = TabController(length: 5, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final eq = await _notifier.getEquipmentInstanceDetails(widget.equipmentId);
      if (_notifier.partModels.isEmpty || _notifier.suppliers.isEmpty) {
        await _notifier.fetchAll();
      }
      await _maintenanceNotifier.fetchAssetSchedulesAndReadings(widget.equipmentId);
      
      if (mounted) {
        setState(() {
          _equipment = eq;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _equipment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error ?? 'Equipment not found', style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${_equipment!.equipmentModel?.name ?? 'Asset'} - ${_equipment!.code}'),
        backgroundColor: theme.scaffoldBackgroundColor,
        actions: [],
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: theme.primaryColor,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Installed Parts'),
            Tab(text: 'Supplier'),
            Tab(text: 'Schedules'),
            Tab(text: 'Readings'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(theme),
            _buildPartsTab(theme),
            _buildSuppliersTab(theme),
            _buildSchedulesTab(theme),
            _buildReadingsTab(theme),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => ReportDefectDialog(
              assetId: _equipment!.id,
              assetName: '${_equipment!.equipmentModel?.name} - ${_equipment!.code}',
            ),
          );
        },
        icon: const Icon(Icons.warning),
        label: const Text('Report Defect'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    return ListView(
      children: [
        _buildInfoCard(
          title: 'Details',
          children: [
            _buildInfoRow('Code', _equipment!.code),
            _buildInfoRow('Statut', _equipment!.status),
            _buildInfoRow('Emplacement', _equipment!.location, trailing: IconButton(
              icon: const Icon(Icons.edit, size: 16),
              tooltip: 'Change Location',
              onPressed: _showLocationEditDialog,
            )),
            _buildInfoRow('Purchased From', _equipment!.supplier?.name ?? 'Unknown'),
          ],
        ),
        const SizedBox(height: 16),
        if (_equipment!.equipmentModel != null)
          _buildInfoCard(
            title: 'Model Blueprint',
            children: [
              _buildInfoRow('Name', _equipment!.equipmentModel!.name),
              _buildInfoRow('Category', _equipment!.equipmentModel!.category),
              _buildInfoRow('Description', _equipment!.equipmentModel!.description),
            ],
          ),
      ],
    );
  }

  Widget _buildPartsTab(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => _InstallPartDialog(
                    notifier: _notifier,
                    equipmentInstanceId: widget.equipmentId,
                    equipmentLocation: _equipment!.location,
                    initialSupplierId: _equipment!.supplier?.id,
                  ),
                ).then((v) {
                  if (v == true) _loadData();
                });
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Install Part'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_equipment!.parts.isEmpty)
          const Expanded(child: Center(child: Text('No parts installed.')))
        else
          Expanded(
            child: ListView.builder(
              itemCount: _equipment!.parts.length,
              itemBuilder: (context, index) {
                final part = _equipment!.parts[index];
                return Card(
                  child: ListTile(
                    title: Text(part.partModel?.name ?? 'Unknown Part'),
                    subtitle: Text('S/N: ${part.serialNumber} | Loc: ${part.currentLocation}'),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => _PartDetailsDialog(part: part, notifier: _notifier),
                      );
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(part.status, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.autorenew, color: Colors.orange, size: 18),
                              tooltip: 'Replace Part',
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => _InstallPartDialog(
                                    notifier: _notifier,
                                    equipmentInstanceId: widget.equipmentId,
                                    equipmentLocation: _equipment!.location,
                                    partToReplaceId: part.id,
                                    initialSupplierId: _equipment!.supplier?.id,
                                  ),
                                ).then((v) {
                                  if (v == true) _loadData();
                                });
                              },
                            ),
                          ],
                        ),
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



  Widget _buildSuppliersTab(ThemeData theme) {
    final supplier = _equipment?.supplier;
    if (supplier == null) {
      return const Center(child: Text('No supplier linked to this equipment instance.'));
    }
    return ListView(
      children: [
        Card(
          child: ListTile(
            title: Text(supplier.name),
            subtitle: Text(supplier.contactInfo),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500))),
          Expanded(flex: 3, child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              if (trailing != null) ...[const SizedBox(width: 8), trailing]
            ],
          )),
        ],
      ),
    );
  }

  void _showLocationEditDialog() {
    String selectedLocation = _equipment!.location;
    final locations = ['DLA', 'NSI', 'GOU', 'MVR', 'NGE', 'BPC', 'BTA'];
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Update Location'),
            content: DropdownButtonFormField<String>(
              value: locations.contains(selectedLocation) ? selectedLocation : locations.first,
              items: locations.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setDialogState(() => selectedLocation = v!),
              decoration: const InputDecoration(labelText: 'Emplacement'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  setState(() => _isLoading = true);
                  try {
                    await _notifier.updateEquipmentLocation(widget.equipmentId, selectedLocation);
                    await _loadData();
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                      setState(() => _isLoading = false);
                    }
                  }
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        });
      },
    );
  }

  Widget _buildSchedulesTab(ThemeData theme) {
    return ListenableBuilder(
      listenable: _maintenanceNotifier,
      builder: (context, _) {
        final schedules = _maintenanceNotifier.assetSchedules;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showAddScheduleDialog(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Schedule'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (schedules.isEmpty)
              const Expanded(child: Center(child: Text('No maintenance schedules found.')))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final sch = schedules[index];
                    return Card(
                      child: ListTile(
                        title: Text(sch.title),
                        subtitle: Text('Frequency: ${sch.frequency} | Category: ${sch.maintenanceCategory} | Type: ${sch.maintenanceType}'),
                        trailing: Icon(sch.isActive ? Icons.check_circle : Icons.cancel, color: sch.isActive ? Colors.green : Colors.red),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildReadingsTab(ThemeData theme) {
    return ListenableBuilder(
      listenable: _maintenanceNotifier,
      builder: (context, _) {
        final readings = _maintenanceNotifier.assetReadings;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showAddReadingDialog(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Log Reading'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (readings.isEmpty)
              const Expanded(child: Center(child: Text('No counter readings found.')))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: readings.length,
                  itemBuilder: (context, index) {
                    final r = readings[index];
                    return Card(
                      child: ListTile(
                        title: Text('${r.value} ${r.unit}'),
                        subtitle: Text('Recorded at: ${DateFormat('yyyy-MM-dd HH:mm').format(r.recordedAt.toLocal())}'),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  void _showAddScheduleDialog() {
    final formKey = GlobalKey<FormState>();
    String title = '';
    String description = '';
    String frequency = 'DAILY';
    String maintenanceCategory = 'PREVENTIVE';
    String maintenanceType = 'SYSTEMATIC';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Maintenance Schedule'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Titre'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                    onSaved: (v) => title = v!,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Description (Optional)'),
                    onSaved: (v) => description = v ?? '',
                  ),
                  DropdownButtonFormField<String>(
                    value: frequency,
                    decoration: const InputDecoration(labelText: 'Frequency'),
                    items: ['ONCE', 'DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY', 'USAGE_BASED']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => frequency = v!,
                  ),
                  DropdownButtonFormField<String>(
                    value: maintenanceCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: ['PREVENTIVE', 'CORRECTIVE']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => maintenanceCategory = v!,
                  ),
                  DropdownButtonFormField<String>(
                    value: maintenanceType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: ['SYSTEMATIC', 'CONDITIONAL', 'CURATIVE', 'PALLIATIVE']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => maintenanceType = v!,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                formKey.currentState!.save();
                Navigator.pop(context);
                setState(() => _isLoading = true);
                await _maintenanceNotifier.createSchedule({
                  'asset_id': widget.equipmentId,
                  'title': title,
                  'description': description,
                  'frequency': frequency,
                  'maintenance_category': maintenanceCategory,
                  'maintenance_type': maintenanceType,
                });
                if (mounted) setState(() => _isLoading = false);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  void _showAddReadingDialog() {
    final formKey = GlobalKey<FormState>();
    double value = 0;
    String unit = 'HOURS';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log Counter Reading'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Value'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => v!.isEmpty || double.tryParse(v) == null ? 'Invalid value' : null,
                  onSaved: (v) => value = double.parse(v!),
                ),
                TextFormField(
                  initialValue: unit,
                  decoration: const InputDecoration(labelText: 'Unit (e.g. HOURS, CYCLES)'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  onSaved: (v) => unit = v!,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                formKey.currentState!.save();
                Navigator.pop(context);
                setState(() => _isLoading = true);
                await _maintenanceNotifier.createReading({
                  'asset_id': widget.equipmentId,
                  'value': value,
                  'unit': unit,
                });
                if (mounted) setState(() => _isLoading = false);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }
}

class _InstallPartDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String equipmentInstanceId;
  final String equipmentLocation;
  final String? initialSupplierId;
  final String? partToReplaceId;

  const _InstallPartDialog({
    required this.notifier, 
    required this.equipmentInstanceId,
    required this.equipmentLocation,
    this.initialSupplierId,
    this.partToReplaceId,
  });

  @override
  State<_InstallPartDialog> createState() => _InstallPartDialogState();
}

class _InstallPartDialogState extends State<_InstallPartDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _partModelId;
  String _serialNumber = '';
  String? _supplierId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.notifier.partModels.isNotEmpty) {
      _partModelId = widget.notifier.partModels.first.id;
    }
    _supplierId = widget.initialSupplierId;
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_partModelId == null) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (widget.partToReplaceId != null) {
        await widget.notifier.movePartInstance(
          partInstanceId: widget.partToReplaceId!,
          equipmentInstanceId: null,
          currentLocation: 'REPLACED',
        );
      }
      await widget.notifier.createPartInstance(
        equipmentInstanceId: widget.equipmentInstanceId,
        partModelId: _partModelId!,
        serialNumber: _serialNumber,
        currentLocation: widget.equipmentLocation,
        supplierId: _supplierId,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.notifier.partModels.isEmpty) {
      return AlertDialog(
        title: const Text('No Part Models'),
        content: const Text('Please create a part model first.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      );
    }

    return AlertDialog(
      title: Text(widget.partToReplaceId != null ? 'Replace Part' : 'Install Part'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _partModelId,
              decoration: const InputDecoration(labelText: 'Part Model'),
              items: widget.notifier.partModels.map((p) {
                return DropdownMenuItem(value: p.id, child: Text(p.name));
              }).toList(),
              onChanged: (v) => setState(() => _partModelId = v),
              validator: (v) => v == null ? 'Please select a part model' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Numéro de série'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              onSaved: (v) => _serialNumber = v!,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _supplierId,
              decoration: const InputDecoration(labelText: 'Supplier (Optional)'),
              items: widget.notifier.suppliers.map((s) {
                return DropdownMenuItem(value: s.id, child: Text(s.name));
              }).toList(),
              onChanged: (v) => setState(() => _supplierId = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading 
              ? const CircularProgressIndicator() 
              : Text(widget.partToReplaceId != null ? 'Replace' : 'Install'),
        ),
      ],
    );
  }
}



class _PartDetailsDialog extends StatelessWidget {
  final PartInstance part;
  final AssetNotifier notifier;

  const _PartDetailsDialog({required this.part, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Part: ${part.partModel?.name ?? 'Unknown'}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Serial Number: ${part.serialNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Status: ${part.status}'),
            const SizedBox(height: 8),
            Text('Current Location: ${part.currentLocation}'),
            if (part.supplier != null) ...[
              const SizedBox(height: 8),
              Text('Supplier: ${part.supplier!.name}'),
            ],
            const Divider(),
            const Text('Model Info', style: TextStyle(fontWeight: FontWeight.bold)),
            if (part.partModel != null) ...[
              Text('Category: ${part.partModel!.category}'),
            ] else
              const Text('No model details available.'),
            const SizedBox(height: 16),
            Center(
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }
}

