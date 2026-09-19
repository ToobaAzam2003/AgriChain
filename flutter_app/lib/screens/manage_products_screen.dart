import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../services/product_service.dart';
import 'consumer_product_details_screen.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final AdminService adminService = AdminService();

  final TextEditingController searchController = TextEditingController();

  late Future<List<dynamic>> productsFuture;

  String selectedStatus = 'All';
  String? loadingProductId;

  @override
  void initState() {
    super.initState();
    productsFuture = adminService.getAllProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshProducts() async {
    setState(() {
      productsFuture = adminService.getAllProducts();
    });

    await productsFuture;
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Certified':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Verification Requested':
        return Colors.orange;
      case 'Pending':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  List<dynamic> filterProducts(List<dynamic> products) {
    final query = searchController.text.trim().toLowerCase();

    return products.where((product) {
      final status = product['organicStatus']?.toString() ?? 'Pending';

      final matchesStatus = selectedStatus == 'All' || selectedStatus == status;

      final searchableText = [
        product['_id'],
        product['productName'],
        product['category'],
        product['producerName'],
        product['producerID'],
        product['farmLocation'],
      ].whereType<Object>().join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  Future<void> openProductDetails(Map<String, dynamic> productData) async {
    final productId = productData['_id']?.toString() ?? '';

    if (productId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Product ID is missing.')));
      return;
    }

    setState(() {
      loadingProductId = productId;
    });

    try {
      final product = await ProductService.getProductById(productId);

      if (!mounted) return;

      if (product == null) {
        throw Exception('Product could not be found.');
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConsumerProductDetailsScreen(product: product),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          loadingProductId = null;
        });
      }
    }
  }

  Widget informationRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Colors.green),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '$title: $value',
              style: const TextStyle(fontSize: 14, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget productCard(Map<String, dynamic> product) {
    final productId = product['_id']?.toString() ?? '';

    final status = product['organicStatus']?.toString() ?? 'Pending';

    final isLoading = loadingProductId == productId;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: isLoading ? null : () => openProductDetails(product),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green.withValues(alpha: 0.12),
                    child: const Icon(Icons.inventory_2, color: Colors.green),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['productName']?.toString() ??
                              'Unnamed Product',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product['category']?.toString() ?? 'No category',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor(status).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor(status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 25),
              informationRow(
                icon: Icons.person,
                title: 'Producer',
                value: product['producerName']?.toString() ?? 'N/A',
              ),
              informationRow(
                icon: Icons.location_on,
                title: 'Farm Location',
                value: product['farmLocation']?.toString() ?? 'N/A',
              ),
              informationRow(
                icon: Icons.calendar_month,
                title: 'Harvest Date',
                value: product['harvestDate']?.toString() ?? 'N/A',
              ),
              informationRow(
                icon: Icons.qr_code,
                title: 'Product ID',
                value: productId.isEmpty ? 'N/A' : productId,
              ),
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => openProductDetails(product),
                  icon: isLoading
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.visibility),
                  label: Text(
                    isLoading ? 'Loading...' : 'View Details and Journey',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search product, producer or ID',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Verification status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedStatus,
                  isDense: true,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All products')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'Verification Requested',
                      child: Text('Verification Requested'),
                    ),
                    DropdownMenuItem(
                      value: 'Certified',
                      child: Text('Certified'),
                    ),
                    DropdownMenuItem(
                      value: 'Rejected',
                      child: Text('Rejected'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedStatus = value;
                    });
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: refreshProducts,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final products = filterProducts(snapshot.data ?? []);

                if (products.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refreshProducts,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 14),
                        Center(child: Text('No products found.')),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refreshProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return productCard(
                        Map<String, dynamic>.from(products[index]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
