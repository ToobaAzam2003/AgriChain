import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import 'edit_product_screen.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  Color statusColor(String status) {
    if (status == 'Certified') return Colors.green;
    if (status == 'Rejected') return Colors.red;
    return Colors.orange;
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(child: Text('$title: $value')),
        ],
      ),
    );
  }

  Future<void> requestVerification(BuildContext context) async {
    await ProductService.requestLabVerification(product.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lab verification request sent')),
    );
    Navigator.pop(context);
  }

  Future<void> deleteProduct(BuildContext context) async {
    await ProductService.deleteProduct(product.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product deleted')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details'), backgroundColor: Colors.green),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(Icons.eco, size: 70, color: Colors.green),
                const SizedBox(height: 16),
                Text(product.productName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),

                const SizedBox(height: 12),

                Text(
                  product.certificationStatus,
                  style: TextStyle(
                    color: statusColor(product.certificationStatus),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Divider(height: 36),

                detailRow('Origin', product.origin, Icons.location_on),
                detailRow('Production Date', product.productionDate, Icons.date_range),
                detailRow('Farming Method', product.farmingMethod, Icons.agriculture),
                detailRow('Producer', product.producerName, Icons.person),
                detailRow('Product ID', product.id, Icons.confirmation_number),

                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: () => requestVerification(context),
                  icon: const Icon(Icons.verified),
                  label: const Text('Request Lab Verification'),
                ),

                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProductScreen(product: product),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Product'),
                ),

                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: () => deleteProduct(context),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete Product'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}