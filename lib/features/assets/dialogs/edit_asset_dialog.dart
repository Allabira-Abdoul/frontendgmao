import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme.dart';
import '../../../../core/db/app_database.dart';
import '../adapters/driven/remote/asset_sync_service.dart';

class EditAssetDialog extends StatefulWidget {
  final Asset asset;

  const EditAssetDialog({Key? key, required this.asset}) : super(key: key);

  @override
  State<EditAssetDialog> createState() => _EditAssetDialogState();
}

class _EditAssetDialogState extends State<EditAssetDialog> {
  final _formKey = GlobalKey<FormState>();
  final AssetSyncService _syncService = GetIt.I<AssetSyncService>();

  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _manufacturerController;
  late TextEditingController _modelController;
  late String _status;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.asset.name);
    _codeController = TextEditingController(text: widget.asset.code ?? '');
    _manufacturerController = TextEditingController(text: widget.asset.manufacturer ?? '');
    _modelController = TextEditingController(text: widget.asset.model ?? '');
    _status = widget.asset.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _syncService.updateAsset(
        widget.asset.id,
        name: _nameController.text.trim(),
        code: _codeController.text.trim(),
        manufacturer: _manufacturerController.text.trim(),
        model: _modelController.text.trim(),
        status: _status,
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Container(
        width: 550,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.edit, color: AppTheme.primaryGreen),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Modifier l\'Équipement',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.statusCritical.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.statusCritical.withOpacity(0.4)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppTheme.statusCritical, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Name & Code
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Nom de l\'actif *', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Ex: ELEVATEUR 7 T'),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Requis' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Code Équipement', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _codeController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Ex: XH2F001'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Manufacturer & Model
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Fabricant', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _manufacturerController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Ex: Caterpillar'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Modèle', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _modelController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Ex: CAT-7T'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Status Dropdown
              const Text('Statut de l\'équipement', style: TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _status,
                    isExpanded: true,
                    dropdownColor: AppTheme.cardDark,
                    items: const [
                      DropdownMenuItem(value: 'OPERATIONAL', child: Text('OPÉRATIONNEL', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'MAINTENANCE', child: Text('EN MAINTENANCE', style: TextStyle(color: AppTheme.statusWarning, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'DOWN', child: Text('HORS SERVICE', style: TextStyle(color: AppTheme.statusCritical, fontWeight: FontWeight.bold))),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _status = val);
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Enregistrer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
      filled: true,
      fillColor: Colors.black.withOpacity(0.2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white10),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white10),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.primaryGreen),
      ),
    );
  }
}
