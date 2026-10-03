import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/product_model.dart';
import '../models/lab_test_definition.dart';
import '../models/organic_compliance_definition.dart';

class LabReportGenerator {
  // ============================================================
  // GENERATE LABORATORY VERIFICATION REPORT
  // ============================================================

  static Future<Uint8List> generate({
    required Product product,
    required Map<String, dynamic> laboratoryData,
    required List<LabTestDefinition> labTests,
    required Map<String, String> testResults,
    required Map<String, String> testValues,
    required List<OrganicComplianceDefinition> complianceChecks,
    required Map<String, bool> complianceResults,
    required String remarks,
    required String overallResult,
    required String decision,
  }) async {
    final pdf = pw.Document();

    final laboratoryID =
        laboratoryData['laboratoryID']?.toString() ?? 'N/A';

    final laboratoryName =
        laboratoryData['fullName']?.toString() ??
            laboratoryData['laboratoryName']?.toString() ??
            'Laboratory';

    final accreditationNumber =
        laboratoryData['accreditationNumber']?.toString() ?? 'N/A';

    final laboratoryLocation =
        laboratoryData['laboratoryLocation']?.toString() ??
            laboratoryData['location']?.toString() ??
            'N/A';

    final contactNumber =
        laboratoryData['contactNumber']?.toString() ?? 'N/A';

    final generatedAt = DateTime.now();

    final reportId =
        'AGR-${product.id}-${generatedAt.millisecondsSinceEpoch}';

    final isCertified = decision == 'Certified';

    final decisionText =
        isCertified ? 'CERTIFIED' : 'REJECTED';

    final decisionColor =
        isCertified
            ? PdfColors.green700
            : PdfColors.red700;

    // ============================================================
    // PDF PAGE
    // ============================================================

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),

