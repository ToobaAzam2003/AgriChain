import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class AdminService {
  // =====================================================
  // GET PENDING REQUESTS
  // =====================================================

  Future<List<dynamic>> getPendingRequests() async {
    final response = await http.get(Uri.parse(ApiConstants.pendingRequests));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      List<dynamic> producers = data["data"]["producers"] ?? [];

      List<dynamic> laboratories = data["data"]["laboratories"] ?? [];

      return [
        ...producers.map((user) => {...user, "role": "Producer"}),

        ...laboratories.map((user) => {...user, "role": "Laboratory"}),
      ];
    }

    throw Exception(data["message"] ?? "Failed to load pending requests");
  }

  // =====================================================
  // GET ALL LABORATORIES
  // =====================================================

  Future<List<dynamic>> getAllLaboratories() async {
    final response = await http.get(Uri.parse(ApiConstants.laboratories));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'] ?? [];
    }

    throw Exception(data['message'] ?? 'Failed to load laboratories');
  }

  // =====================================================
  // GET ALL PRODUCERS
  // =====================================================

  Future<List<dynamic>> getAllProducers() async {
    final response = await http.get(Uri.parse(ApiConstants.producers));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'] ?? [];
    }

    throw Exception(data['message'] ?? 'Failed to load producers');
  }

  // =====================================================
  // GET ALL PRODUCTS
  // =====================================================

  Future<List<dynamic>> getAllProducts() async {
    final response = await http.get(Uri.parse(ApiConstants.adminProducts));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'] ?? [];
    }

    throw Exception(data['message'] ?? 'Failed to load products');
  }
  // =====================================================
  // FOR DASHBOARD
  // =====================================================

  Future<List<dynamic>> getAllUsers() async {
    return await getPendingRequests();
  }

  Future<List<dynamic>> getPendingUsers() async {
    return await getPendingRequests();
  }

  // =====================================================
  // APPROVE USER
  // =====================================================

  Future<void> approveUser(String id, String role) async {
    bool success = false;

    if (role == "Producer") {
      success = await approveProducer(id);
    } else {
      success = await approveLaboratory(id);
    }

    if (!success) {
      throw Exception("Approval failed");
    }
  }

  // =====================================================
  // REJECT USER
  // =====================================================

  Future<void> rejectUser(String id, String role) async {
    bool success = false;

    if (role == "Producer") {
      success = await rejectProducer(id);
    } else {
      success = await rejectLaboratory(id);
    }

    if (!success) {
      throw Exception("Rejection failed");
    }
  }

  // =====================================================
  // APPROVE PRODUCER
  // =====================================================

  Future<bool> approveProducer(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.approveProducer}/$id"),
    );

    final data = jsonDecode(response.body);

    return response.statusCode == 200 && data["success"] == true;
  }

  // =====================================================
  // REJECT PRODUCER
  // =====================================================

  Future<bool> rejectProducer(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.rejectProducer}/$id"),
    );

    final data = jsonDecode(response.body);

    return response.statusCode == 200 && data["success"] == true;
  }

  // =====================================================
  // APPROVE LABORATORY
  // =====================================================

  Future<bool> approveLaboratory(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.approveLaboratory}/$id"),
    );

    final data = jsonDecode(response.body);

    return response.statusCode == 200 && data["success"] == true;
  }

  // =====================================================
  // REJECT LABORATORY
  // =====================================================

  Future<bool> rejectLaboratory(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.rejectLaboratory}/$id"),
    );

    final data = jsonDecode(response.body);

    return response.statusCode == 200 && data["success"] == true;
  }
}
