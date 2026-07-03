import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import '../../adapters/driving/state/maintenance_notifier.dart';

class ReportDefectDialog extends StatefulWidget {
  final String assetId;
  final String assetName;

  const ReportDefectDialog({
    super.key,
    required this.assetId,
    required this.assetName,
  });

  @override
  State<ReportDefectDialog> createState() => _ReportDefectDialogState();
}

class _ReportDefectDialogState extends State<ReportDefectDialog> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  
  Uint8List? _imageBytes;
  String? _imageName;
  final ImagePicker _picker = ImagePicker();
  late final MaintenanceNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.I<MaintenanceNotifier>();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    }
  }

  Future<void> _pickGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report Defect'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Asset: ${widget.assetName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Titre'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onSaved: (v) => _title = v!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onSaved: (v) => _description = v!,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                      onPressed: _pickImage,
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.image),
                      label: const Text('Gallery'),
                      onPressed: _pickGallery,
                    ),
                  ],
                ),
                if (_imageBytes != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: MemoryImage(_imageBytes!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ListenableBuilder(
          listenable: _notifier,
          builder: (context, _) {
            return ElevatedButton(
              onPressed: _notifier.isLoading
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        if (_imageBytes == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please attach an image as proof.')),
                          );
                          return;
                        }
                        _formKey.currentState!.save();
                        await _notifier.createDefectAlert(
                          widget.assetId,
                          _title,
                          _description,
                          _imageBytes!,
                          _imageName ?? 'image.jpg',
                        );
                        if (_notifier.error == null) {
                          if (mounted) {
                            Navigator.pop(context, true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Defect reported successfully')),
                            );
                          }
                        } else {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(_notifier.error!)),
                            );
                          }
                        }
                      }
                    },
              child: _notifier.isLoading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Submit'),
            );
          },
        ),
      ],
    );
  }
}
