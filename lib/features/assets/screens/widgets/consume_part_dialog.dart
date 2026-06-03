import 'package:flutter/material.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../adapters/driving/state/asset_notifier.dart';

class ConsumePartDialog extends StatefulWidget {
  final AssetNotifier notifier;

  const ConsumePartDialog({super.key, required this.notifier});

  @override
  State<ConsumePartDialog> createState() => _ConsumePartDialogState();
}

class _ConsumePartDialogState extends State<ConsumePartDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _partModelId;
  int _quantity = 1;
  String _notes = '';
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
      await widget.notifier.consumePart(
        partModelId: _partModelId!,
        quantity: _quantity,
        notes: _notes,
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
      title: 'Consume Part / Spare',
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
                value: _partModelId,
                decoration: const InputDecoration(labelText: 'Part Model'),
                items: widget.notifier.partModels.map((m) {
                  return DropdownMenuItem(value: m.id, child: Text('${m.name} (${m.spareQuantity} in stock)'));
                }).toList(),
                onChanged: (v) => setState(() => _partModelId = v),
                validator: (v) => v == null ? 'Please select a part' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Quantity to Consume'),
                keyboardType: TextInputType.number,
                initialValue: '1',
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (int.tryParse(v) == null || int.parse(v) < 1) return 'Must be >= 1';
                  return null;
                },
                onSaved: (v) => _quantity = int.parse(v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Notes (Optional)'),
                maxLines: 2,
                onSaved: (v) => _notes = v ?? '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
