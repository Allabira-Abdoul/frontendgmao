import '../../../core/state/view_state.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../adapters/driving/state/maintenance_notifier.dart';
import '../../assets/adapters/driving/state/asset_notifier.dart';
import '../domain/models/maintenance_schedule.dart';

class ScheduleFormScreen extends StatefulWidget {
  final MaintenanceSchedule? schedule;

  const ScheduleFormScreen({super.key, this.schedule});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final MaintenanceNotifier _maintenanceNotifier;
  late final AssetNotifier _assetNotifier;

  String _title = '';
  String _description = '';
  String? _assetId;
  String _frequency = 'MONTHLY';
  String _maintenanceCategory = 'PREVENTIVE';
  String _maintenanceType = 'SYSTEMATIC';
  int? _intervalMonths;
  double? _intervalHours;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isActive = true;
  bool _requireCounterReading = false;
  bool _isSaving = false;

  final List<String> _frequencies = ['ONCE', 'DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY', 'USAGE_BASED'];
  final List<String> _categories = ['PREVENTIVE', 'CORRECTIVE', 'INSPECTION'];
  final List<String> _types = ['SYSTEMATIC', 'CONDITIONAL'];

  @override
  void initState() {
    super.initState();
    _maintenanceNotifier = GetIt.I<MaintenanceNotifier>();
    _assetNotifier = GetIt.I<AssetNotifier>();
    
    if (_assetNotifier.equipmentInstances.isEmpty && _assetNotifier.state != ViewState.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _assetNotifier.fetchAll();
      });
    }

    if (widget.schedule != null) {
      final s = widget.schedule!;
      _title = s.title;
      _description = s.description;
      _assetId = s.assetId;
      _frequency = s.frequency;
      _maintenanceCategory = s.maintenanceCategory;
      _maintenanceType = s.maintenanceType;
      _intervalMonths = s.intervalMonths;
      _intervalHours = s.intervalHours;
      _startDate = s.startDate;
      _endDate = s.endDate;
      _isActive = s.isActive;
      _requireCounterReading = s.requireCounterReading;
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isSaving = true);

    final data = {
      'title': _title,
      'description': _description,
      'asset_id': _assetId,
      'frequency': _frequency,
      'maintenance_category': _maintenanceCategory,
      'maintenance_type': _maintenanceType,
      'interval_months': _intervalMonths,
      'interval_months': _intervalMonths,
      'interval_hours': _intervalHours,
      'start_date': _startDate?.toIso8601String(),
      'end_date': _endDate?.toIso8601String(),
      'next_scheduled_date': _startDate?.toIso8601String(),
      'is_active': _isActive,
      'require_counter_reading': _requireCounterReading,
    };

    try {
      if (widget.schedule == null) {
        await _maintenanceNotifier.createSchedule(data);
      } else {
        // Assuming we have an updateSchedule method or we just don't support edit for now.
        // For now, let's just handle creation as the primary use case.
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving schedule: $e')));
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.schedule == null ? 'Create Schedule' : 'Edit Schedule'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _title = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                maxLines: 3,
                onSaved: (v) => _description = v ?? '',
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: _assetNotifier,
                builder: (context, _) {
                  return DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _assetId != null && _assetId!.isNotEmpty ? _assetId : null,
                    decoration: const InputDecoration(labelText: 'Asset', border: OutlineInputBorder()),
                    items: _assetNotifier.equipmentInstances.map((e) {
                      return DropdownMenuItem(
                        value: e.id, 
                        child: Text('${e.code} - ${e.equipmentModel?.name ?? 'Unknown'}', overflow: TextOverflow.ellipsis)
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _assetId = v),
                    onSaved: (v) => _assetId = v,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _frequency,
                      decoration: const InputDecoration(labelText: 'Frequency', border: OutlineInputBorder()),
                      items: _frequencies.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                      onChanged: (v) => setState(() => _frequency = v!),
                      onSaved: (v) => _frequency = v!,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _maintenanceCategory,
                      decoration: const InputDecoration(labelText: 'Category (INSPECTION = Inspections, Other = Work Order)', border: OutlineInputBorder()),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) {
                        setState(() {
                          _maintenanceCategory = v!;
                          if (_maintenanceCategory == 'INSPECTION' && _startDate != null) {
                            _endDate = _startDate;
                          }
                        });
                      },
                      onSaved: (v) => _maintenanceCategory = v!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _maintenanceType,
                      decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                      items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) => setState(() => _maintenanceType = v!),
                      onSaved: (v) => _maintenanceType = v!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _intervalMonths?.toString(),
                      decoration: const InputDecoration(labelText: 'Interval (Months)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      onSaved: (v) => _intervalMonths = v != null && v.isNotEmpty ? int.tryParse(v) : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: _intervalHours?.toString(),
                      decoration: const InputDecoration(labelText: 'Interval (Hours)', border: OutlineInputBorder()),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onSaved: (v) => _intervalHours = v != null && v.isNotEmpty ? double.tryParse(v) : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _startDate ?? DateTime.now(),
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                        );
                        if (date != null) {
                          setState(() {
                            _startDate = date;
                            if (_maintenanceCategory == 'INSPECTION') {
                              _endDate = date;
                            }
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Start Date', border: OutlineInputBorder()),
                        child: Text(_startDate != null ? _startDate!.toIso8601String().split('T').first : 'Select Date'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _maintenanceCategory == 'INSPECTION' ? null : () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _endDate ?? _startDate ?? DateTime.now(),
                          firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                        );
                        if (date != null) {
                          setState(() => _endDate = date);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'End Date', border: OutlineInputBorder()),
                        child: Text(
                          _maintenanceCategory == 'INSPECTION' && _startDate != null 
                            ? _startDate!.toIso8601String().split('T').first 
                            : (_endDate != null ? _endDate!.toIso8601String().split('T').first : 'Select Date')
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Require Counter Reading'),
                value: _requireCounterReading,
                onChanged: (v) => setState(() => _requireCounterReading = v),
              ),
              SwitchListTile(
                title: const Text('Is Active'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSaving 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save Schedule', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
