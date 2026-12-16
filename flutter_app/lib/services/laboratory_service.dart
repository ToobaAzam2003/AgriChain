
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../constants/api_constants.dart';
import '../models/laboratory_model.dart';
import '../models/product_model.dart';
import 'product_service.dart';

class LaboratoryService {
  // ==========================================================
  // Get approved laboratories
  // ==========================================================

  static Future<List<Laboratory>> getApprovedLaboratories() async {
    final response = await http.get(
      Uri.parse(ApiConstants.approvedLaboratories),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      final List<dynamic> laboratories =
          data['data'] as List<dynamic>? ?? [];

      return laboratories
          .map(
            (item) => Laboratory.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Failed to load approved laboratories.',
    );
  }

  // ==========================================================
  // Get products waiting for THIS laboratory's verification
  // ==========================================================

  static Future<List<Product>> getVerificationRequests({
    required String laboratoryID,
  }) async {
    if (laboratoryID.trim().isEmpty) {
      throw Exception(
        'Laboratory ID is missing. Please log in again.',
      );
    }

    final uri = Uri.parse(
      '${ApiConstants.laboratoryVerificationRequests}'
      '?laboratoryID=${Uri.encodeComponent(laboratoryID.trim())}',
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      final List<dynamic> products =
          data['data'] as List<dynamic>? ?? [];

      return products
          .map(
            (item) => ProductService.mapToProduct(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Failed to load verification requests.',
    );
  }

  // ==========================================================
  // Get products already verified by THIS laboratory
  // ==========================================================

  static Future<List<Product>> getVerifiedProducts({
    required String laboratoryID,
  }) async {
    if (laboratoryID.trim().isEmpty) {
      throw Exception(
        'Laboratory ID is missing. Please log in again.',
      );
    }

    final uri = Uri.parse(
      '${ApiConstants.laboratoryVerifiedProducts}'
      '?laboratoryID=${Uri.encodeComponent(laboratoryID.trim())}',
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      final List<dynamic> products =
          data['data'] as List<dynamic>? ?? [];

      return products
          .map(
            (item) => ProductService.mapToProduct(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Failed to load verified products.',
    );
  }

  // ==========================================================
  // Submit final product verification
  // The backend independently evaluates the stored PDF.
  // ==========================================================

  static Future<Product> verifyProduct({
    required String productId,
    required String laboratoryID,
    required String remarks,
  }) async {
    if (laboratoryID.trim().isEmpty) {
      throw Exception(
        'Laboratory ID is missing. Please log in again.',
      );
    }

    if (remarks.trim().length < 10) {
      throw Exception(
        'Laboratory remarks must contain at least 10 characters.',
      );
    }

    final response = await http.put(
      Uri.parse(
        '${ApiConstants.verifyProduct}/$productId',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'laboratoryID': laboratoryID.trim(),
        'remarks': remarks.trim(),
      }),
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      final dynamic responseData = data['data'];

      if (responseData is! Map<String, dynamic>) {
        throw Exception(
          'Invalid product verification response from server.',
        );
      }

      // The backend response contains the product along with
      // extraction and verification information.
      final dynamic productData =
          responseData['product'] ?? responseData;

      if (productData is! Map<String, dynamic>) {
        throw Exception(
          'Product information was missing from the server response.',
        );
      }

      return ProductService.mapToProduct(productData);
    }

    throw Exception(
      data['message'] ?? 'Product verification failed.',
    );
  }

  // ==========================================================
  // Validate laboratory PDF before uploading it
  // ==========================================================

  static Future<Map<String, dynamic>> validateLabReport({
    required Uint8List reportBytes,
    required String fileName,
  }) async {
    if (reportBytes.isEmpty) {
      throw Exception('The selected PDF is empty.');
    }

    if (!fileName.toLowerCase().endsWith('.pdf')) {
      throw Exception('Please select a PDF file.');
    }

    final validationUri = Uri.parse(
      ApiConstants.validateLabReport,
    );

    final request = http.MultipartRequest(
      'POST',
      validationUri,
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'labReport',
        reportBytes,
        filename: fileName,
        contentType: MediaType(
          'application',
          'pdf',
        ),
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'The selected PDF was rejected.',
    );
  }

  // ==========================================================
  // Upload laboratory PDF report and extract its contents
  // ==========================================================

  static Future<Map<String, dynamic>> uploadLabReport({
    required String productId,
    required String laboratoryID,
    required Uint8List reportBytes,
    required String fileName,
  }) async {
    if (laboratoryID.trim().isEmpty) {
      throw Exception(
        'Laboratory ID is missing. Please log in again.',
      );
    }

    if (reportBytes.isEmpty) {
      throw Exception(
        'The selected laboratory report is empty.',
      );
    }

    if (!fileName.toLowerCase().endsWith('.pdf')) {
      throw Exception(
        'Please select a PDF file.',
      );
    }

    final uri = Uri.parse(
      '${ApiConstants.uploadLabReport}/$productId',
    );

    final request = http.MultipartRequest(
      'POST',
      uri,
    );

    request.fields['laboratoryID'] = laboratoryID.trim();

    request.files.add(
      http.MultipartFile.fromBytes(
        'labReport',
        reportBytes,
        filename: fileName,
        contentType: MediaType(
          'application',
          'pdf',
        ),
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 201 && data['success'] == true) {
      final dynamic reportData = data['data'];

      if (reportData is Map<String, dynamic>) {
        return reportData;
      }

      throw Exception(
        'The server did not return the extracted laboratory report.',
      );
    }

    throw Exception(
      data['message'] ?? 'Laboratory report upload failed.',
    );
  }

  // ==========================================================
  // Get laboratory PDF report
  // ==========================================================

  static Future<Uint8List> getLabReport({
    required String productId,
  }) async {
    if (productId.trim().isEmpty) {
      throw Exception(
        'Product ID is missing.',
      );
    }

    final uri = Uri.parse(
      '${ApiConstants.getLabReport}/${productId.trim()}',
    );

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/pdf',
      },
    );

    if (response.statusCode == 200) {
      final contentType = response.headers['content-type'] ?? '';

      if (!contentType.contains('application/pdf')) {
        throw Exception(
          'The laboratory report is not a valid PDF.',
        );
      }

      if (response.bodyBytes.isEmpty) {
        throw Exception(
          'The laboratory report is empty.',
        );
      }

      return response.bodyBytes;
    }

    String message = 'Failed to retrieve laboratory report.';

    try {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic> &&
          decoded['message'] != null) {
        message = decoded['message'].toString();
      }
    } catch (_) {
      // Response was not JSON.
    }

    throw Exception(message);
  }

  // ==========================================================
  // Check whether a laboratory report exists
  // ==========================================================

  static Future<bool> hasLabReport({
    required String productId,
  }) async {
    try {
      await getLabReport(
        productId: productId,
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  // ==========================================================
  // Safely decode backend response
  // ==========================================================

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'success': false,
        'message': 'Invalid response received from server.',
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Could not read the response from the server.',
      };
    }
  }
}
