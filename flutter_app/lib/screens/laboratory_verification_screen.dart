import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/product_model.dart';
import '../models/lab_test_definition.dart';
import '../models/organic_compliance_definition.dart';
import '../services/laboratory_service.dart';
import '../services/lab_report_generator.dart';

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

  bool isSubmitting = false;

  // ============================================================
  // GENERATED PDF REPORT
  // ============================================================

  Map<String, dynamic>? uploadedReport;

  // ============================================================
  // DYNAMIC LABORATORY TESTS
  // ============================================================

  late List<LabTestDefinition> labTests;

  final Map<String, TextEditingController> testValueControllers = {};
  final Map<String, String> testResults = {};

  // ============================================================
  // ORGANIC COMPLIANCE CHECKS
  // ============================================================

  late List<OrganicComplianceDefinition> complianceChecks;

  final Map<String, bool> complianceResults = {};

  // ============================================================
  // INITIALIZATION
  // ============================================================

  @override
  void initState() {
    super.initState();

    labTests = LabTestCatalog.getTests(
      widget.product.category,
    );

    complianceChecks = OrganicComplianceCatalog.getChecks(
      widget.product.category,
    );

    // Laboratory tests start as "Not Tested".
    // This prevents accidental certification.
    for (final test in labTests) {
      testResults[test.name] = 'Not Tested';

      if (test.type == 'numeric') {
        testValueControllers[test.name] =
            TextEditingController();
      }
    }

    // Compliance checks start as not verified.
    for (final check in complianceChecks) {
      complianceResults[check.name] = false;
    }
  }

  @override
  void dispose() {
    remarksController.dispose();

    for (final controller in testValueControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  // ============================================================
  // TEST VALUES
  // ============================================================

  Map<String, String> get testValues {
    return {
      for (final entry in testValueControllers.entries)
        entry.key: entry.value.text.trim(),
    };
  }

  // ============================================================
  // VERIFICATION STATUS
  // ============================================================

  bool get allLaboratoryTestsPassed {
    if (testResults.isEmpty) {
      return false;
    }

    return testResults.values.every(
      (result) => result == 'Pass',
    );
  }

  bool get allComplianceChecksPassed {
    if (complianceResults.isEmpty) {
      return false;
    }

    return complianceResults.values.every(
      (result) => result == true,
    );
  }

  // ============================================================
  // OVERALL TEST RESULT
  // ============================================================

  String get selectedTestResult {
    return allLaboratoryTestsPassed &&
            allComplianceChecksPassed
        ? 'Passed'
        : 'Failed';
  }

  // ============================================================
  // FINAL DECISION
  // ============================================================

  String get decision {
    return selectedTestResult == 'Passed'
        ? 'Certified'
        : 'Rejected';
  }

  Color get decisionColor {
    return decision == 'Certified'
        ? Colors.green
        : Colors.red;
  }

  // ============================================================
  // SUBMIT VERIFICATION
  // ============================================================

  Future<void> submitVerification() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final laboratoryID =
        widget.laboratoryData['laboratoryID']
                ?.toString()
                .trim() ??
            '';

    if (laboratoryID.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Laboratory information is missing. Please log in again.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // CHECK WHETHER ALL TESTS HAVE BEEN COMPLETED
    // ----------------------------------------------------------

    final hasUntestedLaboratoryTest =
        testResults.values.any(
      (result) => result == 'Not Tested',
    );

    if (hasUntestedLaboratoryTest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please complete the status of all laboratory tests.',
          ),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // CHECK NUMERIC TEST VALUES
    // ----------------------------------------------------------

    for (final test in labTests) {
      if (test.type != 'numeric') {
        continue;
      }

      final controller =
          testValueControllers[test.name];

      if (controller == null ||
          controller.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please enter the measured value for ${test.name}.',
            ),
            backgroundColor: Colors.orange,
          ),
        );

        return;
      }

      if (double.tryParse(
            controller.text.trim(),
          ) ==
          null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please enter a valid numeric value for ${test.name}.',
            ),
            backgroundColor: Colors.orange,
          ),
        );

        return;
      }
    }

    // ----------------------------------------------------------
    // CONFIRMATION
    // ----------------------------------------------------------

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text(
                'Confirm Verification',
              ),
              content: Text(
                'This product will receive the following '
                'AgriChain verification decision:\n\n'
                '$decision\n\n'
                'The laboratory test results and organic '
                'compliance checks will be included in an '
                'automatically generated laboratory report.\n\n'
                'The generated PDF will be uploaded and its '
                'SHA-256 hash will be recorded as part of '
                'the blockchain verification record.\n\n'
                'Do you want to continue?',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      false,
                    );
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      true,
                    );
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
      // ========================================================
      // STEP 1: GENERATE LABORATORY PDF
      // ========================================================

      final reportBytes =
          await LabReportGenerator.generate(
        product: widget.product,
        laboratoryData: widget.laboratoryData,
        labTests: labTests,
        testResults: testResults,
        testValues: testValues,
        complianceChecks: complianceChecks,
        complianceResults: complianceResults,
        remarks: remarksController.text.trim(),
        overallResult: selectedTestResult,
        decision: decision,
      );

      if (!mounted) {
        return;
      }

      // ========================================================
      // STEP 2: UPLOAD GENERATED PDF
      // ========================================================

      final fileName =
          'AgriChain_${widget.product.id}_Laboratory_Report.pdf';

      final reportData =
          await LaboratoryService.uploadLabReport(
        productId: widget.product.id,
        laboratoryID: laboratoryID,
        reportBytes: reportBytes,
        fileName: fileName,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        uploadedReport = reportData;
      });

      // ========================================================
      // STEP 3: SUBMIT VERIFICATION
      // ========================================================

      await LaboratoryService.verifyProduct(
        productId: widget.product.id,
        laboratoryID: laboratoryID,
        testResult: selectedTestResult,
        remarks: remarksController.text.trim(),
        decision: decision,
      );

      if (!mounted) {
        return;
      }

      // ========================================================
      // SUCCESS
      // ========================================================

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Product marked as $decision successfully. '
            'Laboratory report has been generated and recorded.',
          ),
          backgroundColor: decisionColor,
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst(
                  'Exception: ',
                  '',
                ),
          ),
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

  // ============================================================
  // VIEW STORED LABORATORY REPORT
  // ============================================================

  Future<void> _viewLaboratoryReport() async {
    try {
      if (uploadedReport == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Laboratory report is not available.',
            ),
          ),
        );

        return;
      }

      final reportBytes =
          await LaboratoryService.getLabReport(
        productId: widget.product.id,
      );

      if (!mounted) {
        return;
      }

      Navigator.push(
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
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                allowPrinting: true,
                allowSharing: true,
                pdfFileName:
                    'AgriChain_${widget.product.id}_Laboratory_Report.pdf',
                build: (format) async {
                  return reportBytes;
                },
              ),
            );
          },
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open laboratory report: '
            '${error.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // INFORMATION ROW
  // ============================================================

  Widget informationRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.green,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: value,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LABORATORY TEST CARD
  // ============================================================

  Widget laboratoryTestCard(
    LabTestDefinition test,
  ) {
    final isNumeric =
        test.type == 'numeric';

    return Container(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.science_outlined,
                color: Colors.green,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  test.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            test.description,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          if (isNumeric)
            TextFormField(
              controller:
                  testValueControllers[test.name],
              enabled: !isSubmitting,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration:
                  InputDecoration(
                labelText:
                    'Measured Value',
                suffixText: test.unit.isEmpty
                    ? null
                    : test.unit,
                prefixIcon: const Icon(
                  Icons.straighten,
                ),
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Enter the measured value';
                }

                if (double.tryParse(
                      value.trim(),
                    ) ==
                    null) {
                  return 'Enter a valid numeric value';
                }

                return null;
              },
            ),

          if (isNumeric)
            const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue:
                testResults[test.name],
            decoration:
                const InputDecoration(
              labelText: 'Test Status',
              prefixIcon:
                  Icon(Icons.fact_check),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Not Tested',
                child: Text('Not Tested'),
              ),
              DropdownMenuItem(
                value: 'Pass',
                child: Text('Pass'),
              ),
              DropdownMenuItem(
                value: 'Fail',
                child: Text('Fail'),
              ),
            ],
            onChanged: isSubmitting
                ? null
                : (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      testResults[
                          test.name] = value;
                    });
                  },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ORGANIC COMPLIANCE CARD
  // ============================================================

  Widget complianceCheckCard(
    OrganicComplianceDefinition check,
  ) {
    final checked =
        complianceResults[check.name] ??
            false;

    return Container(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      decoration: BoxDecoration(
        color: checked
            ? Colors.green.shade50
            : Colors.grey.shade50,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: checked
              ? Colors.green.shade300
              : Colors.grey.shade300,
        ),
      ),
      child: CheckboxListTile(
        value: checked,
        enabled: !isSubmitting,
        onChanged: (value) {
          setState(() {
            complianceResults[
                check.name] = value ?? false;
          });
        },
        title: Text(
          check.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          check.description,
          style: const TextStyle(
            fontSize: 12,
          ),
        ),
        controlAffinity:
            ListTileControlAffinity.leading,
      ),
    );
  }

  // ============================================================
  // LABORATORY TEST SECTION
  // ============================================================

  Widget laboratoryTestsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.biotech,
                  color:
                      Colors.green.shade700,
                  size: 28,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Laboratory Tests',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              'Tests required for '
              '${widget.product.category}. '
              'Enter the measured values and '
              'laboratory status.',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 16),

            ...labTests.map(
              laboratoryTestCard,
            ),

            const SizedBox(height: 4),

            Container(
              padding:
                  const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius:
                    BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.blue.shade200,
                ),
              ),
              child: const Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Test limits should be evaluated '
                      'according to the applicable '
                      'laboratory standard and its '
                      'current version.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ORGANIC COMPLIANCE SECTION
  // ============================================================

  Widget organicComplianceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.eco,
                  color:
                      Colors.green.shade700,
                  size: 28,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Organic Compliance Checks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            const Text(
              'Verify the applicable organic '
              'production records and practices.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 16),

            ...complianceChecks.map(
              complianceCheckCard,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LABORATORY RESULT SECTION
  // ============================================================

  Widget laboratoryResultSection(
    String laboratoryName,
  ) {
    final result = selectedTestResult;
    final currentDecision = decision;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Verified by: $laboratoryName',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 18),

            // Automatically calculated result.
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: result == 'Passed'
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                borderRadius:
                    BorderRadius.circular(12),
                border: Border.all(
                  color: result == 'Passed'
                      ? Colors.green.shade300
                      : Colors.red.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    result == 'Passed'
                        ? Icons.check_circle
                        : Icons.error,
                    color: result == 'Passed'
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Overall Test Result',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(result),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller:
                  remarksController,
              enabled: !isSubmitting,
              minLines: 4,
              maxLines: 6,
              decoration:
                  const InputDecoration(
                labelText:
                    'Laboratory Remarks',
                hintText:
                    'Enter test observations and result details',
                alignLabelWithHint: true,
                prefixIcon:
                    Icon(Icons.notes),
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Please enter laboratory remarks';
                }

                if (value.trim().length <
                    10) {
                  return 'Remarks must contain at least 10 characters';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:
                    decisionColor.withValues(
                  alpha: 0.10,
                ),
                borderRadius:
                    BorderRadius.circular(12),
                border: Border.all(
                  color: decisionColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    currentDecision ==
                            'Certified'
                        ? Icons.verified
                        : Icons.cancel,
                    color: decisionColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Final decision: '
                      '$currentDecision',
                      style: TextStyle(
                        color:
                            decisionColor,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              currentDecision ==
                      'Certified'
                  ? 'All laboratory tests have passed and all organic compliance checks are verified.'
                  : 'One or more laboratory tests failed or one or more organic compliance checks are not verified.',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // GENERATED LABORATORY REPORT SECTION
  // ============================================================

  Widget laboratoryReportSection() {
    final hasUploadedFile =
        uploadedReport != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.picture_as_pdf,
                  color:
                      Colors.red.shade700,
                  size: 28,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Laboratory Report',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Text(
              'A professional laboratory verification '
              'PDF will be generated automatically from '
              'the information entered above.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: hasUploadedFile
                    ? Colors.green.shade50
                    : Colors.blue.shade50,
                borderRadius:
                    BorderRadius.circular(12),
                border: Border.all(
                  color: hasUploadedFile
                      ? Colors.green.shade300
                      : Colors.blue.shade200,
                ),
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Icon(
                    hasUploadedFile
                        ? Icons.cloud_done
                        : Icons.auto_awesome,
                    color: hasUploadedFile
                        ? Colors.green.shade700
                        : Colors.blue.shade700,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasUploadedFile
                              ? 'Report uploaded successfully'
                              : 'Automatic PDF generation',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Text(
                          hasUploadedFile
                              ? 'The generated laboratory report has been stored by the backend.'
                              : 'The report will include product information, laboratory tests, compliance checks, remarks, decision, and traceability information.',
                          style:
                              const TextStyle(
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (hasUploadedFile) ...[
              const SizedBox(height: 12),

              _reportInformation(
                'Report ID',
                uploadedReport![
                        'reportID']
                    ?.toString() ??
                    'N/A',
              ),

              _reportInformation(
                'File Name',
                uploadedReport![
                        'fileName']
                    ?.toString() ??
                    'N/A',
              ),

              _reportInformation(
                'SHA-256 Hash',
                uploadedReport![
                        'fileHash']
                    ?.toString() ??
                    'N/A',
              ),

              const SizedBox(height: 8),

              // ==================================================
              // VIEW STORED PDF
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : _viewLaboratoryReport,
                  icon: const Icon(
                    Icons.picture_as_pdf,
                  ),
                  label: const Text(
                    'View Laboratory Report',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // REPORT INFORMATION
  // ============================================================

  Widget _reportInformation(
    String label,
    String value,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(
        bottom: 8,
      ),
      padding:
          const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius:
            BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              fontWeight:
                  FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          SelectableText(
            value,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final laboratoryName =
        widget.laboratoryData['fullName']
                ?.toString() ??
            widget.laboratoryData[
                    'laboratoryName']
                ?.toString() ??
            'Laboratory';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Product Verification',
        ),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // ==================================================
              // PRODUCT HEADER
              // ==================================================

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.science,
                        size: 58,
                        color: Colors.green,
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Text(
                        widget.product
                            .productName,
                        textAlign:
                            TextAlign.center,
                        style:
                            const TextStyle(
                          fontSize: 23,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Chip(
                        label: Text(
                          widget.product
                              .organicStatus,
                        ),
                        backgroundColor:
                            Colors.orange
                                .shade100,
                        labelStyle: TextStyle(
                          color: Colors
                              .orange
                              .shade900,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // ==================================================
              // PRODUCT INFORMATION
              // ==================================================

              const Text(
                'Product Information',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 14,
              ),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      informationRow(
                        icon:
                            Icons.category,
                        label: 'Category',
                        value: widget
                            .product
                            .category,
                      ),

                      informationRow(
                        icon:
                            Icons.person,
                        label: 'Producer',
                        value: widget
                            .product
                            .producerName,
                      ),

                      informationRow(
                        icon: Icons
                            .location_on,
                        label:
                            'Farm Location',
                        value: widget
                            .product
                            .farmLocation,
                      ),

                      informationRow(
                        icon: Icons
                            .calendar_month,
                        label:
                            'Harvest Date',
                        value: widget
                            .product
                            .harvestDate,
                      ),

                      informationRow(
                        icon:
                            Icons.description,
                        label:
                            'Description',
                        value: widget
                                .product
                                .description
                                .isEmpty
                            ? 'No description'
                            : widget
                                .product
                                .description,
                      ),

                      informationRow(
                        icon:
                            Icons.qr_code,
                        label:
                            'Product ID',
                        value: widget
                            .product
                            .id,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // ==================================================
              // LABORATORY TESTS
              // ==================================================

              laboratoryTestsSection(),

              const SizedBox(
                height: 18,
              ),

              // ==================================================
              // ORGANIC COMPLIANCE
              // ==================================================

              organicComplianceSection(),

              const SizedBox(
                height: 18,
              ),

              // ==================================================
              // LABORATORY RESULT
              // ==================================================

              const Text(
                'Laboratory Result',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 14,
              ),

              laboratoryResultSection(
                laboratoryName,
              ),

              const SizedBox(
                height: 18,
              ),

              // ==================================================
              // GENERATED PDF REPORT
              // ==================================================

              laboratoryReportSection(),

              const SizedBox(
                height: 24,
              ),

              // ==================================================
              // SUBMIT
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 52,
                child:
                    ElevatedButton.icon(
                  onPressed:
                      isSubmitting
                          ? null
                          : submitVerification,
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color:
                                Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.fact_check,
                        ),
                  label: Text(
                    isSubmitting
                        ? 'Generating & Submitting...'
                        : 'Submit Verification',
                  ),
                ),
              ),

              const SizedBox(
                height: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
