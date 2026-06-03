import 'package:flutter/material.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../adapters/driving/state/asset_notifier.dart';

class IngestMeasurementDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String equipmentInstanceId;

  const IngestMeasurementDialog({
    super.key, 
    required this.notifier, 
    required this.equipmentInstanceId,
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

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await widget.notifier.ingestMeasurement(
        equipmentInstanceId: widget.equipmentInstanceId,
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
              TextFormField(
                decoration: const InputDecoration(labelText: 'Metric Name (e.g. Temperature, Pressure)'),
                initialValue: _metricName,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _metricName = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Value'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => v == null || v.isEmpty || double.tryParse(v) == null ? 'Invalid number' : null,
                onSaved: (v) => _value = double.parse(v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Unit (e.g. C, psi, rpm)'),
                initialValue: _unit,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _unit = v!,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
