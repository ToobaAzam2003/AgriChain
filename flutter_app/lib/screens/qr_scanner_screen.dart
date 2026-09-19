import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  bool isHandlingResult = false;

  Future<void> handleDetection(BarcodeCapture capture) async {
    if (isHandlingResult || capture.barcodes.isEmpty) {
      return;
    }

    final String? scannedValue = capture.barcodes.first.rawValue;

    if (scannedValue == null || scannedValue.trim().isEmpty) {
      return;
    }

    isHandlingResult = true;

    await scannerController.stop();

    if (!mounted) {
      return;
    }

    Navigator.pop(context, scannedValue.trim());
  }

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Product QR'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Switch camera',
            onPressed: () {
              scannerController.switchCamera();
            },
            icon: const Icon(Icons.cameraswitch),
          ),
          IconButton(
            tooltip: 'Flashlight',
            onPressed: () {
              scannerController.toggleTorch();
            },
            icon: const Icon(Icons.flash_on),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: scannerController,
            onDetect: handleDetection,
          ),
          Container(color: Colors.black.withValues(alpha: 0.30)),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.greenAccent, width: 4),
              ),
              child: const Center(
                child: Icon(
                  Icons.qr_code_scanner,
                  size: 70,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 55,
            child: Text(
              'Place the product QR code inside the frame',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
