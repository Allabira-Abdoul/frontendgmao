import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/daos/asset_dao.dart';
import '../adapters/driven/remote/asset_sync_service.dart';

class CreateAssetDialog extends StatefulWidget {
  final List<Site> availableSites;
  final String? initialSiteId;

  const CreateAssetDialog({
    Key? key,
    required this.availableSites,
    this.initialSiteId,
  }) : super(key: key);

  @override
  State<CreateAssetDialog> createState() => _CreateAssetDialogState();
}

class _CreateAssetDialogState extends State<CreateAssetDialog> {
  final _formKey = GlobalKey<FormState>();
  final AssetDao _assetDao = GetIt.I<AssetDao>();
  final AssetSyncService _syncService = GetIt.I<AssetSyncService>();

  String? _selectedSiteId;
  String? _selectedSystemId;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _manufacturerController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  // For inline creation of a system
  bool _isCreatingNewSystem = false;
  final TextEditingController _newSystemNameController = TextEditingController();

  List<System> _systems = [];
  bool _isLoadingSystems = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialSiteId != null && widget.availableSites.any((s) => s.id == widget.initialSiteId)) {
      _selectedSiteId = widget.initialSiteId;
    } else if (widget.availableSites.isNotEmpty) {
      _selectedSiteId = widget.availableSites.first.id;
    }

    if (_selectedSiteId != null) {
      _loadSystemsForSite(_selectedSiteId!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _newSystemNameController.dispose();
    super.dispose();
  }

  Future<void> _loadSystemsForSite(String siteId) async {
    setState(() {
      _isLoadingSystems = true;
      _selectedSystemId = null;
    });

    try {
      final systems = await _assetDao.getSystemsForSite(siteId);
      setState(() {
        _systems = systems;
        if (systems.isNotEmpty) {
          _selectedSystemId = systems.first.id;
        }
        _isLoadingSystems = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingSystems = false;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSiteId == null) {
      setState(() => _errorMessage = 'Veuillez sélectionner un site.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      String targetSystemId = _selectedSystemId ?? '';

      // If user is creating a new system on the fly
      if (_isCreatingNewSystem || targetSystemId.isEmpty) {
        final newSysName = _newSystemNameController.text.trim();
        if (newSysName.isEmpty) {
          throw Exception('Veuillez entrer le nom du nouveau système.');
        }

        final createdSys = await _syncService.createSystem(
          _selectedSiteId!,
          newSysName,
          'Système créé manuellement',
        );
        targetSystemId = createdSys['id'] as String;
      }

      await _syncService.createAsset(
        systemId: targetSystemId,
        name: _nameController.text.trim(),
        code: _codeController.text.trim(),
        manufacturer: _manufacturerController.text.trim(),
        model: _modelController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop(true); // Return success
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
    final isLockedSite = widget.availableSites.length <= 1;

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
                        child: const Icon(Icons.add_location_alt, color: AppTheme.primaryGreen),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Ajouter un Équipement',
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

              // Site Selection (Disabled if single site)
              const Text('Site de destination', style: TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isLockedSite ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSiteId,
                    isExpanded: true,
                    dropdownColor: AppTheme.cardDark,
                    items: widget.availableSites.map((site) {
                      return DropdownMenuItem<String>(
                        value: site.id,
                        child: Text(site.name, style: const TextStyle(color: Colors.white)),
                      );
                    }).toList(),
                    onChanged: isLockedSite
                        ? null
                        : (val) {
                            if (val != null) {
                              setState(() {
                                _selectedSiteId = val;
                              });
                              _loadSystemsForSite(val);
                            }
                          },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // System Selection / Inline Creation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Système parent', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _isCreatingNewSystem = !_isCreatingNewSystem;
                      });
                    },
                    icon: Icon(
                      _isCreatingNewSystem ? Icons.list : Icons.add,
                      size: 16,
                      color: AppTheme.primaryGreen,
                    ),
                    label: Text(
                      _isCreatingNewSystem ? 'Choisir existant' : 'Nouveau système',
                      style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              if (_isCreatingNewSystem)
                TextFormField(
                  controller: _newSystemNameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _buildInputDecoration('Nom du nouveau système (ex: GSE Motorisés)'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Requis' : null,
                )
              else if (_isLoadingSystems)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              else if (_systems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Aucun système existant sur ce site.',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isCreatingNewSystem = true;
                          });
                        },
                        child: const Text('En créer un'),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSystemId,
                      isExpanded: true,
                      dropdownColor: AppTheme.cardDark,
                      items: _systems.map((sys) {
                        return DropdownMenuItem<String>(
                          value: sys.id,
                          child: Text(sys.name, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedSystemId = val;
                        });
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Asset Fields Grid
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
                          decoration: _buildInputDecoration('Ex: ELEVATEUR A FOURCHE 7 T'),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Le nom est requis' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Code Équipement *', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _codeController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Ex: XH2F003'),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Le code est requis' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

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
                          decoration: _buildInputDecoration('Ex: CAT-7T-2024'),
                        ),
                      ],
                    ),
                  ),
                ],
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
                    onPressed: _isSubmitting ? null : _handleSubmit,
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
                        : const Text('Créer l\'Équipement'),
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
