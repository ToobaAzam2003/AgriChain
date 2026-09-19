import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/product_model.dart';
import 'product_service.dart';

class LaboratoryService {
  // ==========================================================
  // Get products waiting for laboratory verification
  // ==========================================================

  static Future<List<Product>> getVerificationRequests() async {
    final response = await http.get(
      Uri.parse(ApiConstants.laboratoryVerificationRequests),
      headers: {'Content-Type': 'application/json'},
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      final List<dynamic> products = data['data'] as List<dynamic>? ?? [];

      return products
          .map(
            (item) => ProductService.mapToProduct(item as Map<String, dynamic>),
          )
          .toList();
    }

    throw Exception(data['message'] ?? 'Failed to load verification requests.');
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
    final response = await http.put(
      Uri.parse('${ApiConstants.verifyProduct}/$productId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'laboratoryID': laboratoryID,
        'testResult': testResult.trim(),
        'remarks': remarks.trim(),
        'decision': decision,
      }),
    );

    final Map<String, dynamic> data = _decodeResponse(response);

    if (response.statusCode == 200 && data['success'] == true) {
      return ProductService.mapToProduct(data['data'] as Map<String, dynamic>);
    }

    throw Exception(data['message'] ?? 'Product verification failed.');
  }

  // ==========================================================
  // Safely decode backend response
  // ==========================================================

  static Map<String, dynamic> _decodeResponse(http.Response response) {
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
