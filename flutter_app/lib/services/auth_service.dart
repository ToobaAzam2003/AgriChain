import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class AuthService {
  // ==========================
  // Login
  // ==========================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String role,
  }) async {
    String loginUrl;

    // Select login API according to role
    if (role == "Producer") {
      loginUrl = ApiConstants.producerLogin;
    } else if (role == "Laboratory") {
      loginUrl = ApiConstants.laboratoryLogin;
    } else if (role == "Admin") {
      loginUrl = ApiConstants.adminLogin;
    } else {
      throw Exception("Invalid role");
    }

    final response = await http.post(
      Uri.parse(loginUrl),

      headers: {'Content-Type': 'application/json'},

      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  // ==========================
  // Registration
  // ==========================
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String licenseNumber,
    required String location,
    required String contact,
  }) async {
    late String registerUrl;
    late Map<String, dynamic> requestBody;

    if (role == 'Producer') {
      registerUrl = ApiConstants.producerRegister;

      requestBody = {
        'fullName': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'farmLicenseNumber': licenseNumber.trim(),
        'farmLocation': location.trim(),
        'contactNumber': contact.trim(),
      };
    } else if (role == 'Laboratory') {
      registerUrl = ApiConstants.laboratoryRegister;

      requestBody = {
        'fullName': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'labAccreditationNumber': licenseNumber.trim(),
        'labLocation': location.trim(),
        'contactNumber': contact.trim(),
      };
    } else {
      throw Exception('Only Producer and Laboratory can register');
    }

    final response = await http.post(
      Uri.parse(registerUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    final Map<String, dynamic> data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['success'] == true) {
      return true;
    }

    throw Exception(data['message'] ?? 'Registration failed');
  }

  // ==========================
  // Logout
  // ==========================

  Future<void> logout() async {
    // Later add token/session clearing here
  }
}