        header: (context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 15),
            child: pw.Row(
              mainAxisAlignment:
                  pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment:
                  pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment:
                      pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'AgriChain',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.green700,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Laboratory Verification System',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'REPORT ID\n$reportId',
                  textAlign: pw.TextAlign.right,
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          );
        },

        footer: (context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(top: 15),
            padding: const pw.EdgeInsets.only(top: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(
                  color: PdfColors.grey400,
                  width: 0.5,
                ),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment:
                  pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'AgriChain Laboratory Verification Record',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          );
        },

        build: (context) => [
          // ======================================================
          // TITLE
          // ======================================================

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: PdfColors.green50,
              borderRadius:
                  pw.BorderRadius.circular(8),
              border: pw.Border.all(
                color: PdfColors.green300,
              ),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                  'LABORATORY VERIFICATION REPORT',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 17,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green800,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Organic Food Traceability Record',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 18),

          // ======================================================
          // IMPORTANT DISCLAIMER
          // ======================================================

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.orange50,
              border: pw.Border.all(
                color: PdfColors.orange300,
              ),
              borderRadius:
                  pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              crossAxisAlignment:
                  pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'NOTE',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 9,
                    color: PdfColors.orange900,
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Text(
                    'This document records laboratory verification '
                    'information submitted through AgriChain. '
                    'It is a traceability and verification record '
                    'and does not itself constitute an official '
                    'organic certification issued by a certification body.',
                    style: const pw.TextStyle(
                      fontSize: 8.5,
                      color: PdfColors.grey800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // ======================================================
          // PRODUCT INFORMATION
          // ======================================================

          _sectionTitle('1. Product Information'),

          pw.SizedBox(height: 8),

          _informationTable([
            ['Product ID', product.id],
            ['Product Name', product.productName],
            ['Category', product.category],
            ['Producer', product.producerName],
            ['Farm Location', product.farmLocation],
            ['Harvest Date', product.harvestDate],
            [
              'Description',
              product.description.isEmpty
                  ? 'N/A'
                  : product.description,
            ],
          ]),

          pw.SizedBox(height: 18),

          // ======================================================
          // LABORATORY INFORMATION
          // ======================================================

          _sectionTitle('2. Laboratory Information'),

          pw.SizedBox(height: 8),

          _informationTable([
            ['Laboratory ID', laboratoryID],
            ['Laboratory Name', laboratoryName],
            ['Accreditation Number', accreditationNumber],
            ['Laboratory Location', laboratoryLocation],
            ['Contact Number', contactNumber],
          ]),

          pw.SizedBox(height: 18),

          // ======================================================
          // LABORATORY TESTS
          // ======================================================

          _sectionTitle('3. Laboratory Tests'),

          pw.SizedBox(height: 5),

          pw.Text(
            'The following laboratory test results were entered '
            'by the verifying laboratory for this product.',
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),

          pw.SizedBox(height: 8),

          _laboratoryTestsTable(
            labTests: labTests,
            testResults: testResults,
            testValues: testValues,
          ),

          pw.SizedBox(height: 18),

          // ======================================================
          // ORGANIC COMPLIANCE
          // ======================================================

          _sectionTitle(
            '4. Organic Production Compliance Checks',
          ),

          pw.SizedBox(height: 5),

          pw.Text(
            'These checks record the production and traceability '
            'information reviewed by the laboratory. They are '
            'separate from laboratory measurements.',
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),

          pw.SizedBox(height: 8),

          _complianceTable(
            complianceChecks: complianceChecks,
            complianceResults: complianceResults,
          ),

          pw.SizedBox(height: 18),

          // ======================================================
          // RESULT SUMMARY
          // ======================================================

          _sectionTitle('5. Verification Result'),

          pw.SizedBox(height: 8),

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: isCertified
                  ? PdfColors.green50
                  : PdfColors.red50,
              border: pw.Border.all(
                color: decisionColor,
              ),
              borderRadius:
                  pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment:
                  pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment:
                      pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Overall Laboratory Result',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      overallResult.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: decisionColor,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment:
                      pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Final AgriChain Verification Decision',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        color: decisionColor,
                        borderRadius:
                            pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        decisionText,
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 18),

          // ======================================================
          // REMARKS
          // ======================================================

          _sectionTitle('6. Laboratory Remarks'),

          pw.SizedBox(height: 8),

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                color: PdfColors.grey300,
              ),
              borderRadius:
                  pw.BorderRadius.circular(5),
            ),
            child: pw.Text(
              remarks.trim().isEmpty
                  ? 'No remarks provided.'
                  : remarks.trim(),
              style: const pw.TextStyle(
                fontSize: 9,
                lineSpacing: 2,
              ),
            ),
          ),

          pw.SizedBox(height: 20),

          // ======================================================
          // REPORT METADATA
          // ======================================================

          _sectionTitle('7. Report Record'),

          pw.SizedBox(height: 8),

          _informationTable([
            ['Report ID', reportId],
            [
              'Generated At',
              _formatDateTime(generatedAt),
            ],
            ['Product ID', product.id],
            ['Laboratory ID', laboratoryID],
          ]),

          pw.SizedBox(height: 20),

          // ======================================================
          // SIGN-OFF AREA
          // ======================================================

          pw.Row(
            children: [
              pw.Expanded(
                child: _signatureBox(
                  'Verified By',
                  laboratoryName,
                ),
              ),
              pw.SizedBox(width: 20),
              pw.Expanded(
                child: _signatureBox(
                  'Verification Date',
                  _formatDate(generatedAt),
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 22),

          // ======================================================
          // TRACEABILITY NOTE
          // ======================================================

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius:
                  pw.BorderRadius.circular(5),
            ),
            child: pw.Text(
              'Traceability: The generated laboratory report is '
              'stored by the AgriChain backend. A SHA-256 hash of '
              'the report file is calculated during upload and '
              'used as part of the blockchain verification record. '
              'The blockchain stores the verification record and '
              'file hash rather than the PDF file itself.',
              style: const pw.TextStyle(
                fontSize: 8,
                color: PdfColors.grey700,
              ),
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  static pw.Widget _sectionTitle(String title) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.only(
        bottom: 6,
      ),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            color: PdfColors.green600,
            width: 1,
          ),
        ),
      ),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.green800,
        ),
      ),
    );
  }

  // ============================================================
  // INFORMATION TABLE
  // ============================================================

  static pw.Widget _informationTable(
    List<List<String>> rows,
  ) {
    return pw.Table(
      columnWidths: {
        0: const pw.FlexColumnWidth(1.6),
        1: const pw.FlexColumnWidth(3.4),
      },
      border: pw.TableBorder.all(
        color: PdfColors.grey300,
        width: 0.5,
      ),
      children: rows.map((row) {
        return pw.TableRow(
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(7),
              color: PdfColors.grey100,
              child: pw.Text(
                row[0],
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Container(
              padding: const pw.EdgeInsets.all(7),
              child: pw.Text(
                row[1],
                style: const pw.TextStyle(
                  fontSize: 8.5,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  // ============================================================
  // LABORATORY TEST TABLE
  // ============================================================

  static pw.Widget _laboratoryTestsTable({
    required List<LabTestDefinition> labTests,
    required Map<String, String> testResults,
    required Map<String, String> testValues,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey300,
        width: 0.5,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.2),
        1: const pw.FlexColumnWidth(1.6),
        2: const pw.FlexColumnWidth(1.0),
        3: const pw.FlexColumnWidth(1.0),
      },
      children: [
        _tableHeader([
          'Test',
          'Measured Value',
          'Unit',
          'Status',
        ]),
        ...labTests.map((test) {
          final value =
              testValues[test.name]?.trim() ?? '';

          final result =
              testResults[test.name] ?? 'N/A';

          return pw.TableRow(
            children: [
              _tableCell(test.name),
              _tableCell(
                value.isEmpty ? 'N/A' : value,
              ),
              _tableCell(
                test.unit.isEmpty
                    ? '-'
                    : test.unit,
              ),
              _statusCell(result),
            ],
          );
        }),
      ],
    );
  }

  // ============================================================
  // COMPLIANCE TABLE
  // ============================================================

  static pw.Widget _complianceTable({
    required List<OrganicComplianceDefinition>
        complianceChecks,
    required Map<String, bool> complianceResults,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey300,
        width: 0.5,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(3.8),
        1: const pw.FlexColumnWidth(1.2),
      },
      children: [
        _tableHeader([
          'Compliance Check',
          'Status',
        ]),
        ...complianceChecks.map((check) {
          final passed =
              complianceResults[check.name] ?? false;

          return pw.TableRow(
            children: [
              _tableCell(check.name),
              _statusCell(
                passed ? 'Verified' : 'Not Verified',
              ),
            ],
          );
        }),
      ],
    );
  }

  // ============================================================
  // TABLE HEADER
  // ============================================================

  static pw.TableRow _tableHeader(
    List<String> values,
  ) {
    return pw.TableRow(
      children: values.map((value) {
        return pw.Container(
          padding: const pw.EdgeInsets.all(7),
          color: PdfColors.green700,
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // TABLE CELL
  // ============================================================

  static pw.Widget _tableCell(String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(7),
      child: pw.Text(
        value,
        style: const pw.TextStyle(
          fontSize: 8,
        ),
      ),
    );
  }

  // ============================================================
  // STATUS CELL
  // ============================================================

  static pw.Widget _statusCell(String status) {
    final normalized = status.toLowerCase();

    final isPass =
        normalized == 'pass' ||
        normalized == 'verified';

    return pw.Container(
      padding: const pw.EdgeInsets.all(7),
      child: pw.Text(
        status,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: isPass
              ? PdfColors.green700
              : PdfColors.red700,
        ),
      ),
    );
  }

  // ============================================================
  // SIGNATURE BOX
  // ============================================================

  static pw.Widget _signatureBox(
    String title,
    String value,
  ) {
    return pw.Container(
      height: 65,
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(
          color: PdfColors.grey400,
        ),
        borderRadius:
            pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment:
            pw.CrossAxisAlignment.start,
        mainAxisAlignment:
            pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey700,
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  static String _formatDateTime(DateTime dateTime) {
    final date = _formatDate(dateTime);

    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute =
        dateTime.minute.toString().padLeft(2, '0');

    return '$date $hour:$minute';
  }

  static String _formatDate(DateTime dateTime) {
    final day =
        dateTime.day.toString().padLeft(2, '0');

    final month =
        dateTime.month.toString().padLeft(2, '0');

    return '$day/$month/${dateTime.year}';
  }
}