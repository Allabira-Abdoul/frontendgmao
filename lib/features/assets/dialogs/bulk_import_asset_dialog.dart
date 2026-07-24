import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/daos/asset_dao.dart';
import '../adapters/driven/remote/asset_sync_service.dart';

class BulkImportAssetDialog extends StatefulWidget {
  final List<Site> availableSites;
  final String? initialSiteId;

  const BulkImportAssetDialog({
    Key? key,
    required this.availableSites,
    this.initialSiteId,
  }) : super(key: key);

  @override
  State<BulkImportAssetDialog> createState() => _BulkImportAssetDialogState();
}

class _BulkImportAssetDialogState extends State<BulkImportAssetDialog> {
  final AssetDao _assetDao = GetIt.I<AssetDao>();
  final AssetSyncService _syncService = GetIt.I<AssetSyncService>();

  String? _selectedSiteId;
  final TextEditingController _csvTextController = TextEditingController();

  List<List<dynamic>> _parsedData = [];
  bool _isParsed = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  int _successCount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialSiteId != null && widget.availableSites.any((s) => s.id == widget.initialSiteId)) {
      _selectedSiteId = widget.initialSiteId;
    } else if (widget.availableSites.isNotEmpty) {
      _selectedSiteId = widget.availableSites.first.id;
    }
  }

  @override
  void dispose() {
    _csvTextController.dispose();
    super.dispose();
  }

  String get _sampleCsvText => '''Systeme,Nom,Code,Fabricant,Modele
GSE Motorisés,ELEVATEUR A FOURCHE 7 T,XH2F001,Caterpillar,CAT-7T
GSE Motorisés,TRACTEUR AGRICOLE,XE2A001,John Deere,JD-2024
GSE Non-Motorisés,CHARIOTS A BAGAGES,XH2I001,Generic,BAG-01
GSE Motorisés,NACELLE,XE2D001,JLG,JLG-450''';

  void _copyTemplateToClipboard() {
    Clipboard.setData(ClipboardData(text: _sampleCsvText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Modèle CSV copié dans le presse-papiers !'),
        backgroundColor: AppTheme.primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _parseCsv() {
    final raw = _csvTextController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez coller ou saisir le contenu CSV.';
        _isParsed = false;
        _parsedData = [];
      });
      return;
    }

    try {
      final lines = raw.split(RegExp(r'\r?\n'));
      final List<List<dynamic>> rows = [];
      for (var line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        final delimiter = trimmed.contains(';') ? ';' : ',';
        final parts = trimmed.split(delimiter).map((e) => e.trim()).toList();
        rows.add(parts);
      }
      if (rows.isEmpty) {
        throw Exception('Le fichier CSV est vide.');
      }

      // Check header or data rows
      final dataRows = rows.where((r) => r.isNotEmpty && r.length >= 2).toList();
      
      // Filter out header row if first row has "Systeme" or "Nom"
      List<List<dynamic>> finalRows = dataRows;
      if (dataRows.isNotEmpty) {
        final firstCol = dataRows.first[0].toString().toLowerCase();
        if (firstCol.contains('system') || firstCol.contains('nom') || firstCol.contains('code')) {
          finalRows = dataRows.sublist(1);
        }
      }

      if (finalRows.isEmpty) {
        throw Exception('Aucune donnée valide trouvée dans le CSV.');
      }

      setState(() {
        _parsedData = finalRows;
        _isParsed = true;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur d\'analyse CSV: $e';
        _isParsed = false;
        _parsedData = [];
      });
    }
  }

  Future<void> _handleBulkSubmit() async {
    if (_selectedSiteId == null) {
      setState(() => _errorMessage = 'Veuillez choisir un site.');
      return;
    }
    if (_parsedData.isEmpty) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _successCount = 0;
    });

    try {
      // 1. Get existing systems for the selected site
      final existingSystems = await _assetDao.getSystemsForSite(_selectedSiteId!);
      final Map<String, String> systemNameToId = {
        for (var sys in existingSystems) sys.name.trim().toLowerCase(): sys.id
      };

      int created = 0;
      for (var row in _parsedData) {
        if (row.length < 2) continue;

        final systemName = row[0].toString().trim();
        final name = row[1].toString().trim();
        final code = row.length > 2 ? row[2].toString().trim() : '';
        final manufacturer = row.length > 3 ? row[3].toString().trim() : '';
        final model = row.length > 4 ? row[4].toString().trim() : '';

        if (name.isEmpty) continue;

        // Resolve or Create System
        String sysId = systemNameToId[systemName.toLowerCase()] ?? '';
        if (sysId.isEmpty) {
          final sysName = systemName.isNotEmpty ? systemName : 'GSE Motorisés';
          final newSys = await _syncService.createSystem(_selectedSiteId!, sysName, 'Importé via CSV');
          sysId = newSys['id'] as String;
          systemNameToId[sysName.toLowerCase()] = sysId;
        }

        // Create Asset
        await _syncService.createAsset(
          systemId: sysId,
          name: name,
          code: code,
          manufacturer: manufacturer,
          model: model,
        );
        created++;
      }

      setState(() {
        _successCount = created;
        _isSubmitting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$created équipement(s) créé(s) avec succès !'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur lors de l\'import: $e';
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
        width: 700,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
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
                          color: AppTheme.statusInfo.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.file_upload, color: AppTheme.statusInfo),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Importation en Masse (CSV)',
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
              const SizedBox(height: 16),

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

              // Site Selector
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
                              setState(() => _selectedSiteId = val);
                            }
                          },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Template Download Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.download, color: AppTheme.primaryGreen),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Modèle Fichier CSV',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Format: Systeme, Nom, Code, Fabricant, Modele',
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _copyTemplateToClipboard,
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copier Modèle CSV'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen.withOpacity(0.2),
                        foregroundColor: AppTheme.primaryGreen,
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // CSV Text Area
              const Text('Coller ou Saisir le contenu CSV', style: TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 6),
              TextField(
                controller: _csvTextController,
                maxLines: 5,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Collez ici vos lignes au format CSV...\nEx: GSE Motorisés,ELEVATEUR 7 T,XH2F001,Cat,CAT-7T',
                  hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.25),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.white10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      _csvTextController.text = _sampleCsvText;
                      _parseCsv();
                    },
                    icon: const Icon(Icons.read_more, size: 16),
                    label: const Text('Remplir avec l\'exemple'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _parseCsv,
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('Analyser & Prévisualiser'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.statusInfo,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),

              // Preview Section
              if (_isParsed && _parsedData.isNotEmpty) ...[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aperçu de la création (${_parsedData.length} éléments trouvés)',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Icon(Icons.check_circle_outline, color: AppTheme.primaryGreen, size: 18),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 180),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: SingleChildScrollView(
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(1.2),
                        1: FlexColumnWidth(2),
                        2: FlexColumnWidth(1),
                        3: FlexColumnWidth(1),
                      },
                      children: [
                        const TableRow(
                          decoration: BoxDecoration(color: Colors.white10),
                          children: [
                            Padding(padding: EdgeInsets.all(8), child: Text('Système', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Nom', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Code', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Modèle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          ],
                        ),
                        ..._parsedData.map((row) {
                          return TableRow(
                            children: [
                              Padding(padding: const EdgeInsets.all(8), child: Text(row.isNotEmpty ? row[0].toString() : '', style: const TextStyle(fontSize: 11, color: Colors.white70))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(row.length > 1 ? row[1].toString() : '', style: const TextStyle(fontSize: 11, color: Colors.white))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(row.length > 2 ? row[2].toString() : '', style: const TextStyle(fontSize: 11, color: Colors.white70))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(row.length > 4 ? row[4].toString() : '', style: const TextStyle(fontSize: 11, color: Colors.white70))),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Bottom Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: (_isSubmitting || !_isParsed || _parsedData.isEmpty) ? null : _handleBulkSubmit,
                    icon: _isSubmitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.cloud_upload),
                    label: Text(_isSubmitting ? 'Importation en cours...' : 'Importer ${_parsedData.length} Actif(s)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
