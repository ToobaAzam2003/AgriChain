import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/laboratory_service.dart';
import 'product_qr_screen.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  // ============================================================
  // STATUS COLOR
  // ============================================================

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

  // ============================================================
  // REQUEST LAB VERIFICATION
  // ============================================================

  Future<void> requestVerification(
    BuildContext context,
  ) async {
    try {
      await ProductService.requestLabVerification(
        product.id,
      );

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Lab verification request sent successfully.",
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // VIEW LABORATORY REPORT
  // ============================================================

  Future<void> viewLaboratoryReport(
    BuildContext context,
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

      final Uint8List reportBytes =
          await LaboratoryService.getLabReport(
        productId: product.id,
      );

      if (!context.mounted) {
        return;
      }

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
                build: (format) async {
                  return reportBytes;
                },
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
    } catch (e) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open laboratory report: '
            '${e.toString().replaceFirst(
              'Exception: ',
              '',
            )}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // DETAIL ROW
  // ============================================================

  Widget detailRow(
    String title,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 16,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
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

  // ============================================================
  // FORMAT CERTIFICATION DATE
  // ============================================================

  String formatCertificationDate(
    String dateValue,
  ) {
    try {
      final date =
          DateTime.parse(dateValue).toLocal();

      final day =
          date.day.toString().padLeft(2, '0');

      final month =
          date.month.toString().padLeft(2, '0');

      final year =
          date.year.toString();

      return '$day-$month-$year';
    } catch (_) {
      return dateValue;
    }
  }

  // ============================================================
  // LABORATORY REPORT BUTTON
  // ============================================================

  Widget laboratoryReportButton(
    BuildContext context,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () {
          viewLaboratoryReport(context);
        },
        icon: const Icon(
          Icons.picture_as_pdf,
          color: Colors.white,
          size: 24,
        ),
        label: const Text(
          'View Laboratory Report',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final bool isVerified =
        product.organicStatus == "Certified" ||
        product.organicStatus == "Rejected";

    final bool isWaitingForVerification =
        product.organicStatus ==
        "Verification Requested";

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Product Details",
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Card(
          elevation: 4,

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(16),
          ),

          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [

                // ==================================================
                // PRODUCT HEADER
                // ==================================================

                const Icon(
                  Icons.eco,
                  size: 70,
                  color: Colors.green,
                ),

                const SizedBox(height: 15),

                Text(
                  product.productName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // ==================================================
                // STATUS BADGE
                // ==================================================

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  decoration:
                      BoxDecoration(
                    color: statusColor(
                      product.organicStatus,
                    ).withOpacity(0.15),

                    borderRadius:
                        BorderRadius.circular(30),
                  ),

                  child: Text(
                    product.organicStatus,

                    style: TextStyle(
                      color: statusColor(
                        product.organicStatus,
                      ),
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),

                const Divider(
                  height: 40,
                ),

                // ==================================================
                // BASIC PRODUCT INFORMATION
                // ==================================================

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

                // ==================================================
                // LABORATORY INFORMATION
                // ==================================================

                if (product.laboratoryName.isNotEmpty) ...[
                  const Divider(
                    height: 40,
                  ),

                  const Align(
                    alignment:
                        Alignment.centerLeft,

                    child: Text(
                      'Laboratory Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  // ------------------------------------------------
                  // ASSIGNED / VERIFIED LABORATORY
                  // ------------------------------------------------

                  if (!isVerified)
                    detailRow(
                      'Assigned Laboratory',
                      product.laboratoryName,
                      Icons.science,
                    ),

                  if (isVerified)
                    detailRow(
                      'Verified By',
                      product.laboratoryName,
                      Icons.verified,
                    ),

                  // ------------------------------------------------
                  // WAITING MESSAGE
                  // ------------------------------------------------

                  if (isWaitingForVerification)
                    Container(
                      width: double.infinity,

                      padding:
                          const EdgeInsets.all(14),

                      margin:
                          const EdgeInsets.only(
                        bottom: 18,
                      ),

                      decoration:
                          BoxDecoration(
                        color:
                            Colors.orange.shade50,

                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),

                        border: Border.all(
                          color:
                              Colors.orange.shade200,
                        ),
                      ),

                      child: const Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Icon(
                            Icons.hourglass_top,
                            color: Colors.orange,
                          ),

                          SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              'Verification request has been sent to the assigned laboratory. Waiting for laboratory verification.',
                              style: TextStyle(
                                color:
                                    Colors.orange,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],

                // ==================================================
                // LABORATORY VERIFICATION
                // ==================================================

                if (isVerified) ...[
                  const Divider(
                    height: 30,
                  ),

                  const Align(
                    alignment:
                        Alignment.centerLeft,

                    child: Text(
                      'Laboratory Verification',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  // ------------------------------------------------
                  // TEST RESULT
                  // ------------------------------------------------

                  if (product.testResult.isNotEmpty)
                    detailRow(
                      'Laboratory Test Result',
                      product.testResult,
                      Icons.biotech,
                    ),

                  // ------------------------------------------------
                  // LAB REMARKS
                  // ------------------------------------------------

                  if (product.labRemarks.isNotEmpty)
                    detailRow(
                      'Laboratory Remarks',
                      product.labRemarks,
                      Icons.notes,
                    ),

                  // ------------------------------------------------
                  // CERTIFICATION DATE
                  // ------------------------------------------------

                  if (product.certificationDate
                      .isNotEmpty)
                    detailRow(
                      'Certification Date',
                      formatCertificationDate(
                        product.certificationDate,
                      ),
                      Icons.event_available,
                    ),

                  const SizedBox(height: 8),

                  // ------------------------------------------------
                  // VIEW LABORATORY REPORT
                  //
                  // IMPORTANT:
                  // This button is shown for BOTH:
                  // Certified and Rejected products.
                  // ------------------------------------------------

                  laboratoryReportButton(
                    context,
                  ),
                ],

                // ==================================================
                // BLOCKCHAIN INFORMATION
                // ==================================================

                if (product.blockchainHash
                    .isNotEmpty) ...[
                  const Divider(
                    height: 30,
                  ),

                  detailRow(
                    "Blockchain Transaction ID",
                    product.blockchainHash,
                    Icons.account_tree,
                  ),
                ],

                const SizedBox(
                  height: 30,
                ),

                // ==================================================
                // QR CODE
                // ==================================================

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child:
                      ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductQrScreen(
                            product: product,
                          ),
                        ),
                      );
                    },

                    icon: const Icon(
                      Icons.qr_code_2,
                      color: Colors.white,
                    ),

                    label: const Text(
                      'View QR Code',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                // ==================================================
                // REQUEST VERIFICATION BUTTON
                // ==================================================

                if (product.organicStatus ==
                    "Pending")
                  SizedBox(
                    width: double.infinity,
                    height: 50,

                    child:
                        ElevatedButton.icon(
                      onPressed: () =>
                          requestVerification(
                        context,
                      ),

                      icon: const Icon(
                        Icons.verified,
                        color: Colors.white,
                      ),

                      label: const Text(
                        "Request Lab Verification",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.green,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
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
