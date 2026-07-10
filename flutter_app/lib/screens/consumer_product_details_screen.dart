import 'package:flutter/material.dart';
import '../models/product_model.dart';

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
    final isVerified = product.certificationStatus == 'Verified';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Verification'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(
                  isVerified ? Icons.verified : Icons.warning,
                  size: 80,
                  color: isVerified ? Colors.green : Colors.orange,
                ),

                const SizedBox(height: 16),

                Text(
                  isVerified ? 'Product Verified' : 'Verification Pending',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isVerified ? Colors.green : Colors.orange,
                  ),
                ),

                const Divider(height: 36),

                detailRow('Product Name', product.productName, Icons.eco),
                detailRow('Origin', product.origin, Icons.location_on),
                detailRow('Production Date', product.productionDate, Icons.date_range),
                detailRow('Farming Method', product.farmingMethod, Icons.agriculture),
                detailRow('Certification Status', product.certificationStatus, Icons.verified),
                detailRow('Product ID', product.id, Icons.confirmation_number),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Review allowed only after purchase verification'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Give Review'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}