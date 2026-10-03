import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

class BlockchainHistoryScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const BlockchainHistoryScreen({
    super.key,
    required this.userData,
  });

  @override
  State<BlockchainHistoryScreen> createState() =>
      _BlockchainHistoryScreenState();
}

class _BlockchainHistoryScreenState
    extends State<BlockchainHistoryScreen> {
  late Future<List<Product>> productsFuture;

  @override
  void initState() {
    super.initState();
    productsFuture = ProductService.getProducts();
  }

  Future<void> _refreshProducts() async {
    setState(() {
      productsFuture = ProductService.getProducts();
    });

    await productsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blockchain History'),
      ),
      body: FutureBuilder<List<Product>>(
        future: productsFuture,
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Failed to load blockchain history',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _refreshProducts,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final allProducts = snapshot.data ?? [];

          final producerID =
            widget.userData['producerID']?.toString().trim() ?? '';

          final blockchainProducts = allProducts.where((product) {
            return product.producerID.trim() == producerID &&
              product.blockchainHash.trim().isNotEmpty;
          }).toList();

          // No records
          if (blockchainProducts.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshProducts,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 160),
                  Icon(
                    Icons.account_tree_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'No blockchain records',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'No verified products have blockchain '
                        'records yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Records found
          return RefreshIndicator(
            onRefresh: _refreshProducts,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: blockchainProducts.length,
              itemBuilder: (context, index) {
                final product = blockchainProducts[index];

                final isCertified =
                    product.organicStatus.trim() == 'Certified';

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product header
                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isCertified
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.account_tree,
                                color: isCertified
                                    ? Colors.green
                                    : Colors.red,
                                size: 28,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.productName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.category,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 28),

                        _infoRow(
                          'Category',
                          product.category,
                        ),

                        _infoRow(
                          'Harvest Date',
                          product.harvestDate,
                        ),

                        _infoRow(
                          'Laboratory',
                          product.laboratoryName.isEmpty
                              ? 'Not available'
                              : product.laboratoryName,
                        ),

                        _infoRow(
                          'Test Result',
                          product.testResult.isEmpty
                              ? 'Not available'
                              : product.testResult,
                        ),

                        if (product.labRemarks.isNotEmpty)
                          _infoRow(
                            'Lab Remarks',
                            product.labRemarks,
                          ),

                        if (product.certificationDate.isNotEmpty)
                          _infoRow(
                            'Verification Date',
                            product.certificationDate,
                          ),

                        const SizedBox(height: 8),

                        // Status
                        Row(
                          children: [
                            const Text(
                              'Status: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isCertified
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: Text(
                                product.organicStatus,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isCertified
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Blockchain transaction
                        const Text(
                          'Blockchain Transaction ID',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 7),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius:
                                BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          child: SelectableText(
                            product.blockchainHash.trim(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
