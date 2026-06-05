import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import '../../../../core/theme.dart';
import '../../../../core/widgets/data_table_card.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../adapters/driving/state/asset_notifier.dart';
import 'package:go_router/go_router.dart';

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
    _tabController = TabController(length: 3, vsync: this);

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
            Tab(text: 'Suppliers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInstancesTab(theme),
          _buildModelsTab(theme),
          _buildSuppliersTab(theme),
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
              DataColumn(label: Text('Actions')),
            ],
            rows: _notifier.equipmentInstances.map((inst) {
              return DataRow(
                cells: [
                  DataCell(Text(inst.code, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(inst.equipmentModel?.name ?? 'Unknown Model')),
                  DataCell(Text(inst.equipmentModel?.category ?? '')),
                  DataCell(_buildStatusPill(inst.status)),
                  DataCell(Text(inst.location)),
                  DataCell(
                    IconButton(
                      icon: const Icon(Icons.visibility, color: Colors.blue, size: 18),
                      tooltip: 'View Details',
                      onPressed: () => context.push('/assets/${inst.id}'),
                    ),
                  ),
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
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _exportPartModelsCsv,
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Export Parts Inventory'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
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
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: _notifier.equipmentModels.map((model) {
                    return DataRow(
                      cells: [
                        DataCell(Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(model.category)),
                        DataCell(Text(model.description)),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.link, color: Colors.blue, size: 18),
                            tooltip: 'Link Supplier',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => _LinkSupplierDialog(
                                  notifier: _notifier,
                                  modelId: model.id,
                                  isEquipment: true,
                                ),
                              );
                            },
                          ),
                        ),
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
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: _notifier.partModels.map((model) {
                    return DataRow(
                      cells: [
                        DataCell(Text(model.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(model.category)),
                        DataCell(Text(model.spareQuantity.toString())),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.link, color: Colors.blue, size: 18),
                            tooltip: 'Link Supplier',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => _LinkSupplierDialog(
                                  notifier: _notifier,
                                  modelId: model.id,
                                  isEquipment: false,
                                ),
                              );
                            },
                          ),
                        ),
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

  void _exportPartModelsCsv() {
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV Export is only supported on Web.')));
      return;
    }
    final header = "Name,Category,Spare Quantity\n";
    final rows = _notifier.partModels.map((m) => '"${m.name}","${m.category}",${m.spareQuantity}').join("\n");
    final csvData = header + rows;
    
    final bytes = utf8.encode(csvData);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", "part_inventory.csv")
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  Widget _buildSuppliersTab(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => _SupplierFormDialog(notifier: _notifier),
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Supplier'),
              ),
            ],
          ),
        ),
        Expanded(
          child: DataTableCard(
            title: 'Suppliers List',
            subtitle: 'Vendors and service providers',
            isLoading: _notifier.state == AssetState.loading,
            errorMessage: _notifier.errorMessage,
            onRetry: _notifier.fetchAll,
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Contact Info')),
            ],
            rows: _notifier.suppliers.map((supplier) {
              return DataRow(
                cells: [
                  DataCell(Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(supplier.contactInfo)),
                ],
              );
            }).toList(),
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

class _SupplierFormDialog extends StatefulWidget {
  final AssetNotifier notifier;

  const _SupplierFormDialog({required this.notifier});

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _contactInfo = '';
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await widget.notifier.createSupplier(name: _name, contactInfo: _contactInfo);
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
      title: 'Add Supplier',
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
                decoration: const InputDecoration(labelText: 'Supplier Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Contact Info'),
                onSaved: (v) => _contactInfo = v ?? '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkSupplierDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String modelId;
  final bool isEquipment;

  const _LinkSupplierDialog({
    required this.notifier,
    required this.modelId,
    required this.isEquipment,
  });

  @override
  State<_LinkSupplierDialog> createState() => _LinkSupplierDialogState();
}

class _LinkSupplierDialogState extends State<_LinkSupplierDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _supplierId;
  String _supplierRefCode = '';
  String _techDocRef = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.notifier.suppliers.isNotEmpty) {
      _supplierId = widget.notifier.suppliers.first.id;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_supplierId == null) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (widget.isEquipment) {
        await widget.notifier.linkSupplierToEquipmentModel(
          modelId: widget.modelId,
          supplierId: _supplierId!,
          supplierReferenceCode: _supplierRefCode,
          technicalDocReference: _techDocRef.isNotEmpty ? _techDocRef : null,
        );
      } else {
        await widget.notifier.linkSupplierToPartModel(
          modelId: widget.modelId,
          supplierId: _supplierId!,
          supplierReferenceCode: _supplierRefCode,
          technicalDocReference: _techDocRef.isNotEmpty ? _techDocRef : null,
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
    if (widget.notifier.suppliers.isEmpty) {
      return AlertDialog(
        title: const Text('No Suppliers'),
        content: const Text('Please add a supplier first before linking.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      );
    }

    return FormDialog(
      title: 'Link Supplier to Model',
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
                value: _supplierId,
                decoration: const InputDecoration(labelText: 'Supplier'),
                items: widget.notifier.suppliers.map((s) {
                  return DropdownMenuItem(value: s.id, child: Text(s.name));
                }).toList(),
                onChanged: (v) => setState(() => _supplierId = v),
                validator: (v) => v == null ? 'Please select a supplier' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Supplier Reference Code'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _supplierRefCode = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Technical Doc Reference (Optional)'),
                onSaved: (v) => _techDocRef = v ?? '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
