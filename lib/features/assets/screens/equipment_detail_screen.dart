import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme.dart';
import '../adapters/driving/state/asset_notifier.dart';
import '../domain/models/equipment_instance.dart';
import '../domain/models/measurement.dart';
import 'widgets/ingest_measurement_dialog.dart';

class EquipmentDetailScreen extends StatefulWidget {
  final String equipmentId;

  const EquipmentDetailScreen({super.key, required this.equipmentId});

  @override
  State<EquipmentDetailScreen> createState() => _EquipmentDetailScreenState();
}

class _EquipmentDetailScreenState extends State<EquipmentDetailScreen> with SingleTickerProviderStateMixin {
  late final AssetNotifier _notifier;
  EquipmentInstance? _equipment;
  List<Measurement> _measurements = [];
  bool _isLoading = true;
  String? _error;
  String? _selectedMetricName;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<AssetNotifier>();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final eq = await _notifier.getEquipmentInstanceDetails(widget.equipmentId);
      final meas = await _notifier.getEquipmentMeasurements(widget.equipmentId);
      
      if (mounted) {
        setState(() {
          _equipment = eq;
          _measurements = meas;
          if (_measurements.isNotEmpty && _selectedMetricName == null) {
            _selectedMetricName = _measurements.first.metricName;
          }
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

  void _showIngestMeasurementDialog() async {
    final result = await showDialog(
      context: context,
      builder: (context) => IngestMeasurementDialog(
        notifier: _notifier,
        equipmentInstanceId: widget.equipmentId,
      ),
    );
    if (result == true) {
      _loadData(); // Reload to get new measurement
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _equipment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: theme.primaryColor,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Installed Parts'),
            Tab(text: 'Telemetry (Measurements)'),
            Tab(text: 'Suppliers'),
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
            _buildTelemetryTab(theme),
            _buildSuppliersTab(theme),
          ],
        ),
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
            _buildInfoRow('Status', _equipment!.status),
            _buildInfoRow('Location', _equipment!.location),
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
                  ),
                ).then((res) {
                  if (res == true) _loadData();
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
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(part.status, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.compare_arrows, color: Colors.blue),
                          tooltip: 'Move Part',
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => _MovePartDialog(
                                notifier: _notifier,
                                partInstanceId: part.id,
                                currentEquipmentId: widget.equipmentId,
                                currentLocation: part.currentLocation,
                              ),
                            ).then((res) {
                              if (res == true) _loadData();
                            });
                          },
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

  Widget _buildTelemetryTab(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton.icon(
              onPressed: _showIngestMeasurementDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Log Measurement'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_measurements.isEmpty)
          const Expanded(child: Center(child: Text('No telemetry data available.')))
        else
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildChart(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChart() {
    // Group measurements by metric name
    final grouped = <String, List<Measurement>>{};
    for (var m in _measurements) {
      grouped.putIfAbsent(m.metricName, () => []).add(m);
    }

    if (grouped.isEmpty) return const SizedBox();

    final metrics = grouped.keys.toList();
    if (_selectedMetricName == null || !metrics.contains(_selectedMetricName)) {
      _selectedMetricName = metrics.first;
    }

    final data = grouped[_selectedMetricName!]!;
    data.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    final spots = data.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.value);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<String>(
          value: _selectedMetricName,
          items: metrics.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
          onChanged: (val) {
            setState(() {
              _selectedMetricName = val;
            });
          },
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LineChart(
            LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppTheme.primaryGreen,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                ),
              ],
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 && value.toInt() < data.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(DateFormat('MM/dd').format(data[value.toInt()].recordedAt), style: const TextStyle(fontSize: 10)),
                        );
                      }
                      return const SizedBox();
                    },
                    reservedSize: 30,
                  ),
                ),
              ),
              borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.withOpacity(0.2))),
              gridData: const FlGridData(show: true),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuppliersTab(ThemeData theme) {
    final suppliers = _equipment?.equipmentModel?.suppliers ?? [];
    if (suppliers.isEmpty) {
      return const Center(child: Text('No suppliers linked to this equipment model.'));
    }
    return ListView.builder(
      itemCount: suppliers.length,
      itemBuilder: (context, index) {
        final supplier = suppliers[index];
        return Card(
          child: ListTile(
            title: Text(supplier.name),
            subtitle: Text(supplier.contactInfo),
          ),
        );
      },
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500))),
          Expanded(flex: 3, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _InstallPartDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String equipmentInstanceId;

  const _InstallPartDialog({required this.notifier, required this.equipmentInstanceId});

  @override
  State<_InstallPartDialog> createState() => _InstallPartDialogState();
}

class _InstallPartDialogState extends State<_InstallPartDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _partModelId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.notifier.partModels.isNotEmpty) {
      _partModelId = widget.notifier.partModels.first.id;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_partModelId == null) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await widget.notifier.createPartInstance(
        equipmentInstanceId: widget.equipmentInstanceId,
        partModelId: _partModelId!,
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
      title: const Text('Install Part'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _partModelId,
              decoration: const InputDecoration(labelText: 'Part Model'),
              items: widget.notifier.partModels.map((m) {
                return DropdownMenuItem(value: m.id, child: Text(m.name));
              }).toList(),
              onChanged: (v) => setState(() => _partModelId = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator() : const Text('Install'),
        ),
      ],
    );
  }
}

class _MovePartDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String partInstanceId;
  final String currentEquipmentId;
  final String currentLocation;

  const _MovePartDialog({
    required this.notifier,
    required this.partInstanceId,
    required this.currentEquipmentId,
    required this.currentLocation,
  });

  @override
  State<_MovePartDialog> createState() => _MovePartDialogState();
}

class _MovePartDialogState extends State<_MovePartDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _moveToAnotherEq = false;
  String? _targetEqId;
  late String _newLocation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _newLocation = widget.currentLocation;
    final otherEqs = widget.notifier.equipmentInstances.where((e) => e.id != widget.currentEquipmentId).toList();
    if (otherEqs.isNotEmpty) {
      _targetEqId = otherEqs.first.id;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await widget.notifier.movePartInstance(
        partInstanceId: widget.partInstanceId,
        equipmentInstanceId: _moveToAnotherEq ? _targetEqId : widget.currentEquipmentId,
        currentLocation: _newLocation,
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
    final otherEqs = widget.notifier.equipmentInstances.where((e) => e.id != widget.currentEquipmentId).toList();

    return AlertDialog(
      title: const Text('Move Part'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Move to another Equipment'),
              value: _moveToAnotherEq,
              onChanged: (v) {
                setState(() => _moveToAnotherEq = v);
              },
            ),
            if (_moveToAnotherEq) ...[
              if (otherEqs.isEmpty)
                const Text('No other equipment available.', style: TextStyle(color: Colors.red))
              else
                DropdownButtonFormField<String>(
                  value: _targetEqId,
                  decoration: const InputDecoration(labelText: 'Target Equipment'),
                  items: otherEqs.map((e) {
                    return DropdownMenuItem(value: e.id, child: Text(e.code));
                  }).toList(),
                  onChanged: (v) => setState(() => _targetEqId = v),
                ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              initialValue: _newLocation,
              decoration: const InputDecoration(labelText: 'New Location'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              onSaved: (v) => _newLocation = v!,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator() : const Text('Move'),
        ),
      ],
    );
  }
}

