import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

class AuthService {
  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  // --------------------------------------------------
  // Save token
  // --------------------------------------------------

  static Future<void> saveToken(String token) async {
    await storage.write(
      key: "auth_token",
      value: token,
    );
  }

  // --------------------------------------------------
  // Get token
  // --------------------------------------------------

  static Future<String?> getToken() async {
    return await storage.read(
      key: "auth_token",
    );
  }

  // --------------------------------------------------
  // Remove token
  // --------------------------------------------------

  static Future<void> logout() async {
    await storage.delete(
      key: "auth_token",
    );
  }

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  static Future<Map<String, dynamic>> login(
      String email,
      String password,
      ) async {
    final response = await http.post(
      Uri.parse(
        "${AppConfig.baseUrl}/api/auth/login",
      ),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await saveToken(data["token"]);

      return data;
    }

    throw Exception(
      data["message"] ?? "Login failed",
    );
  }

  // --------------------------------------------------
  // SIGNUP
  // --------------------------------------------------

  static Future<Map<String, dynamic>> signup(
      String name,
      String email,
      String password,
      ) async {
    final response = await http.post(
      Uri.parse(
        "${AppConfig.baseUrl}/api/auth/signup",
      ),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      await saveToken(data["token"]);

      return data;
    }

    throw Exception(
      data["message"] ?? "Signup failed",
    );
  }

  // --------------------------------------------------
  // CURRENT USER
  // --------------------------------------------------

  static Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await getToken();

    if (token == null) {
      throw Exception("Not logged in");
    }

    final response = await http.get(
      Uri.parse(
        "${AppConfig.baseUrl}/api/auth/me",
      ),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(
      data["message"] ?? "Authentication failed",
    );
  }
}