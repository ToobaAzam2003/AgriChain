import 'package:flutter/material.dart';
import '../services/product_service.dart';
import 'consumer_product_details_screen.dart';
import 'qr_scanner_screen.dart';

class ConsumerDashboard extends StatefulWidget {
  const ConsumerDashboard({super.key});

  @override
  State<ConsumerDashboard> createState() => _ConsumerDashboardState();
}

class _ConsumerDashboardState extends State<ConsumerDashboard> {
  final productIdController = TextEditingController();

  Future<void> searchProduct() async {
    if (productIdController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter Product ID')));
      return;
    }

    final product = await ProductService.getProductById(
      productIdController.text,
    );

    if (product == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Product not found')));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConsumerProductDetailsScreen(product: product),
      ),
    );
  }

  Future<void> scanQrCode() async {
    final scannedValue = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );

    if (!mounted || scannedValue == null || scannedValue.trim().isEmpty) {
      return;
    }

    final productId = extractProductId(scannedValue);

    if (productId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The QR code does not contain a valid product ID.'),
        ),
      );
      return;
    }

    productIdController.text = productId;

    await searchProduct();
  }

  String extractProductId(String qrValue) {
    final value = qrValue.trim();

    // Plain MongoDB product ID
    if (RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(value)) {
      return value;
    }

    // URL such as:
    // https://agrichain.app/product/PRODUCT_ID
    final uri = Uri.tryParse(value);

    if (uri != null) {
      final queryProductId = uri.queryParameters['productId'];

      if (queryProductId != null && queryProductId.isNotEmpty) {
        return queryProductId;
      }

      if (uri.pathSegments.isNotEmpty) {
        final lastSegment = uri.pathSegments.last;

        if (RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(lastSegment)) {
          return lastSegment;
        }
      }
    }

    return '';
  }

  @override
  void dispose() {
    productIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consumer Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.greenAccent,
              child: const Icon(
                Icons.qr_code_scanner,
                size: 58,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Verify Organic Product',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Scan QR code or enter product ID to view blockchain record.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: scanQrCode,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('Scan QR Code'),
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('OR'),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),

                    const SizedBox(height: 22),

                    TextField(
                      controller: productIdController,
                      decoration: const InputDecoration(
                        labelText: 'Enter Product ID',
                        prefixIcon: Icon(Icons.confirmation_number),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: searchProduct,
                        icon: const Icon(Icons.search),
                        label: const Text('Verify Product'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
