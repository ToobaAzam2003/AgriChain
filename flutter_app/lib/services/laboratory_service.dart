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

  static Future<List<Laboratory>>
      getApprovedLaboratories() async {
    final response = await http.get(
      Uri.parse(
        ApiConstants.approvedLaboratories,
      ),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    final Map<String, dynamic> data =
        _decodeResponse(response);

    if (response.statusCode == 200 &&
        data['success'] == true) {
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
      data['message'] ??
          'Failed to load approved laboratories.',
    );
  }

  // ==========================================================
  // Get products waiting for THIS laboratory's verification
  // ==========================================================

  static Future<List<Product>>
      getVerificationRequests({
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

    final Map<String, dynamic> data =
        _decodeResponse(response);

    if (response.statusCode == 200 &&
        data['success'] == true) {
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
      data['message'] ??
          'Failed to load verification requests.',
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
    headers: {'Content-Type': 'application/json'},
  );

  final Map<String, dynamic> data =
      _decodeResponse(response);

  if (response.statusCode == 200 &&
      data['success'] == true) {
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
    data['message'] ??
        'Failed to load verified products.',
  );
}
  

  // ==========================================================
  // Submit product verification
  // ==========================================================

  static Future<Product> verifyProduct({
    required String productId,
    required String laboratoryID,
    required String testResult,
    required String remarks,
    required String decision,
  }) async {
    if (laboratoryID.trim().isEmpty) {
      throw Exception(
        'Laboratory ID is missing. Please log in again.',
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
        'testResult': testResult.trim(),
        'remarks': remarks.trim(),
        'decision': decision,
      }),
    );

    final Map<String, dynamic> data =
        _decodeResponse(response);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      return ProductService.mapToProduct(
        data['data'] as Map<String, dynamic>,
      );
    }

    throw Exception(
      data['message'] ??
          'Product verification failed.',
    );
  }

  // ==========================================================
  // Upload laboratory PDF report
  // ==========================================================

  static Future<Map<String, dynamic>>
      uploadLabReport({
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
        'Generated laboratory report is empty.',
      );
    }

    final uri = Uri.parse(
      '${ApiConstants.uploadLabReport}/$productId',
    );

    final request = http.MultipartRequest(
      'POST',
      uri,
    );

    request.fields['laboratoryID'] =
        laboratoryID.trim();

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

    final streamedResponse =
        await request.send();

    final response =
        await http.Response.fromStream(
      streamedResponse,
    );

    final Map<String, dynamic> data =
        _decodeResponse(response);

    if (response.statusCode == 201 &&
        data['success'] == true) {
      return data['data']
          as Map<String, dynamic>;
    }

    throw Exception(
      data['message'] ??
          'Laboratory report upload failed.',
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
      final contentType =
          response.headers['content-type'] ?? '';

      if (!contentType.contains(
        'application/pdf',
      )) {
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

    String message =
        'Failed to retrieve laboratory report.';

    try {
      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is Map<String, dynamic> &&
          decoded['message'] != null) {
        message =
            decoded['message'].toString();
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
      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'success': false,
        'message':
            'Invalid response received from server.',
      };
    } catch (_) {
      return {
        'success': false,
        'message':
            'Could not read the response from the server.',
      };
    }
  }
}
