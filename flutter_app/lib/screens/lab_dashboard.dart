import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class LabDashboard extends StatefulWidget {
  const LabDashboard({super.key});

  @override
  State<LabDashboard> createState() => _LabDashboardState();
}

class _LabDashboardState extends State<LabDashboard> {
  Color statusColor(String status) {
    if (status == 'Certified') return Colors.green;
    if (status == 'Rejected') return Colors.red;
    return Colors.orange;
  }

  Future<void> updateStatus(Product product, String status) async {
    final updatedProduct = Product(
      id: product.id,
      productName: product.productName,
      origin: product.origin,
      productionDate: product.productionDate,
      farmingMethod: product.farmingMethod,
      certificationStatus: status,
      producerName: product.producerName,
    );

    await ProductService.updateProduct(updatedProduct);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laboratory Dashboard'),
        backgroundColor: Colors.green,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<Product>>(
        future: ProductService.getProductsByStatus('Verification Requested'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data ?? [];

          if (products.isEmpty) {
            return const Center(
              child: Text(
                'No verification requests',
                style: TextStyle(fontSize: 20),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Product ID: ${product.id}'),
                      Text('Origin: ${product.origin}'),
                      Text('Date: ${product.productionDate}'),
                      Text('Method: ${product.farmingMethod}'),
                      Text('Producer: ${product.producerName}'),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  updateStatus(product, 'Certified'),
                              child: const Text('Certify'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  updateStatus(product, 'Rejected'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Reject'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}