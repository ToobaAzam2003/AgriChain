import 'package:flutter/material.dart';

import '../models/product_model.dart';
import 'consumer_feedback_section.dart';
import 'product_traceability_screen.dart';

class ConsumerProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ConsumerProductDetailsScreen({
    super.key,
    required this.product,
  });

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$title: $value',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCertified = product.organicStatus == 'Certified';
    final verificationColor = isCertified ? Colors.green : Colors.orange;

    return Scaffold(
      appBar: AppBar(title: const Text('Product Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(
                  isCertified ? Icons.verified : Icons.warning,
                  size: 80,
                  color: verificationColor,
                ),
                const SizedBox(height: 16),
                Text(
                  isCertified
                      ? 'Certified Organic Product'
                      : product.organicStatus,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: verificationColor,
                  ),
                ),
                const Divider(height: 36),

                detailRow('Product Name', product.productName, Icons.inventory),
                detailRow('Category', product.category, Icons.category),
                detailRow('Producer', product.producerName, Icons.person),
                detailRow(
                  'Farm Location',
                  product.farmLocation,
                  Icons.location_on,
                ),
                detailRow(
                  'Harvest Date',
                  product.harvestDate,
                  Icons.calendar_month,
                ),
                detailRow(
                  'Description',
                  product.description,
                  Icons.description,
                ),
                detailRow('Status', product.organicStatus, Icons.verified),
                detailRow('Product ID', product.id, Icons.qr_code),

                if (product.blockchainHash.isNotEmpty)
                  detailRow(
                    'Blockchain Transaction ID',
                    product.blockchainHash,
                    Icons.account_tree,
                  ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductTraceabilityScreen(product: product),
                        ),
                      );
                    },
                    icon: const Icon(Icons.route, color: Colors.white),
                    label: const Text(
                      'View Product Journey',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                ConsumerFeedbackSection(
                  key: ValueKey(product.id),
                  productId: product.id,
                  canSubmit: isCertified,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}