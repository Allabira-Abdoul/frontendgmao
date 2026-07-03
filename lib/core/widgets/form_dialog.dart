import 'package:flutter/material.dart';

class FormDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final bool isLoading;
  final String submitText;
  final double width;

  const FormDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onCancel,
    required this.onSubmit,
    this.isLoading = false,
    this.submitText = 'Enregistrer',
    this.width = 450,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: width,
        child: content,
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : onCancel,
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : onSubmit,
          child: isLoading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(submitText),
        ),
      ],
    );
  }
}
