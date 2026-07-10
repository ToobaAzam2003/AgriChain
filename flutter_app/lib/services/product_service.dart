import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/product_model.dart';

class ProductService {
  static Product mapToProduct(Map<String, dynamic> json) {
    return Product(
      id: json['productID'] ?? '',
      productName: json['productName'] ?? '',
      origin: json['farmLocation'] ?? '',
      productionDate: json['harvestDate'] ?? '',
      farmingMethod: json['category'] ?? '',
      certificationStatus: json['organicStatus'] ?? 'Pending',
      producerName: json['producerEmail'] ?? 'Producer',
    );
  }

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

  static Future<List<Product>> getProducts({String? producerEmail}) async {
    String url = ApiConstants.getProducts;

    if (producerEmail != null && producerEmail.isNotEmpty) {
      url = "$url?producerEmail=$producerEmail";
    }

    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return (data['data'] as List)
          .map((item) => mapToProduct(item))
          .toList();
    }

    throw Exception(data['message'] ?? 'Failed to load products');
  }

  static Future<Product?> getProductById(String id) async {
    final response =
    await http.get(Uri.parse("${ApiConstants.getProducts}/$id"));
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return mapToProduct(data['data']);
    }
    return null;
  }

  static Future<List<Product>> getProductsByStatus(String status) async {
    final url = "${ApiConstants.getProducts}?status=$status";

    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return (data['data'] as List)
          .map((item) => mapToProduct(item))
          .toList();
    }

    throw Exception(data['message'] ?? 'Failed to load products');
  }

  static Future<void> deleteProduct(String id) async {
    await http.delete(Uri.parse("${ApiConstants.deleteProduct}/$id"));
  }

  static Future<void> updateProduct(Product product) async {
    await http.put(
      Uri.parse("${ApiConstants.updateProduct}/${product.id}"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "productName": product.productName,
        "farmLocation": product.origin,
        "harvestDate": product.productionDate,
        "category": product.farmingMethod,
        "organicStatus": product.certificationStatus,
      }),
    );
  }

  static Future<void> requestLabVerification(String id) async {
    await http.put(
      Uri.parse("${ApiConstants.updateProduct}/$id"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "organicStatus": "Verification Requested",
      }),
    );
  }
}