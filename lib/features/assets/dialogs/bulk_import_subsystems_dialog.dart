import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme.dart';
import '../../../../core/db/daos/asset_dao.dart';
import '../adapters/driven/remote/asset_sync_service.dart';

class BulkImportSubsystemsDialog extends StatefulWidget {
  final String? targetAssetId;
  final String? targetAssetCode;
  final String? targetAssetName;

  const BulkImportSubsystemsDialog({
    Key? key,
    this.targetAssetId,
    this.targetAssetCode,
    this.targetAssetName,
  }) : super(key: key);

  @override
  State<BulkImportSubsystemsDialog> createState() => _BulkImportSubsystemsDialogState();
}

class _BulkImportSubsystemsDialogState extends State<BulkImportSubsystemsDialog> {
  final AssetDao _assetDao = GetIt.I<AssetDao>();
  final AssetSyncService _syncService = GetIt.I<AssetSyncService>();

  final TextEditingController _csvTextController = TextEditingController();

  List<List<dynamic>> _parsedData = [];
  bool _isParsed = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _csvTextController.dispose();
    super.dispose();
  }

  String get _sampleCsvText {
    final code = widget.targetAssetCode ?? 'XH2F001';
    return '''CodeEquipement,SousSysteme,Criticite,Composant,NumeroSerie
$code,Moteur,HIGH,Injecteur Principal,SN-INJ-001
$code,Hydraulique,MEDIUM,Filtre Hydraulique,SN-FIL-002
$code,Train Roulant,MEDIUM,Pneu Avant Gauche,SN-PNEU-99''';
  }

  void _copyTemplateToClipboard() {
    Clipboard.setData(ClipboardData(text: _sampleCsvText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Modèle Sous-systèmes & Composants copié !'),
        backgroundColor: AppTheme.primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _parseCsv() {
    final raw = _csvTextController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez coller le contenu CSV.';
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

      // Filter out header row
      List<List<dynamic>> finalRows = rows;
      if (rows.isNotEmpty) {
        final firstCol = rows.first[0].toString().toLowerCase();
        if (firstCol.contains('code') || firstCol.contains('equipement') || firstCol.contains('sous') || firstCol.contains('system')) {
          finalRows = rows.sublist(1);
        }
      }

      if (finalRows.isEmpty) {
        throw Exception('Aucune ligne valide trouvée dans le CSV.');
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
    if (_parsedData.isEmpty) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      // Load all assets from local DB to match by Code or ID
      final allAssets = await _assetDao.getAllAssets();
      final Map<String, String> assetCodeToId = {
        for (var a in allAssets) (a.code ?? '').trim().toLowerCase(): a.id,
      };

      // Cache subsystems per asset
      final Map<String, String> subKeyToId = {}; // "assetId_subName" -> subId

      int countComponents = 0;
      int countSubsystems = 0;

      for (var row in _parsedData) {
        if (row.isEmpty) continue;

        String assetCode = '';
        String subName = '';
        String criticality = 'MEDIUM';
        String compName = '';
        String serialNumber = '';

        // Check column count: 5 columns (Code, Sub, Crit, Comp, SN) or 4 columns (Sub, Crit, Comp, SN)
        if (row.length >= 5) {
          assetCode = row[0].toString().trim().toLowerCase();
          subName = row[1].toString().trim();
          criticality = row[2].toString().trim().toUpperCase();
          compName = row[3].toString().trim();
          serialNumber = row[4].toString().trim();
        } else if (row.length == 4) {
          // If 4 columns provided, use targetAssetCode if available
          assetCode = (widget.targetAssetCode ?? '').toLowerCase();
          subName = row[0].toString().trim();
          criticality = row[1].toString().trim().toUpperCase();
          compName = row[2].toString().trim();
          serialNumber = row[3].toString().trim();
        } else if (row.length >= 2) {
          assetCode = row[0].toString().trim().toLowerCase();
          subName = row[1].toString().trim();
          if (row.length > 2) criticality = row[2].toString().trim().toUpperCase();
        }

        if (subName.isEmpty) continue;

        // Resolve Target Asset ID
        String? assetId;
        if (widget.targetAssetId != null && widget.targetAssetId!.isNotEmpty) {
          assetId = widget.targetAssetId;
        } else if (assetCode.isNotEmpty) {
          assetId = assetCodeToId[assetCode];
        }

        if (assetId == null || assetId.isEmpty) {
          // If single asset exists in DB or fallback to targetAssetId
          if (allAssets.isNotEmpty) {
            assetId = allAssets.first.id;
          } else {
            continue;
          }
        }

        // Check if subsystem exists or create it
        final subKey = '${assetId}_${subName.toLowerCase()}';
        String subId = subKeyToId[subKey] ?? '';

        if (subId.isEmpty) {
          final existingSubs = await _assetDao.getSubsystemsForAsset(assetId);
          final match = existingSubs.where((s) => s.name.trim().toLowerCase() == subName.toLowerCase()).firstOrNull;
          if (match != null) {
            subId = match.id;
          } else {
            final newSub = await _syncService.createSubsystem(
              assetId: assetId,
              name: subName,
              criticality: (criticality == 'HIGH' || criticality == 'LOW') ? criticality : 'MEDIUM',
            );
            subId = newSub['id'] as String;
            countSubsystems++;
          }
          subKeyToId[subKey] = subId;
        }

        // Create Component if component name provided
        if (compName.isNotEmpty) {
          await _syncService.createComponent(
            subsystemId: subId,
            name: compName,
            serialNumber: serialNumber,
          );
          countComponents++;
        }
      }

      setState(() {
        _isSubmitting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$countSubsystems sous-système(s) et $countComponents composant(s) ajoutés !'),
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
    final titleText = widget.targetAssetName != null
        ? 'Import Sous-Systèmes pour "${widget.targetAssetName}"'
        : 'Importation Sous-Systèmes & Composants (CSV)';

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
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.statusWarning.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.account_tree, color: AppTheme.statusWarning),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            titleText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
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
                            'Modèle CSV Composants & Sous-systèmes',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Format: CodeEquipement, SousSysteme, Criticite, Composant, NumeroSerie',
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
              const Text('Coller ou Saisir les lignes CSV', style: TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 6),
              TextField(
                controller: _csvTextController,
                maxLines: 5,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'CodeEquipement,SousSysteme,Criticite,Composant,NumeroSerie\nEx: ${widget.targetAssetCode ?? "XH2F001"},Moteur,HIGH,Injecteur Principal,SN-INJ-001',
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
                    label: const Text('Exemple test'),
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

              // Preview Table
              if (_isParsed && _parsedData.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Aperçu (${_parsedData.length} lignes décelées)',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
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
                        0: FlexColumnWidth(1),
                        1: FlexColumnWidth(1.2),
                        2: FlexColumnWidth(0.8),
                        3: FlexColumnWidth(1.5),
                        4: FlexColumnWidth(1.2),
                      },
                      children: [
                        const TableRow(
                          decoration: BoxDecoration(color: Colors.white10),
                          children: [
                            Padding(padding: EdgeInsets.all(8), child: Text('Code', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Sous-système', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Criticité', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Composant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            Padding(padding: EdgeInsets.all(8), child: Text('S/N', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          ],
                        ),
                        ..._parsedData.map((row) {
                          final code = row.length >= 5 ? row[0].toString() : (widget.targetAssetCode ?? '');
                          final sub = row.length >= 5 ? row[1].toString() : (row.isNotEmpty ? row[0].toString() : '');
                          final crit = row.length >= 5 ? row[2].toString() : (row.length > 1 ? row[1].toString() : '');
                          final comp = row.length >= 5 ? row[3].toString() : (row.length > 2 ? row[2].toString() : '');
                          final sn = row.length >= 5 ? row[4].toString() : (row.length > 3 ? row[3].toString() : '');

                          return TableRow(
                            children: [
                              Padding(padding: const EdgeInsets.all(8), child: Text(code, style: const TextStyle(fontSize: 11, color: Colors.white70))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(sub, style: const TextStyle(fontSize: 11, color: Colors.white))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(crit, style: const TextStyle(fontSize: 11, color: Colors.white70))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(comp, style: const TextStyle(fontSize: 11, color: Colors.white70))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(sn, style: const TextStyle(fontSize: 11, color: Colors.white70))),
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
                    label: Text(_isSubmitting ? 'Importation en cours...' : 'Importer Sous-systèmes & Composants'),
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
