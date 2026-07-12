import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';
import 'product_details_screen.dart';

class ProductListScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ProductListScreen({
    super.key,
    required this.userData,
  });

  @override
  State<ProductListScreen> createState() =>
      _ProductListScreenState();
}

class _ProductListScreenState
    extends State<ProductListScreen> {

  final searchController = TextEditingController();

  Color statusColor(String status) {

    switch (status) {

      case "Certified":
        return Colors.green;

      case "Rejected":
        return Colors.red;

      case "Verification Requested":
        return Colors.orange;

      default:
        return Colors.grey;

    }

  }

  Widget statusBadge(String status) {

    return Container(

      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),

      decoration: BoxDecoration(

        color: statusColor(status)
            .withOpacity(0.15),

        borderRadius:
            BorderRadius.circular(20),

      ),

      child: Text(

        status,

        style: TextStyle(

          color: statusColor(status),

          fontWeight: FontWeight.bold,

        ),

      ),

    );

  }

  @override
  void dispose() {

    searchController.dispose();

    super.dispose();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("My Products"),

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

          List<Product> products =
              snapshot.data ?? [];

          // ===============================
          // DEBUG
          // ===============================

          print("========== USER DATA ==========");
          print(widget.userData);

          print("========== PRODUCTS ==========");
          for (var p in products) {
            print(
              "Product: ${p.productName} | ProducerID: ${p.producerID}",
            );
          }

          // ===============================
          // Show only logged-in producer products
          // ===============================

          products = products.where((product) {

            return product.producerID ==
                widget.userData["producerID"];

          }).toList();

          // ===============================
          // Search
          // ===============================

          if (searchController.text.isNotEmpty) {

            final query =
                searchController.text.toLowerCase();

            products = products.where((product) {

              return product.productName
                      .toLowerCase()
                      .contains(query) ||

                  product.category
                      .toLowerCase()
                      .contains(query) ||

                  product.organicStatus
                      .toLowerCase()
                      .contains(query);

            }).toList();

          }

          return Padding(

            padding:
                const EdgeInsets.all(16),

            child: Column(

              children: [

                TextField(

                  controller: searchController,

                  onChanged: (_) {

                    setState(() {});

                  },

                  decoration: InputDecoration(

                    hintText: "Search Product",

                    prefixIcon:
                        const Icon(Icons.search),

                    border: OutlineInputBorder(

                      borderRadius:
                          BorderRadius.circular(14),

                    ),

                  ),

                ),

                const SizedBox(height: 16),

                Expanded(

                  child: products.isEmpty

                      ? const Center(

                          child: Text(

                            "No products found",

                            style: TextStyle(
                              fontSize: 18,
                            ),

                          ),

                        )

                      : ListView.builder(

                          itemCount: products.length,

                          itemBuilder:
                              (context, index) {

                            final product =
                                products[index];

                            return Card(

                              margin:
                                  const EdgeInsets.only(
                                bottom: 14,
                              ),

                              child: ListTile(

                                leading:
                                    const CircleAvatar(

                                  child: Icon(
                                    Icons.eco,
                                  ),

                                ),

                                title: Text(
                                  product.productName,
                                ),

                                subtitle: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(
                                      product.category,
                                    ),

                                    Text(
                                      product.farmLocation,
                                    ),

                                    const SizedBox(
                                      height: 5,
                                    ),

                                    statusBadge(
                                      product.organicStatus,
                                    ),

                                  ],

                                ),

                                trailing:
                                    const Icon(
                                  Icons
                                      .arrow_forward_ios,
                                ),

                                onTap: () async {

                                  await Navigator.push(

                                    context,

                                    MaterialPageRoute(

                                      builder: (_) =>
                                          ProductDetailsScreen(
                                        product: product,
                                      ),

                                    ),

                                  );

                                  setState(() {});

                                },

                              ),

                            );

                          },

                        ),

                ),

              ],

            ),

          );

        },

      ),

    );

  }

}