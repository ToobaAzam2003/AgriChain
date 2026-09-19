import 'package:flutter/material.dart';
import '../models/product_model.dart';
import 'product_traceability_screen.dart';

class ConsumerProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ConsumerProductDetailsScreen({super.key, required this.product});

  Color statusColor(String status) {
    switch (status) {
      case "Certified":
        return Colors.green;

      case "Rejected":
        return Colors.red;

      case "Verification Requested":
        return Colors.orange;

      default:
        return Colors.blueGrey;
    }
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green),

          const SizedBox(width: 12),

          Expanded(
            child: Text("$title: $value", style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isCertified = product.organicStatus == "Certified";

    return Scaffold(
      appBar: AppBar(title: const Text("Product Verification")),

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

                  color: isCertified ? Colors.green : Colors.orange,
                ),

                const SizedBox(height: 16),

                Text(
                  isCertified
                      ? "Certified Organic Product"
                      : product.organicStatus,

                  style: TextStyle(
                    fontSize: 24,

                    fontWeight: FontWeight.bold,

                    color: isCertified ? Colors.green : Colors.orange,
                  ),
                ),

                const Divider(height: 36),

                detailRow("Product Name", product.productName, Icons.inventory),

                detailRow("Category", product.category, Icons.category),

                detailRow("Producer", product.producerName, Icons.person),

                detailRow(
                  "Farm Location",
                  product.farmLocation,
                  Icons.location_on,
                ),

                detailRow(
                  "Harvest Date",
                  product.harvestDate,
                  Icons.calendar_month,
                ),

                detailRow(
                  "Description",
                  product.description,
                  Icons.description,
                ),

                detailRow("Status", product.organicStatus, Icons.verified),

                detailRow("Product ID", product.id, Icons.qr_code),

                if (product.blockchainHash.isNotEmpty)
                  detailRow(
                    "Blockchain Hash",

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
                          builder: (context) =>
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
