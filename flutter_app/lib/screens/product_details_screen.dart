import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  Color statusColor(String status) {
    switch (status) {
      case "Certified":
        return Colors.green;

      case "Rejected":
        return Colors.red;

      case "Verification Requested":
        return Colors.orange;

      case "Pending":
        return Colors.orange;

      default:
        return Colors.blueGrey;
    }
  }

  Future<void> requestVerification(BuildContext context) async {
    try {
      await ProductService.requestLabVerification(product.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Lab verification request sent successfully.",
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget detailRow(
    String title,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.green,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              "$title: $value",
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.eco,
                  size: 70,
                  color: Colors.green,
                ),

                const SizedBox(height: 15),

                Text(
                  product.productName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // ===============================
                // Status Badge
                // ===============================

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor(product.organicStatus)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    product.organicStatus,
                    style: TextStyle(
                      color: statusColor(product.organicStatus),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),

                const Divider(height: 40),

                detailRow(
                  "Category",
                  product.category,
                  Icons.category,
                ),

                detailRow(
                  "Producer",
                  product.producerName,
                  Icons.person,
                ),

                detailRow(
                  "Farm Location",
                  product.farmLocation,
                  Icons.location_on,
                ),

                detailRow(
                  "Harvest Date",
                  product.harvestDate,
                  Icons.date_range,
                ),

                detailRow(
                  "Description",
                  product.description,
                  Icons.description,
                ),

                detailRow(
                  "Product ID",
                  product.id,
                  Icons.qr_code,
                ),

                if (product.blockchainHash.isNotEmpty)
                  detailRow(
                    "Blockchain Hash",
                    product.blockchainHash,
                    Icons.account_tree,
                  ),

                const SizedBox(height: 30),

                // ===============================
                // Request Verification Button
                // ===============================

                if (product.organicStatus == "Pending")
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          requestVerification(context),
                      icon: const Icon(
                        Icons.verified,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Request Lab Verification",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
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