
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _remarksController = TextEditingController();

  Uint8List? _reportBytes;
  String? _fileName;
  String? _decision;
  Map<String, dynamic>? _uploadedReport;

  bool _busy = false;

  String get _laboratoryID =>
      widget.laboratoryData['laboratoryID']?.toString().trim() ?? '';

  bool get _reportReady =>
      _reportBytes != null &&
      _fileName != null &&
      _uploadedReport != null &&
      (_decision == 'Certified' || _decision == 'Rejected');

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
      ),
    );
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  List<Map<String, dynamic>> _getReportList(String key) {
    final value = _uploadedReport?[key];

    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _firstAvailable(
    Map<String, dynamic> item,
    List<String> keys, {
    String fallback = 'Not available',
  }) {
    for (final key in keys) {
      final value = item[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return fallback;
  }

  Widget _buildExtractedSection({
    required String title,
    required List<Map<String, dynamic>> items,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text('${items.length}'),
              ],
            ),
            const Divider(height: 20),
            if (items.isEmpty)
              const Text('No extracted entries were returned.')
            else
              ...items.map((item) {
                final name = _firstAvailable(
                  item,
                  [
                    'testName',
                    'parameter',
                    'testParameter',
                    'checkName',
                    'complianceCheck',
                    'name',
                  ],
                  fallback: 'Unnamed item',
                );

                final result = _firstAvailable(
                  item,
                  [
                    'result',
                    'value',
                    'evidence',
                    'evidenceOrObservation',
                    'evidenceOrDemoObservation',
                  ],
                  fallback: '',
                );

                final status = _firstAvailable(
                  item,
                  ['status'],
                  fallback: 'Not available',
                );

                final passed = status.toLowerCase() == 'pass' ||
                    status.toLowerCase() == 'passed';

                final failed = status.toLowerCase() == 'fail' ||
                    status.toLowerCase() == 'failed';

                final statusColor = failed
                    ? Colors.red
                    : passed
                        ? Colors.green
                        : Colors.orange;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (result.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          result,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionCard() {
    final rejected = _decision == 'Rejected';
    final color = rejected ? Colors.red : Colors.green;

    return Card(
      color: color.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              rejected ? Icons.cancel : Icons.verified,
              color: color,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Automatic Certification Decision',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _decision!,
                    style: TextStyle(
                      color: color,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Test Result: '
                    '${_uploadedReport?['testResult'] ?? 'Not available'}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w500,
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

  Widget _buildFailedResults() {
    final failedTests = _getReportList('failedTests');

    if (failedTests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.red.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  'Failed Tests / Compliance Checks',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...failedTests.map((item) {
              final name = _firstAvailable(
                item,
                [
                  'testName',
                  'parameter',
                  'testParameter',
                  'checkName',
                  'complianceCheck',
                  'name',
                ],
                fallback: 'Failed item',
              );

              final section = _firstAvailable(
                item,
                ['section'],
                fallback: '',
              );

              final status = _firstAvailable(
                item,
                ['status'],
                fallback: 'Failed',
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (section.isNotEmpty)
                      Text(
                        section,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    Text(
                      'Status: $status',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _selectReport() async {
    if (_busy) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    final bytes = file.bytes;

    if (bytes == null || bytes.isEmpty) {
      _showMessage('The selected PDF is empty or could not be read.',
          isError: true);
      return;
    }

    if (!file.name.toLowerCase().endsWith('.pdf')) {
      _showMessage('Please select a PDF file.', isError: true);
      return;
    }

    final signature = String.fromCharCodes(bytes.take(5));

    if (signature != '%PDF-') {
      _showMessage('The selected file is not a valid PDF.',
          isError: true);
      return;
    }

    if (_laboratoryID.isEmpty) {
      _showMessage('Laboratory ID is missing. Please log in again.',
          isError: true);
      return;
    }

    setState(() {
      _busy = true;
      _reportBytes = null;
      _fileName = null;
      _uploadedReport = null;
      _decision = null;
    });

    try {
      // Step 1: Ask the backend to pre-validate the PDF.
      await LaboratoryService.validateLabReport(
        reportBytes: bytes,
        fileName: file.name,
      );

      if (!mounted) return;

      // Step 2: Immediately upload the PDF.
      // The backend extracts tests and compliance results here.
      final report = await LaboratoryService.uploadLabReport(
        productId: widget.product.id,
        laboratoryID: _laboratoryID,
        reportBytes: bytes,
        fileName: file.name,
      );

      if (!mounted) return;

      final extractedDecision =
          report['certificationDecision']?.toString();

      if (extractedDecision != 'Certified' &&
          extractedDecision != 'Rejected') {
        throw Exception(
          'The backend did not return a valid certification decision.',
        );
      }

      setState(() {
        _reportBytes = bytes;
        _fileName = file.name;
        _uploadedReport = report;
        _decision = extractedDecision;
      });

      _showMessage(
        'PDF uploaded and analyzed successfully. '
        'Automatic decision: $extractedDecision.',
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _reportBytes = null;
        _fileName = null;
        _uploadedReport = null;
        _decision = null;
      });

      _showMessage(_cleanError(error), isError: true);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _previewReport() async {
    final bytes = _reportBytes;

    if (bytes == null) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Laboratory Report'),
          ),
          body: PdfPreview(
            build: (_) async => bytes,
            pdfFileName: _fileName ?? 'laboratory_report.pdf',
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: false,
            canChangePageFormat: false,
          ),
        ),
      ),
    );
  }

  Future<void> _submitVerification() async {
    if (_busy) return;

    if (!_reportReady) {
      _showMessage(
        'Please select a valid PDF and wait for its automatic analysis.',
        isError: true,
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_laboratoryID.isEmpty) {
      _showMessage('Laboratory ID is missing. Please log in again.',
          isError: true);
      return;
    }

    setState(() => _busy = true);

    try {
      // The backend independently extracts the report again.
      // It does not trust a decision supplied by the Flutter app.
      await LaboratoryService.verifyProduct(
        productId: widget.product.id,
        laboratoryID: _laboratoryID,
        remarks: _remarksController.text.trim(),
      );

      if (!mounted) return;

      _showMessage(
        'Product verification submitted successfully. '
        'Decision: $_decision.',
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      _showMessage(_cleanError(error), isError: true);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Product Verification'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verifying Laboratory',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      SelectableText('Laboratory ID: $_laboratoryID'),
                      SelectableText(
                        'Accreditation Number: '
                        '${widget.laboratoryData['labAccreditationNumber'] ?? 'Not available'}',
                      ),
                      const Divider(height: 28),
                      Text(
                        'Producer Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        'Producer Name: ${product.producerName}',
                      ),
                      SelectableText(
                        'Producer ID: ${product.producerID}',
                      ),
                      SelectableText(
                        'Farm Location: ${product.farmLocation}',
                      ),
                      const Divider(height: 28),
                      Text(
                        'Product Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        'Product Name: ${product.productName}',
                      ),
                      SelectableText('Product ID: ${product.id}'),
                      SelectableText('Category: ${product.category}'),
                      const SizedBox(height: 12),
                      const Text(
                        'Use these details when preparing the laboratory PDF.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Laboratory PDF Report',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Select the laboratory PDF. It will first be validated, '
                'then uploaded and analyzed automatically.',
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : _selectReport,
                icon: const Icon(Icons.upload_file),
                label: Text(
                  _reportBytes == null
                      ? 'Choose PDF Report'
                      : 'Choose Another PDF',
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                const Text(
                  'Validating and extracting information from the PDF...',
                  textAlign: TextAlign.center,
                ),
              ],
              if (_fileName != null) ...[
                const SizedBox(height: 8),
                Text('Selected: $_fileName'),
                TextButton.icon(
                  onPressed: _busy ? null : _previewReport,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Preview Report'),
                ),
              ],
              if (_uploadedReport != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              'Report uploaded successfully',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          'SHA-256: '
                          '${_uploadedReport!['fileHash'] ?? 'Not available'}',
                        ),
                        if (_uploadedReport!['reportID'] != null)
                          SelectableText(
                            'Report ID: ${_uploadedReport!['reportID']}',
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildDecisionCard(),
                _buildFailedResults(),
                _buildExtractedSection(
                  title: 'Extracted Laboratory Test Results',
                  items: _getReportList('laboratoryTests'),
                  icon: Icons.science,
                ),
                _buildExtractedSection(
                  title: 'Extracted Organic Compliance Review',
                  items: _getReportList('complianceChecks'),
                  icon: Icons.fact_check,
                ),
                if (_decision == 'Rejected' &&
                    _uploadedReport!['rejectionMessage'] != null)
                  Card(
                    color: Colors.red.withValues(alpha: 0.06),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        _uploadedReport!['rejectionMessage'].toString(),
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              Text(
                'Laboratory Remarks',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _remarksController,
                enabled: !_busy,
                minLines: 3,
                maxLines: 5,
                maxLength: 2000,
                decoration: const InputDecoration(
                  labelText: 'Laboratory Remarks',
                  hintText:
                      'Explain the verification outcome based on the report.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final remarks = (value ?? '').trim();

                  if (remarks.isEmpty) {
                    return 'Please enter laboratory remarks.';
                  }

                  if (remarks.length < 10) {
                    return 'Remarks must contain at least 10 characters.';
                  }

                  if (remarks.length > 2000) {
                    return 'Remarks cannot exceed 2000 characters.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'The certification decision is extracted automatically '
                'from the uploaded PDF. The backend rechecks the report '
                'before recording the verification on the blockchain.',
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _busy || !_reportReady
                    ? null
                    : _submitVerification,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.verified),
                label: Text(
                  _busy
                      ? 'Please wait...'
                      : 'Submit Final Verification',
                ),
              ),
              if (!_reportReady)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Upload and analyze a valid PDF to enable final verification.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
