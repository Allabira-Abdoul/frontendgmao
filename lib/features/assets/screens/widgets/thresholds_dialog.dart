import 'package:flutter/material.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../adapters/driving/state/asset_notifier.dart';
import '../../domain/models/threshold.dart';

class ThresholdsDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final String title;
  final List<MetricThreshold> initialThresholds;
  final String? equipmentModelId;
  final String? partModelId;
  final String? equipmentInstanceId;
  final String? partInstanceId;

  const ThresholdsDialog({
    super.key,
    required this.notifier,
    required this.title,
    required this.initialThresholds,
    this.equipmentModelId,
    this.partModelId,
    this.equipmentInstanceId,
    this.partInstanceId,
  });

  @override
  State<ThresholdsDialog> createState() => _ThresholdsDialogState();
}

class _ThresholdsDialogState extends State<ThresholdsDialog> {
  late List<MetricThreshold> _thresholds;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _thresholds = List.from(widget.initialThresholds);
  }

  void _addOrEditThreshold([MetricThreshold? threshold]) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => _ThresholdFormDialog(
        notifier: widget.notifier,
        thresholdToEdit: threshold,
        equipmentModelId: widget.equipmentModelId,
        partModelId: widget.partModelId,
        equipmentInstanceId: widget.equipmentInstanceId,
        partInstanceId: widget.partInstanceId,
      ),
    );

    if (result == true) {
      if (mounted) Navigator.pop(context, true); // Close ThresholdsDialog and refresh parent
    }
  }

  void _deleteThreshold(MetricThreshold threshold) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Threshold?'),
        content: const Text('Are you sure you want to delete this threshold?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await widget.notifier.deleteMetricThreshold(threshold.id);
        setState(() {
          _thresholds.removeWhere((t) => t.id == threshold.id);
          _isLoading = false;
        });
        if (mounted) Navigator.pop(context, true); // Refresh parent
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Thresholds: ${widget.title}'),
      content: SizedBox(
        width: 500,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _thresholds.isEmpty
                ? const Text('No thresholds configured.')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: _thresholds.length,
                    itemBuilder: (context, index) {
                      final t = _thresholds[index];
                      final minStr = t.minValue != null ? 'Min: ${t.minValue}' : '';
                      final maxStr = t.maxValue != null ? 'Max: ${t.maxValue}' : '';
                      final bounds = [minStr, maxStr].where((s) => s.isNotEmpty).join(' | ');

                      return ListTile(
                        title: Text(t.metricName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Unit: ${t.unit} | $bounds'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _addOrEditThreshold(t),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteThreshold(t),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ElevatedButton.icon(
          onPressed: () => _addOrEditThreshold(),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Threshold'),
        ),
      ],
    );
  }
}

class _ThresholdFormDialog extends StatefulWidget {
  final AssetNotifier notifier;
  final MetricThreshold? thresholdToEdit;
  final String? equipmentModelId;
  final String? partModelId;
  final String? equipmentInstanceId;
  final String? partInstanceId;

  const _ThresholdFormDialog({
    required this.notifier,
    this.thresholdToEdit,
    this.equipmentModelId,
    this.partModelId,
    this.equipmentInstanceId,
    this.partInstanceId,
  });

  @override
  State<_ThresholdFormDialog> createState() => _ThresholdFormDialogState();
}

class _ThresholdFormDialogState extends State<_ThresholdFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String _metricName = '';
  String _unit = '';
  double? _minValue;
  double? _maxValue;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.thresholdToEdit != null) {
      _metricName = widget.thresholdToEdit!.metricName;
      _unit = widget.thresholdToEdit!.unit;
      _minValue = widget.thresholdToEdit!.minValue;
      _maxValue = widget.thresholdToEdit!.maxValue;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_minValue == null && _maxValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please specify at least min or max value')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (widget.thresholdToEdit != null) {
        await widget.notifier.updateMetricThreshold(
          widget.thresholdToEdit!.id,
          metricName: _metricName,
          unit: _unit,
          minValue: _minValue,
          maxValue: _maxValue,
        );
      } else {
        await widget.notifier.createMetricThreshold(
          metricName: _metricName,
          unit: _unit,
          minValue: _minValue,
          maxValue: _maxValue,
          equipmentModelId: widget.equipmentModelId,
          partModelId: widget.partModelId,
          equipmentInstanceId: widget.equipmentInstanceId,
          partInstanceId: widget.partInstanceId,
        );
      }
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
    return FormDialog(
      title: widget.thresholdToEdit == null ? 'Add Threshold' : 'Edit Threshold',
      isLoading: _isLoading,
      onCancel: () => Navigator.pop(context, false),
      onSubmit: _submit,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _metricName,
                decoration: const InputDecoration(labelText: 'Metric Name (e.g., Temperature)'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _metricName = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _unit,
                decoration: const InputDecoration(labelText: 'Unit (e.g., °C)'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => _unit = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _minValue?.toString(),
                decoration: const InputDecoration(labelText: 'Min Value (Optional)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _minValue = v != null && v.isNotEmpty ? double.tryParse(v) : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _maxValue?.toString(),
                decoration: const InputDecoration(labelText: 'Max Value (Optional)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _maxValue = v != null && v.isNotEmpty ? double.tryParse(v) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
