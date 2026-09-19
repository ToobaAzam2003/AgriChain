import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/laboratory_service.dart';

class LaboratoryVerificationScreen extends StatefulWidget {
  final Product product;
  final Map<String, dynamic> laboratoryData;

  const LaboratoryVerificationScreen({
    super.key,
    required this.product,
    required this.laboratoryData,
  });

  @override
  State<LaboratoryVerificationScreen> createState() =>
      _LaboratoryVerificationScreenState();
}

class _LaboratoryVerificationScreenState
    extends State<LaboratoryVerificationScreen> {
  final formKey = GlobalKey<FormState>();
  final remarksController = TextEditingController();

  String selectedTestResult = 'Passed';
  bool isSubmitting = false;

  String get decision {
    return selectedTestResult == 'Passed' ? 'Certified' : 'Rejected';
  }

  Color get decisionColor {
    return decision == 'Certified' ? Colors.green : Colors.red;
  }

  @override
  void dispose() {
    remarksController.dispose();
    super.dispose();
  }

  Future<void> submitVerification() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final laboratoryID =
        widget.laboratoryData['laboratoryID']?.toString() ?? '';

    if (laboratoryID.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Laboratory information is missing. Please log in again.',
          ),
        ),
      );
      return;
    }

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Confirm Verification'),
              content: Text(
                'This product will be marked as $decision. '
                'Do you want to continue?',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      await LaboratoryService.verifyProduct(
        productId: widget.product.id,
        laboratoryID: laboratoryID,
        testResult: selectedTestResult,
        remarks: remarksController.text,
        decision: decision,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Product marked as $decision successfully.'),
          backgroundColor: decisionColor,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Widget informationRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 15),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final laboratoryName =
        widget.laboratoryData['fullName']?.toString() ?? 'Laboratory';

    return Scaffold(
      appBar: AppBar(title: const Text('Product Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.science, size: 58, color: Colors.green),
                      const SizedBox(height: 12),
                      Text(
                        widget.product.productName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(widget.product.organicStatus),
                        backgroundColor: Colors.orange.shade100,
                        labelStyle: TextStyle(
                          color: Colors.orange.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Product Information',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      informationRow(
                        icon: Icons.category,
                        label: 'Category',
                        value: widget.product.category,
                      ),
                      informationRow(
                        icon: Icons.person,
                        label: 'Producer',
                        value: widget.product.producerName,
                      ),
                      informationRow(
                        icon: Icons.location_on,
                        label: 'Farm Location',
                        value: widget.product.farmLocation,
                      ),
                      informationRow(
                        icon: Icons.calendar_month,
                        label: 'Harvest Date',
                        value: widget.product.harvestDate,
                      ),
                      informationRow(
                        icon: Icons.description,
                        label: 'Description',
                        value: widget.product.description.isEmpty
                            ? 'No description'
                            : widget.product.description,
                      ),
                      informationRow(
                        icon: Icons.qr_code,
                        label: 'Product ID',
                        value: widget.product.id,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Laboratory Result',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verified by: $laboratoryName',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<String>(
                        initialValue: selectedTestResult,
                        decoration: const InputDecoration(
                          labelText: 'Test Result',
                          prefixIcon: Icon(Icons.biotech),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Passed',
                            child: Text('Passed – Organic standards met'),
                          ),
                          DropdownMenuItem(
                            value: 'Failed',
                            child: Text('Failed – Standards not met'),
                          ),
                        ],
                        onChanged: isSubmitting
                            ? null
                            : (value) {
                                if (value == null) {
                                  return;
                                }

                                setState(() {
                                  selectedTestResult = value;
                                });
                              },
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: remarksController,
                        enabled: !isSubmitting,
                        minLines: 4,
                        maxLines: 6,
                        decoration: const InputDecoration(
                          labelText: 'Laboratory Remarks',
                          hintText:
                              'Enter test observations and result details',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.notes),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter laboratory remarks';
                          }

                          if (value.trim().length < 10) {
                            return 'Remarks must contain at least 10 characters';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: decisionColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: decisionColor),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              decision == 'Certified'
                                  ? Icons.verified
                                  : Icons.cancel,
                              color: decisionColor,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Final decision: $decision',
                                style: TextStyle(
                                  color: decisionColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isSubmitting ? null : submitVerification,
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.fact_check),
                  label: Text(
                    isSubmitting ? 'Submitting...' : 'Submit Verification',
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
