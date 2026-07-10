import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class AdminService {
  Future<List<dynamic>> getPendingUsers() async {
    final response = await http.get(Uri.parse(ApiConstants.pendingUsers));
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Failed to load pending users');
    }
  }

  Future<bool> approveUser(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.approveUser}/$id"),
    );

    final data = jsonDecode(response.body);
    return response.statusCode == 200 && data['success'] == true;
  }

  Future<bool> rejectUser(String id) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.rejectUser}/$id"),
    );

    final data = jsonDecode(response.body);
    return response.statusCode == 200 && data['success'] == true;
  }

  Future<List<dynamic>> getAllUsers() async {
    final response = await http.get(Uri.parse("${ApiConstants.baseUrl}/auth/users"));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Failed to load users');
    }
  }
}