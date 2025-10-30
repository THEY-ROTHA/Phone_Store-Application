// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../utils/constants.dart';

class ApiService {
  // Make sure kApiHost is like: 'http://10.0.2.2:85/iphone_api_store/api'
  static const String baseUrl = kApiHost;

  Future<List<Product>> getProducts() async {
    final uri = Uri.parse('$baseUrl/get_products.php');
    final resp = await http.get(uri).timeout(const Duration(seconds: 10));
    if (resp.statusCode == 200) {
      final List data = json.decode(resp.body);
      return data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load products (status ${resp.statusCode})');
    }
  }

  /// Register user. Expects backend register_user.php to accept JSON and return {"status":"success","user":{...}}
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/register_user.php');
    final body = jsonEncode({'name': name, 'email': email, 'password': password});
    try {
      final resp = await http.post(uri, headers: {'Content-Type': 'application/json'}, body: body).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      return {'status': 'error', 'message': 'Server error ${resp.statusCode}'};
    } catch (e) {
      return {'status': 'error', 'message': 'Network error'};
    }
  }

  /// Login user. Expects backend login_user.php to accept JSON and return {"status":"success","user":{...}}
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/login_user.php');
    final body = jsonEncode({'email': email, 'password': password});
    try {
      final resp = await http.post(uri, headers: {'Content-Type': 'application/json'}, body: body).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      return {'status': 'error', 'message': 'Server error ${resp.statusCode}'};
    } catch (e) {
      return {'status': 'error', 'message': 'Network error'};
    }
  }

  /// Checkout: send order to send_telegram.php. Returns true on success.
  Future<bool> checkout({
    required Map<String, dynamic> customer,
    required List<Map<String, dynamic>> items,
    required double total,
  }) async {
    final uri = Uri.parse('$baseUrl/send_telegram.php');
    final body = jsonEncode({'customer': customer, 'items': items, 'total': total});
    try {
      final resp = await http.post(uri,
        headers: {
          'Content-Type': 'application/json',
          'X-API-KEY': 'dev_secret_123', // must match your PHP REQUIRED_API_KEY
        },
        body: body,
      ).timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        return decoded['status'] == 'success';
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Update user profile on server (optional). Backend: update_user.php
  Future<Map<String, dynamic>> updateUser({
    required String id,
    required String name,
    required String email,
    String? password,
  }) async {
    final uri = Uri.parse('$baseUrl/update_user.php');
    final body = jsonEncode({'id': id, 'name': name, 'email': email, 'password': password});
    try {
      final resp = await http.post(uri, headers: {'Content-Type': 'application/json'}, body: body).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      return {'status': 'error', 'message': 'Server error ${resp.statusCode}'};
    } catch (e) {
      return {'status': 'error', 'message': 'Network error'};
    }
  }
}
