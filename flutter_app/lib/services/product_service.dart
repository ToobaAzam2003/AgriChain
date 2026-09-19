import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/product_model.dart';

class ProductService {
  // ==========================================================
  // Convert JSON to Product Model
  // ==========================================================

  static Product mapToProduct(Map<String, dynamic> json) {
    return Product(
      id: json['_id']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      producerID: json['producerID']?.toString() ?? '',
      producerName: json['producerName']?.toString() ?? '',
      farmLocation: json['farmLocation']?.toString() ?? '',
      harvestDate: json['harvestDate']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      organicStatus: json['organicStatus']?.toString() ?? 'Pending',
      laboratoryID: json['laboratoryID']?.toString() ?? '',
      laboratoryName: json['laboratoryName']?.toString() ?? '',
      testResult: json['testResult']?.toString() ?? '',
      labRemarks: json['labRemarks']?.toString() ?? '',
      certificationDate: json['certificationDate']?.toString() ?? '',
      blockchainHash: json['blockchainHash']?.toString() ?? '',
    );
  }

  // ==========================================================
  // Register Product
  // ==========================================================

  static Future<bool> addProduct(Map<String, dynamic> product) async {
    final response = await http.post(
      Uri.parse(ApiConstants.addProduct),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product),
    );

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['success'] == true) {
      return true;
    }

    throw Exception(data['message'] ?? 'Product registration failed');
  }

  //==========================================================
  // Request for Lab Verification
  // ==========================================================
  static Future<void> requestLabVerification(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.requestVerification}/$id"),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data["success"] != true) {
      throw Exception(data["message"] ?? "Verification request failed");
    }
  }
  // ==========================================================
  // Get All Products
  // ==========================================================

  static Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse(ApiConstants.getProducts));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return (data['data'] as List).map((item) => mapToProduct(item)).toList();
    }

    throw Exception(data['message'] ?? 'Failed to load products');
  }

  // ==========================================================
  // Get Product By ID
  // ==========================================================

  static Future<Product?> getProductById(String id) async {
    final response = await http.get(Uri.parse("${ApiConstants.product}/$id"));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return mapToProduct(data['data']);
    }

    return null;
  }
}
