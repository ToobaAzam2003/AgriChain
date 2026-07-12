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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laboratory Dashboard"),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<Product>>(
        future: ProductService.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          // Only show products waiting for laboratory verification
          final products = (snapshot.data ?? [])
              .where((p) =>
                  p.organicStatus ==
                  "Verification Requested")
              .toList();

          if (products.isEmpty) {
            return const Center(
              child: Text(
                "No verification requests available.",
                style: TextStyle(fontSize: 18),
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
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Text(
                        product.productName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Category: ${product.category}",
                      ),

                      Text(
                        "Producer: ${product.producerName}",
                      ),

                      Text(
                        "Farm Location: ${product.farmLocation}",
                      ),

                      Text(
                        "Harvest Date: ${product.harvestDate}",
                      ),

                      if (product.description.isNotEmpty)
                        Text(
                          "Description: ${product.description}",
                        ),

                      const SizedBox(height: 12),

                      Chip(
                        label: Text(
                          product.organicStatus,
                        ),
                        backgroundColor:
                            statusColor(
                              product.organicStatus,
                            ).withOpacity(0.15),
                        labelStyle: TextStyle(
                          color: statusColor(
                              product.organicStatus),
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Verification module coming next.",
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                              Icons.science),
                          label: const Text(
                            "Open Verification",
                          ),
                        ),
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