import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/product_model.dart';
import '../services/laboratory_service.dart';
import 'laboratory_verification_screen.dart';

class LabDashboard extends StatefulWidget {
  final Map<String, dynamic> userData;

  const LabDashboard({
    super.key,
    required this.userData,
  });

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

  // =====================================================
  // Get Logged-in Laboratory ID
  // =====================================================

  String get laboratoryID {
    return widget.userData['laboratoryID']
            ?.toString()
            .trim() ??
        '';
  }

  // =====================================================
  // View Laboratory Report
  // =====================================================

  Future<void> viewLaboratoryReport(
    BuildContext context,
    Product product,
  ) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Loading laboratory report...',
          ),
          duration: Duration(seconds: 2),
        ),
      );

      final reportBytes =
          await LaboratoryService.getLabReport(
        productId: product.id,
      );

      if (!context.mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return Scaffold(
              appBar: AppBar(
                title: const Text(
                  'Laboratory Report',
                ),
              ),
              body: PdfPreview(
                build: (format) async => reportBytes,
                allowPrinting: true,
                allowSharing: true,
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                pdfFileName:
                    'AgriChain_${product.id}_Laboratory_Report.pdf',
              ),
            );
          },
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open laboratory report: '
            '${error.toString().replaceFirst(
              'Exception: ',
              '',
            )}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =====================================================
  // VERIFIED PRODUCT CARD
  // =====================================================

  Widget verifiedProductCard(
    BuildContext context,
    Product product,
  ) {
    final status = product.organicStatus;

    return Card(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // Product Name
            Text(
              product.productName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // Product Information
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

            // Status
            Chip(
              label: Text(status),
              backgroundColor:
                  statusColor(status).withOpacity(0.15),
              labelStyle: TextStyle(
                color: statusColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),

            const Divider(height: 24),

            // Verification Information
            if (product.testResult.isNotEmpty)
              Text(
                "Test Result: ${product.testResult}",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),

            if (product.labRemarks.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                "Lab Remarks: ${product.labRemarks}",
              ),
            ],

            if (product.certificationDate.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                "Certification Date: "
                "${product.certificationDate}",
              ),
            ],

            if (product.blockchainHash.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                "Blockchain Hash:",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              SelectableText(
                product.blockchainHash,
                style: const TextStyle(
                  fontSize: 12,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // View Laboratory Report
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  viewLaboratoryReport(
                    context,
                    product,
                  );
                },
                icon: const Icon(
                  Icons.picture_as_pdf,
                ),
                label: const Text(
                  "View Laboratory Report",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Laboratory Dashboard",
        ),
        automaticallyImplyLeading: false,
      ),

      body: FutureBuilder<List<Product>>(
        future: Future.wait([
          LaboratoryService.getVerificationRequests(
            laboratoryID: laboratoryID,
          ),
          LaboratoryService.getVerifiedProducts(
            laboratoryID: laboratoryID,
          ),
        ]).then(
          (results) => [
            ...results[0],
            ...results[1],
          ],
        ),

        builder: (context, snapshot) {
          // =================================================
          // Loading
          // =================================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // =================================================
          // Error
          // =================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final allProducts =
              snapshot.data ?? [];

          // =================================================
          // Separate Requests and Verified Products
          // =================================================

          final verificationRequests =
              allProducts
                  .where(
                    (product) =>
                        product.organicStatus ==
                        'Verification Requested',
                  )
                  .toList();

          final verifiedProducts =
              allProducts
                  .where(
                    (product) =>
                        product.organicStatus ==
                            'Certified' ||
                        product.organicStatus ==
                            'Rejected',
                  )
                  .toList();

          // =================================================
          // Dashboard Content
          // =================================================

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },

            child: ListView(
              padding: const EdgeInsets.all(16),

              children: [
                // =================================================
                // VERIFICATION REQUESTS
                // =================================================

                const Text(
                  "Verification Requests",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (verificationRequests.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        "No verification requests available.",
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                ...verificationRequests.map(
                  (product) {
                    return Card(
                      margin: const EdgeInsets.only(
                        bottom: 14,
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(16),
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
                              "Category: "
                              "${product.category}",
                            ),

                            Text(
                              "Producer: "
                              "${product.producerName}",
                            ),

                            Text(
                              "Farm Location: "
                              "${product.farmLocation}",
                            ),

                            Text(
                              "Harvest Date: "
                              "${product.harvestDate}",
                            ),

                            if (product.description
                                .isNotEmpty)
                              Text(
                                "Description: "
                                "${product.description}",
                              ),

                            const SizedBox(height: 12),

                            Chip(
                              label: Text(
                                product.organicStatus,
                              ),
                              backgroundColor:
                                  statusColor(
                                    product
                                        .organicStatus,
                                  ).withOpacity(0.15),
                              labelStyle: TextStyle(
                                color: statusColor(
                                  product.organicStatus,
                                ),
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 16),

                            SizedBox(
                              width: double.infinity,
                              child:
                                  ElevatedButton.icon(
                                onPressed: () async {
                                  final result =
                                      await Navigator.push<
                                          bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          LaboratoryVerificationScreen(
                                        product: product,
                                        laboratoryData:
                                            widget.userData,
                                      ),
                                    ),
                                  );

                                  if (result == true &&
                                      mounted) {
                                    setState(() {});
                                  }
                                },
                                icon: const Icon(
                                  Icons.science,
                                ),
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
                ),

                const SizedBox(height: 24),

                // =================================================
                // VERIFIED PRODUCTS
                // =================================================

                const Text(
                  "Verified Products",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (verifiedProducts.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        "No verified products available.",
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                ...verifiedProducts.map(
                  (product) {
                    return verifiedProductCard(
                      context,
                      product,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}