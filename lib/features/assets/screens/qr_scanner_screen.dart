import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import '../adapters/driving/state/asset_notifier.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({Key? key}) : super(key: key);

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _cameraController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
      final code = barcodes.first.rawValue!;
      
      setState(() {
        _isProcessing = true;
      });

      // Simulation: Recherche de l'actif scanné
      final assetNotifier = GetIt.I<AssetNotifier>();
      final asset = await assetNotifier.scanAssetByCodeOrId(code);

      if (!mounted) return;

      if (asset != null) {
        // Succès : Afficher les détails de l'actif
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Actif trouvé : ${asset.name}')),
        );
        // Naviguer vers un écran de détail (à implémenter ultérieurement)
        context.pop(); 
      } else {
        // Échec
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Aucun actif trouvé pour le code : $code'),
            backgroundColor: Colors.red,
          ),
        );
        
        // Reprendre le scan après 2 secondes
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _isProcessing = false;
            });
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner un Actif'),
        actions: [],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _cameraController,
            onDetect: _onDetect,
          ),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          // Cadre de scan superposé
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 4),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Text(
              'Placez le code QR/RFID de l\'actif dans le cadre',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }
}
