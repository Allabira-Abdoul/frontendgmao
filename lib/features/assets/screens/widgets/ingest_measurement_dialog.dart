import 'package:flutter/material.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../adapters/driving/state/asset_notifier.dart';
import '../../domain/models/threshold.dart';

class IngestMeasurementDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String? equipmentInstanceId;
  final String? partInstanceId;
  final List<MetricThreshold> predefinedThresholds;

  const IngestMeasurementDialog({
    super.key, 
    required this.notifier, 
    this.equipmentInstanceId,
    this.partInstanceId,
    this.predefinedThresholds = const [],
  });

  @override
  State<IngestMeasurementDialog> createState() => _IngestMeasurementDialogState();
}

class _IngestMeasurementDialogState extends State<IngestMeasurementDialog> {
  final _formKey = GlobalKey<FormState>();
  String _metricName = 'Temperature';
  double _value = 0.0;
  String _unit = 'C';
  bool _isLoading = false;
  bool _useCustom = false;

  @override
  void initState() {
    super.initState();
    if (widget.predefinedThresholds.isNotEmpty) {
      _metricName = widget.predefinedThresholds.first.metricName;
      _unit = widget.predefinedThresholds.first.unit;
      _useCustom = false;
    } else {
      _useCustom = true;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await widget.notifier.ingestMeasurement(
        equipmentInstanceId: widget.equipmentInstanceId,
        partInstanceId: widget.partInstanceId,
        metricName: _metricName,
        value: _value,
        unit: _unit,
      );
      if (mounted) Navigator.pop(context, true); // return true on success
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
      title: 'Manual Telemetry Log',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.predefinedThresholds.isNotEmpty)
                SwitchListTile(
                  title: const Text('Custom Metric'),
                  value: _useCustom,
                  onChanged: (v) => setState(() => _useCustom = v),
                ),
              if (!_useCustom && widget.predefinedThresholds.isNotEmpty)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Select Metric'),
                  value: _metricName,
                  items: widget.predefinedThresholds.map((t) {
                    return DropdownMenuItem(
                      value: t.metricName,
                      child: Text('${t.metricName} (${t.unit})'),
                    );
                  }).toList(),
                  onChanged: (v) {
                    setState(() {
                      _metricName = v!;
                      _unit = widget.predefinedThresholds.firstWhere((t) => t.metricName == v).unit;
                    });
                  },
                ),
              if (_useCustom) ...[
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Metric Name (e.g. Temperature, Pressure)'),
                  initialValue: _metricName,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onSaved: (v) => _metricName = v!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Unit (e.g. C, psi, rpm)'),
                  initialValue: _unit,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onSaved: (v) => _unit = v!,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Value'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => v == null || v.isEmpty || double.tryParse(v) == null ? 'Invalid number' : null,
                onSaved: (v) => _value = double.parse(v!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
