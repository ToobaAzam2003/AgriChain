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

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _selectReport() async {
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
        withData: true,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes;
      if (!file.name.toLowerCase().endsWith('.pdf') ||
          bytes == null ||
          bytes.isEmpty) {
        throw Exception('Please choose a non-empty PDF report.');
      }
      // A basic signature check; the server must also validate uploads.
      final header = String.fromCharCodes(bytes.take(1024));
      if (!header.contains('%PDF-')) {
        throw Exception('The selected file does not have a PDF header.');
      }
      setState(() {
        _reportBytes = bytes;
        _fileName = file.name;
        _uploadedReport = null;
      });
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _previewReport() async {
    final bytes = _reportBytes;
    if (bytes == null) return;
    final name = _fileName ?? 'laboratory_report.pdf';
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Laboratory Report')),
          body: PdfPreview(
            build: (_) async => bytes,
            pdfFileName: name,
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
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    if (_laboratoryID.isEmpty) {
      _showMessage('Laboratory ID is missing. Please log in again.');
      return;
    }
    if (_reportBytes == null || _fileName == null) {
      _showMessage('Please choose a PDF report before submitting.');
      return;
    }
    final decision = _decision;
    if (decision == null) return;
    setState(() => _busy = true);
    try {
      // Keep the successful upload when retrying a failed verification.
      // Selecting a different file clears this metadata and uploads again.
      if (_uploadedReport == null) {
        final report = await LaboratoryService.uploadLabReport(
          productId: widget.product.id,
          laboratoryID: _laboratoryID,
          reportBytes: _reportBytes!,
          fileName: _fileName!,
        );
        if (!mounted) return;
        setState(() => _uploadedReport = report);
      }
      await LaboratoryService.verifyProduct(
        productId: widget.product.id,
        laboratoryID: _laboratoryID,
        // Preserve the existing backend and chaincode field values.
        testResult: decision == 'Certified' ? 'Passed' : 'Failed',
        remarks: _remarksController.text.trim(),
        decision: decision,
      );
      if (!mounted) return;
      _showMessage('Product marked as $decision. Verification recorded.');
      Navigator.of(context).pop(true);
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Product Verification')),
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
                      SelectableText('Producer Name: ${product.producerName}'),
                      SelectableText('Producer ID: ${product.producerID}'),
                      SelectableText('Farm Location: ${product.farmLocation}'),

                      const Divider(height: 28),

                      Text(
                        'Product Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      SelectableText('Product Name: ${product.productName}'),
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
              const SizedBox(height: 16),
              Text(
                'Laboratory PDF Report',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose an existing laboratory report from your device. '
                'Review the report and select the certification decision below.',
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
                const Text('Report uploaded successfully.'),
                const SizedBox(height: 8),
                SelectableText(
                  'SHA-256: ${_uploadedReport!['fileHash'] ?? ''}',
                ),
              ],
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _decision,
                decoration: const InputDecoration(
                  labelText: 'Certification Decision',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Certified',
                    child: Text('Certified'),
                  ),
                  DropdownMenuItem(value: 'Rejected', child: Text('Rejected')),
                ],
                onChanged: _busy
                    ? null
                    : (value) {
                        setState(() => _decision = value);
                      },
                validator: (value) => value == null
                    ? 'Please select a certification decision.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _remarksController,
                enabled: !_busy,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Laboratory Remarks',
                  hintText:
                      'Explain the decision based on the uploaded report.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Please enter laboratory remarks.'
                    : null,
              ),
              const SizedBox(height: 12),
              const Text(
                'The laboratory makes this decision after reviewing the report. '
                'The app does not extract or assess PDF test results automatically.',
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _busy ? null : _submitVerification,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.verified),
                label: Text(
                  _busy ? 'Please wait...' : 'Upload & Submit Verification',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
