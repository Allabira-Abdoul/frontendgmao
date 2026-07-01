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
import '../domain/models/part_model.dart';

import 'package:go_router/go_router.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> with SingleTickerProviderStateMixin {
  late final AssetNotifier _notifier;
  late final TabController _tabController;
  
  String _instanceSearchQuery = '';
  String _modelSearchQuery = '';
  String _supplierSearchQuery = '';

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search instances...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                  onChanged: (v) => setState(() => _instanceSearchQuery = v),
                ),
              ),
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
            rows: _notifier.equipmentInstances.where((inst) {
              if (_instanceSearchQuery.isEmpty) return true;
              final q = _instanceSearchQuery.toLowerCase();
              return inst.code.toLowerCase().contains(q) ||
                  (inst.equipmentModel?.name.toLowerCase().contains(q) ?? false) ||
                  (inst.equipmentModel?.category.toLowerCase().contains(q) ?? false) ||
                  inst.status.toLowerCase().contains(q) ||
                  inst.location.toLowerCase().contains(q);
            }).map((inst) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search models...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                  onChanged: (v) => setState(() => _modelSearchQuery = v),
                ),
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showModelForm(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Model'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _exportModelsCsv,
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export Models CSV'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  labelColor: theme.primaryColor,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: theme.primaryColor,
                  tabs: const [
                    Tab(text: 'Equipment Models'),
                    Tab(text: 'Part Models'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Equipment Models Tab
                      Padding(
                        padding: const EdgeInsets.all(16.0),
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
                          rows: _notifier.equipmentModels.where((m) {
                            if (_modelSearchQuery.isEmpty) return true;
                            final q = _modelSearchQuery.toLowerCase();
                            return m.name.toLowerCase().contains(q) ||
                                m.category.toLowerCase().contains(q) ||
                                m.description.toLowerCase().contains(q);
                          }).map((m) {
                            return DataRow(
                              cells: [
                                DataCell(Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataCell(Text(m.category)),
                                DataCell(Text(m.description)),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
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
                                              modelId: m.id,
                                              isEquipment: true,
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.orange, size: 18),
                                        tooltip: 'Edit Model',
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => _ModelFormDialog(
                                              notifier: _notifier,
                                              modelId: m.id,
                                              initialType: 'EQUIPMENT',
                                              initialName: m.name,
                                              initialCategory: m.category,
                                              initialDescription: m.description,
                                              initialPartRequirements: m.partRequirements.map((r) => {'part_model_id': r.partModelId, 'quantity': r.quantity}).toList(),
                                              initialMaintenanceRules: m.maintenanceRules.map((r) => {'rule_name': r.ruleName, 'interval_months': r.intervalMonths, 'interval_hours': r.intervalHours}).toList(),
                                            ),
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.info_outline, color: Colors.grey, size: 18),
                                        tooltip: 'View Details',
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => _ModelDetailsDialog(
                                              modelName: m.name,
                                              modelCategory: m.category,
                                              suppliers: m.suppliers,
                                              partRequirements: m.partRequirements,
                                              notifier: _notifier,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                      // Part Models Tab
                      Padding(
                        padding: const EdgeInsets.all(16.0),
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
                          rows: _notifier.partModels.where((m) {
                            if (_modelSearchQuery.isEmpty) return true;
                            final q = _modelSearchQuery.toLowerCase();
                            return m.name.toLowerCase().contains(q) ||
                                m.category.toLowerCase().contains(q);
                          }).map((m) {
                            return DataRow(
                              cells: [
                                DataCell(Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataCell(Text(m.category)),
                                DataCell(Text(m.spareQuantity.toString())),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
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
                                              modelId: m.id,
                                              isEquipment: false,
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.orange, size: 18),
                                        tooltip: 'Edit Model',
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => _ModelFormDialog(
                                              notifier: _notifier,
                                              modelId: m.id,
                                              initialType: 'PART',
                                              initialName: m.name,
                                              initialCategory: m.category,
                                              initialSpareQty: m.spareQuantity,
                                            ),
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.info_outline, color: Colors.grey, size: 18),
                                        tooltip: 'View Details',
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => _ModelDetailsDialog(
                                              modelName: m.name,
                                              modelCategory: m.category,
                                              suppliers: m.suppliers,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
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
            ),
          ),
        ),
      ],
    );
  }

  void _exportModelsCsv() {
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV Export is only supported on Web.')));
      return;
    }
    
    // Dynamically gather all global suppliers to form the dynamic columns
    final Map<String, String> supplierCols = {}; // name -> name
    for (var model in _notifier.equipmentModels) {
      for (var sup in model.suppliers) {
        supplierCols[sup.name] = sup.name;
      }
    }
    for (var model in _notifier.partModels) {
      for (var sup in model.suppliers) {
        supplierCols[sup.name] = sup.name;
      }
    }

    final supplierNames = supplierCols.keys.toList();
    
    // Aggregation of models with remaining stock (-1 for equipment), supplier reference for each column.
    final headerBuffer = StringBuffer("Model Name,Category,Remaining Stock");
    for (var s in supplierNames) {
      headerBuffer.write(',"$s (Reference)"');
    }
    headerBuffer.writeln();
    
    final buffer = StringBuffer(headerBuffer.toString());
    
    for (var model in _notifier.equipmentModels) {
      buffer.write('"${model.name}","${model.category}",-1');
      for (var s in supplierNames) {
        final supplier = model.suppliers.where((sup) => sup.name == s).firstOrNull;
        buffer.write(supplier != null ? ',"${supplier.referenceCode ?? ""}"' : ',""');
      }
      buffer.writeln();
    }
    
    for (var model in _notifier.partModels) {
      buffer.write('"${model.name}","${model.category}",${model.spareQuantity}');
      for (var s in supplierNames) {
        final supplier = model.suppliers.where((sup) => sup.name == s).firstOrNull;
        buffer.write(supplier != null ? ',"${supplier.referenceCode ?? ""}"' : ',""');
      }
      buffer.writeln();
    }
    
    final bytes = utf8.encode(buffer.toString());
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", "models_inventory.csv")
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search suppliers...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                  onChanged: (v) => setState(() => _supplierSearchQuery = v),
                ),
              ),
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
              DataColumn(label: Text('Actions')),
            ],
            rows: _notifier.suppliers.where((supplier) {
              if (_supplierSearchQuery.isEmpty) return true;
              final q = _supplierSearchQuery.toLowerCase();
              return supplier.name.toLowerCase().contains(q) ||
                  supplier.contactInfo.toLowerCase().contains(q);
            }).map((supplier) {
              return DataRow(
                cells: [
                  DataCell(Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(supplier.contactInfo)),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 18),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => _SupplierFormDialog(
                                notifier: _notifier,
                                supplierId: supplier.id,
                                initialName: supplier.name,
                                initialContact: supplier.contactInfo,
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Supplier?'),
                                content: const Text('Are you sure you want to delete this supplier?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              try {
                                await _notifier.deleteSupplier(supplier.id);
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                                }
                              }
                            }
                          },
                        ),
                      ],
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
  String? _supplierId;
  String _location = 'DLA'; // Default
  bool _isLoading = false;

  final List<Map<String, String>> _airports = [
    {'code': 'DLA', 'name': 'Douala'},
    {'code': 'NSI', 'name': 'Yaoundé'},
    {'code': 'GOU', 'name': 'Garoua'},
    {'code': 'MVR', 'name': 'Maroua'},
    {'code': 'NGE', 'name': 'Ngaoundéré'},
    {'code': 'BPC', 'name': 'Bamenda'},
    {'code': 'BTA', 'name': 'Bertoua'},
  ];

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
        supplierId: _supplierId,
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
              DropdownButtonFormField<String>(
                value: _supplierId,
                decoration: const InputDecoration(labelText: 'Purchased From (Optional)'),
                items: widget.notifier.suppliers.map((s) {
                  return DropdownMenuItem(value: s.id, child: Text(s.name));
                }).toList(),
                onChanged: (v) => setState(() => _supplierId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _location,
                decoration: const InputDecoration(labelText: 'Location'),
                items: _airports.map((a) {
                  return DropdownMenuItem(value: a['code']!, child: Text("${a['name']} (${a['code']})"));
                }).toList(),
                onChanged: (v) => setState(() => _location = v!),
                validator: (v) => v == null ? 'Please select a location' : null,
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
  final String? modelId;
  final String? initialType;
  final String? initialName;
  final String? initialCategory;
  final String? initialDescription;
  final int? initialSpareQty;
  final List<Map<String, dynamic>>? initialPartRequirements;
  final List<Map<String, dynamic>>? initialMaintenanceRules;

  const _ModelFormDialog({
    required this.notifier,
    this.modelId,
    this.initialType,
    this.initialName,
    this.initialCategory,
    this.initialDescription,
    this.initialSpareQty,
    this.initialPartRequirements,
    this.initialMaintenanceRules,
  });

  @override
  State<_ModelFormDialog> createState() => _ModelFormDialogState();
}

class _ModelFormDialogState extends State<_ModelFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _modelType;
  late String _name;
  late String _category;
  late String _description;
  late int _spareQty;
  bool _isLoading = false;
  
  // List of required parts for equipment model
  late List<Map<String, dynamic>> _partRequirements;
  late List<Map<String, dynamic>> _maintenanceRules;

  @override
  void initState() {
    super.initState();
    _modelType = widget.initialType ?? 'EQUIPMENT';
    _name = widget.initialName ?? '';
    _category = widget.initialCategory ?? '';
    _description = widget.initialDescription ?? '';
    _spareQty = widget.initialSpareQty ?? 0;
    _partRequirements = widget.initialPartRequirements != null 
        ? List<Map<String, dynamic>>.from(widget.initialPartRequirements!.map((e) => Map<String, dynamic>.from(e))) 
        : [];
    _maintenanceRules = widget.initialMaintenanceRules != null
        ? List<Map<String, dynamic>>.from(widget.initialMaintenanceRules!.map((e) => Map<String, dynamic>.from(e)))
        : [];
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (_modelType == 'EQUIPMENT') {
        if (widget.modelId != null) {
          await widget.notifier.updateEquipmentModel(
            widget.modelId!,
            name: _name,
            category: _category,
            description: _description,
            partRequirements: _partRequirements,
            maintenanceRules: _maintenanceRules,
          );
        } else {
          await widget.notifier.createEquipmentModel(
            name: _name,
            category: _category,
            description: _description,
            partRequirements: _partRequirements,
            maintenanceRules: _maintenanceRules,
          );
        }
      } else {
        if (widget.modelId != null) {
          await widget.notifier.updatePartModel(
            widget.modelId!,
            name: _name,
            category: _category,
          );
        } else {
          await widget.notifier.createPartModel(
            name: _name,
            category: _category,
            spareQuantity: _spareQty,
          );
        }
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
                onChanged: widget.modelId == null ? (v) => setState(() => _modelType = v!) : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Model Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _category = v!,
              ),
              const SizedBox(height: 12),
              if (_modelType == 'EQUIPMENT') ...[
                TextFormField(
                  initialValue: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  onSaved: (v) => _description = v ?? '',
                ),
                const SizedBox(height: 16),
                const Text('Part Requirements', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ..._partRequirements.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Map<String, dynamic> req = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            value: req['part_model_id'],
                            decoration: const InputDecoration(labelText: 'Part Model', isDense: true),
                            items: widget.notifier.partModels.map((p) {
                              return DropdownMenuItem(value: p.id, child: Text(p.name));
                            }).toList(),
                            onChanged: (v) => setState(() => _partRequirements[idx]['part_model_id'] = v),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            initialValue: req['quantity'].toString(),
                            decoration: const InputDecoration(labelText: 'Qty', isDense: true),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => _partRequirements[idx]['quantity'] = int.tryParse(v) ?? 1,
                            validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? '>0' : null,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () => setState(() => _partRequirements.removeAt(idx)),
                        )
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(() => _partRequirements.add({'part_model_id': null, 'quantity': 1})),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Part Requirement'),
                ),
                const SizedBox(height: 16),
                const Text('Maintenance Rules', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ..._maintenanceRules.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Map<String, dynamic> rule = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: rule['rule_name'],
                            decoration: const InputDecoration(labelText: 'Rule Name', isDense: true),
                            onChanged: (v) => _maintenanceRules[idx]['rule_name'] = v,
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            initialValue: rule['interval_months']?.toString() ?? '',
                            decoration: const InputDecoration(labelText: 'Months', isDense: true),
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              final val = int.tryParse(v);
                              if (val != null) _maintenanceRules[idx]['interval_months'] = val;
                              else _maintenanceRules[idx].remove('interval_months');
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            initialValue: rule['interval_hours']?.toString() ?? '',
                            decoration: const InputDecoration(labelText: 'Hours', isDense: true),
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              final val = double.tryParse(v);
                              if (val != null) _maintenanceRules[idx]['interval_hours'] = val;
                              else _maintenanceRules[idx].remove('interval_hours');
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () => setState(() => _maintenanceRules.removeAt(idx)),
                        )
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(() => _maintenanceRules.add({'rule_name': '', 'interval_months': null, 'interval_hours': null})),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Maintenance Rule'),
                ),
              ],
              if (_modelType == 'PART')
                TextFormField(
                  initialValue: _spareQty.toString(),
                  decoration: const InputDecoration(labelText: 'Initial Spare Quantity'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => _spareQty = int.tryParse(v ?? '0') ?? 0,
                  readOnly: widget.modelId != null, // Typically qty isn't edited directly this way, use consume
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
  final String? supplierId;
  final String? initialName;
  final String? initialContact;

  const _SupplierFormDialog({
    required this.notifier,
    this.supplierId,
    this.initialName,
    this.initialContact,
  });

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _contactInfo = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _name = widget.initialName ?? '';
    _contactInfo = widget.initialContact ?? '';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      if (widget.supplierId != null) {
        await widget.notifier.updateSupplier(widget.supplierId!, name: _name, contactInfo: _contactInfo);
      } else {
        await widget.notifier.createSupplier(name: _name, contactInfo: _contactInfo);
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
      title: widget.supplierId == null ? 'Add Supplier' : 'Edit Supplier',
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
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Supplier Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _contactInfo,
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

class _ModelDetailsDialog extends StatelessWidget {
  final String modelName;
  final String modelCategory;
  final List<dynamic> suppliers;
  final List<dynamic>? partRequirements;
  final AssetNotifier? notifier;

  const _ModelDetailsDialog({
    required this.modelName,
    required this.modelCategory,
    required this.suppliers,
    this.partRequirements,
    this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Model Details: $modelName'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Category: $modelCategory', style: const TextStyle(fontWeight: FontWeight.bold)),
              const Divider(),
              const Text('Suppliers:', style: TextStyle(fontWeight: FontWeight.bold)),
              if (suppliers.isEmpty) const Text('No linked suppliers.'),
              ...suppliers.map((s) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.business),
                    title: Text(s.name),
                    subtitle: Text(s.contactInfo.isNotEmpty ? s.contactInfo : 'No contact info'),
                  )),
              if (partRequirements != null && partRequirements!.isNotEmpty && notifier != null) ...[
                const Divider(),
                const Text('Part Requirements:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...partRequirements!.map((req) {
                  final partModel = notifier!.partModels.firstWhere(
                    (p) => p.id == req.partModelId,
                    orElse: () => PartModel(id: '', name: 'Unknown Part', category: ''),
                  );
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.build),
                    title: Text(partModel.name),
                    trailing: Text('Qty: ${req.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }
}
