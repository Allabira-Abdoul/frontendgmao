import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme.dart';
import '../../../../core/widgets/data_table_card.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../adapters/driving/state/asset_notifier.dart';
import '../domain/models/equipment_model.dart';
import '../domain/models/part_model.dart';
import '../domain/models/equipment_instance.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> with SingleTickerProviderStateMixin {
  late final AssetNotifier _notifier;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<AssetNotifier>();
    _notifier.addListener(_onChanged);
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_notifier.state == AssetState.initial) {
        _notifier.fetchAll();
      }
    });
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notifier.removeListener(_onChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _showEquipmentInstanceForm() {
    showDialog(
      context: context,
      builder: (context) => _EquipmentInstanceFormDialog(notifier: _notifier),
    );
  }

  void _showModelForm() {
    showDialog(
      context: context,
      builder: (context) => _ModelFormDialog(notifier: _notifier),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text('Assets & Inventory', style: theme.textTheme.headlineMedium),
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: theme.primaryColor,
          tabs: const [
            Tab(text: 'Physical Assets (Instances)'),
            Tab(text: 'Catalog (Models)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInstancesTab(theme),
          _buildModelsTab(theme),
        ],
      ),
    );
  }

  Widget _buildInstancesTab(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showEquipmentInstanceForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Provision Asset'),
              ),
            ],
          ),
        ),
        Expanded(
          child: DataTableCard(
            title: 'Physical Equipment Registry',
            subtitle: 'Track actual deployed machinery',
            isLoading: _notifier.state == AssetState.loading,
            errorMessage: _notifier.errorMessage,
            onRetry: _notifier.fetchAll,
            columns: const [
              DataColumn(label: Text('Code')),
              DataColumn(label: Text('Model Blueprint')),
              DataColumn(label: Text('Category')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Location')),
              DataColumn(label: Text('Purchase Date')),
            ],
            rows: _notifier.equipmentInstances.map((inst) {
              return DataRow(
                cells: [
                  DataCell(Text(inst.code, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(inst.equipmentModel?.name ?? 'Unknown Model')),
                  DataCell(Text(inst.equipmentModel?.category ?? '')),
                  DataCell(_buildStatusPill(inst.status)),
                  DataCell(Text(inst.location)),
                  DataCell(Text(DateFormat('MMM dd, yyyy').format(inst.purchaseDate))),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildModelsTab(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showModelForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Model'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DataTableCard(
                  title: 'Equipment Models',
                  subtitle: 'Machinery blueprints',
                  isLoading: _notifier.state == AssetState.loading,
                  errorMessage: _notifier.errorMessage,
                  onRetry: _notifier.fetchAll,
                  columns: const [
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('Description')),
                  ],
                  rows: _notifier.equipmentModels.map((model) {
                    return DataRow(
                      cells: [
                        DataCell(Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(model.category)),
                        DataCell(Text(model.description)),
                      ],
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: DataTableCard(
                  title: 'Part Models',
                  subtitle: 'Global spare inventory',
                  isLoading: _notifier.state == AssetState.loading,
                  errorMessage: _notifier.errorMessage,
                  onRetry: _notifier.fetchAll,
                  columns: const [
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('Spare Qty')),
                  ],
                  rows: _notifier.partModels.map((model) {
                    return DataRow(
                      cells: [
                        DataCell(Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(model.category)),
                        DataCell(Text(model.spareQuantity.toString())),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusPill(String status) {
    Color color;
    Color bgColor;

    if (status == 'OPERATIONAL' || status == 'IN_STOCK') {
      color = AppTheme.statusOnline;
      bgColor = AppTheme.statusOnlineBg;
    } else if (status == 'DOWN') {
      color = AppTheme.statusCritical;
      bgColor = AppTheme.statusCriticalBg;
    } else {
      color = Colors.grey;
      bgColor = Colors.grey.withOpacity(0.2);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Form to provision an Equipment Instance
class _EquipmentInstanceFormDialog extends StatefulWidget {
  final AssetNotifier notifier;

  const _EquipmentInstanceFormDialog({required this.notifier});

  @override
  State<_EquipmentInstanceFormDialog> createState() => _EquipmentInstanceFormDialogState();
}

class _EquipmentInstanceFormDialogState extends State<_EquipmentInstanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _code = '';
  String? _equipmentModelId;
  String _location = '';
  double _purchaseValue = 0.0;
  DateTime _purchaseDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.notifier.equipmentModels.isNotEmpty) {
      _equipmentModelId = widget.notifier.equipmentModels.first.id;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_equipmentModelId == null) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await widget.notifier.createEquipmentInstance(
        code: _code,
        equipmentModelId: _equipmentModelId!,
        location: _location,
        purchaseValue: _purchaseValue,
        purchaseDate: _purchaseDate.toIso8601String(),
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
    return FormDialog(
      title: 'Provision Equipment Instance',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Unique Tracking Code'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _code = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _equipmentModelId,
                decoration: const InputDecoration(labelText: 'Equipment Model (Blueprint)'),
                items: widget.notifier.equipmentModels.map((m) {
                  return DropdownMenuItem(value: m.id, child: Text(m.name));
                }).toList(),
                onChanged: (v) => setState(() => _equipmentModelId = v),
                validator: (v) => v == null ? 'Please select a model' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Location'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _location = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Purchase Value'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSaved: (v) => _purchaseValue = double.tryParse(v ?? '0.0') ?? 0.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Form to create a Model (Equipment or Part)
class _ModelFormDialog extends StatefulWidget {
  final AssetNotifier notifier;

  const _ModelFormDialog({required this.notifier});

  @override
  State<_ModelFormDialog> createState() => _ModelFormDialogState();
}

class _ModelFormDialogState extends State<_ModelFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _modelType = 'EQUIPMENT';
  String _name = '';
  String _category = '';
  String _description = '';
  int _spareQty = 0;
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (_modelType == 'EQUIPMENT') {
        await widget.notifier.createEquipmentModel(
          name: _name,
          category: _category,
          description: _description,
        );
      } else {
        await widget.notifier.createPartModel(
          name: _name,
          category: _category,
          spareQuantity: _spareQty,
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
    return FormDialog(
      title: 'Create Catalog Model',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _modelType,
                decoration: const InputDecoration(labelText: 'Model Type'),
                items: const [
                  DropdownMenuItem(value: 'EQUIPMENT', child: Text('Equipment Blueprint')),
                  DropdownMenuItem(value: 'PART', child: Text('Part / Spare Blueprint')),
                ],
                onChanged: (v) => setState(() => _modelType = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Model Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _category = v!,
              ),
              const SizedBox(height: 12),
              if (_modelType == 'EQUIPMENT')
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Description'),
                  onSaved: (v) => _description = v ?? '',
                ),
              if (_modelType == 'PART')
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Initial Spare Quantity'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => _spareQty = int.tryParse(v ?? '0') ?? 0,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
