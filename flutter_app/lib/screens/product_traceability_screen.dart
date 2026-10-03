import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../theme/app_colors.dart';

class ProductTraceabilityScreen extends StatelessWidget {
  final Product product;

  const ProductTraceabilityScreen({super.key, required this.product});

  bool get laboratoryCompleted {
    return product.organicStatus == 'Certified' ||
        product.organicStatus == 'Rejected';
  }

  bool get laboratoryRequested {
    return product.organicStatus == 'Verification Requested';
  }

  Color get statusColor {
    switch (product.organicStatus) {
      case 'Certified':
        return AppColors.verified;
      case 'Rejected':
        return AppColors.rejected;
      case 'Verification Requested':
      case 'Pending':
        return AppColors.pending;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget traceabilityStep({
    required IconData icon,
    required String title,
    required String description,
    required bool completed,
    required bool isLast,
  }) {
    final color = completed ? AppColors.primary : AppColors.textSecondary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Icon(
                    completed ? Icons.check : icon,
                    color: color,
                    size: 22,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 3,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      color: completed
                          ? AppColors.primary
                          : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 22),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: completed ? AppColors.accent : Colors.grey.shade300,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String laboratoryDescription() {
    switch (product.organicStatus) {
      case 'Certified':
        return 'The laboratory completed verification and certified '
            'this product.';
      case 'Rejected':
        return 'The laboratory completed verification, but the '
            'product did not satisfy the verification requirements.';
      case 'Verification Requested':
        return 'The product has been submitted to the laboratory '
            'and is waiting for a result.';
      default:
        return 'Laboratory verification has not been requested yet.';
    }
  }

 @override
Widget build(BuildContext context) {
  final blockchainRecorded =
      (product.organicStatus == 'Certified' ||
      product.organicStatus == 'Rejected') &&
      product.blockchainHash.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Product Traceability')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Icon(Icons.route, color: AppColors.primary, size: 55),
                    const SizedBox(height: 10),
                    Text(
                      product.productName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.organicStatus,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SelectableText(
                      'Product ID: ${product.id}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Product Journey',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            traceabilityStep(
              icon: Icons.agriculture,
              title: 'Farm Origin',
              description:
                  'Produced by ${product.producerName} at '
                  '${product.farmLocation}.',
              completed: true,
              isLast: false,
            ),
            traceabilityStep(
              icon: Icons.eco,
              title: 'Harvest Information',
              description:
                  'Harvest date: ${product.harvestDate}. '
                  'Category: ${product.category}.',
              completed: product.harvestDate.trim().isNotEmpty,
              isLast: false,
            ),
            traceabilityStep(
              icon: Icons.science,
              title: 'Laboratory Verification',
              description: laboratoryDescription(),
              completed: laboratoryCompleted || laboratoryRequested,
              isLast: false,
            ),
            traceabilityStep(
              icon: Icons.account_tree,
              title: 'Blockchain Record',
              description: blockchainRecorded
                  ? 'Blockchain transaction: ${product.blockchainHash}'
                  : 'Blockchain confirmation is currently pending.',
              completed: blockchainRecorded,
              isLast: false,
            ),
            traceabilityStep(
              icon: Icons.qr_code_scanner,
              title: 'Consumer Verification',
              description:
                  'The product record was retrieved using its '
                  'QR code or Product ID.',
              completed: true,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }
}
