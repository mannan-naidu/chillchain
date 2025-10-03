import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  // Backend URL for local development
  static const String baseUrl = 'http://localhost:5000/api/v1';
  // For Android emulator: 'http://10.0.2.2:5000/api/v1'
  // For real device: 'http://YOUR_IP:5000/api/v1'
  // For production: 'https://api.chillchain.com/v1'

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Auth APIs
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: await getHeaders(),
        body: jsonEncode({'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> register(
      Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: await getHeaders(),
        body: jsonEncode(userData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ======== NEW METHOD ADDED HERE ========
  // This method validates the stored token and fetches the user profile
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await http.get(
        // NOTE: This endpoint might be different in your backend (e.g., /auth/me, /users/profile)
        Uri.parse('$baseUrl/auth/profile'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ... (rest of ApiService remains the same)

  // Product APIs
  static Future<Map<String, dynamic>> getProducts({
    int page = 1,
    String? category,
    String? search,
    String? zone,
  }) async {
    try {
      String queryString = '?page=$page';
      if (category != null) queryString += '&category=$category';
      if (search != null) queryString += '&search=$search';
      if (zone != null) queryString += '&zone=$zone';

      final response = await http.get(
        Uri.parse('$baseUrl/products$queryString'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  static Future<Map<String, dynamic>> createProduct(
      Map<String, dynamic> productData,
      {XFile? imageFile}) async {
    try {
      final uri = Uri.parse('$baseUrl/products');
      print('Creating product at: $uri');

      final request = http.MultipartRequest('POST', uri);

      // Add headers
      final token = await getToken();
      print('Token: ${token != null ? 'Present' : 'Missing'}');
      request.headers['Authorization'] = 'Bearer $token';

      // Add text fields from the product data
      productData.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });
      print('Request fields: ${request.fields}');

      // Add the image file if it exists
      if (imageFile != null) {
        print('Adding image file: ${imageFile.path}');
        if (kIsWeb) {
          final bytes = await imageFile.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: imageFile.name,
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          ));
        }
      } else {
        print('No image file provided');
      }

      print('Sending multipart request...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('Exception in createProduct: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> updateProduct(
      String productId, Map<String, dynamic> productData) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/products/$productId'),
        headers: await getHeaders(),
        body: jsonEncode(productData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduct(String productId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$productId'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getVendorProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/vendor/my-products'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  // Order APIs
  static Future<Map<String, dynamic>> createOrder(
      Map<String, dynamic> orderData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: await getHeaders(),
        body: jsonEncode(orderData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  static Future<Map<String, dynamic>> updateOrderStatus(
      String orderId, String status) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/orders/$orderId/status'),
        headers: await getHeaders(),
        body: jsonEncode({'status': status}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Facility APIs
  static Future<Map<String, dynamic>> getFacilities({
    double? latitude,
    double? longitude,
    String? search,
    String? zone,
  }) async {
    try {
      String queryString = '';
      List<String> params = [];

      if (latitude != null && longitude != null) {
        params.add('latitude=$latitude&longitude=$longitude');
      }
      if (search != null) params.add('search=$search');
      if (zone != null) params.add('zone=$zone');

      if (params.isNotEmpty) {
        queryString = '?${params.join('&')}';
      }

      final response = await http.get(
        Uri.parse('$baseUrl/facilities$queryString'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  static Future<Map<String, dynamic>> getFacility(String facilityId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/facilities/$facilityId'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getVendorFacilities() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/facilities/vendor/my-facilities'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  static Future<Map<String, dynamic>> createFacility(
      Map<String, dynamic> facilityData,
      {XFile? imageFile}) async {
    try {
      if (imageFile != null) {
        // Create multipart request for facility with image
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('$baseUrl/facilities'),
        );

        // Add headers
        final headers = await getHeaders();
        request.headers.addAll(headers);

        // Add facility data as JSON
        request.fields['data'] = jsonEncode(facilityData);

        // Add image file
        if (kIsWeb) {
          final bytes = await imageFile.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: imageFile.name,
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          ));
        }

        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        return jsonDecode(response.body);
      } else {
        // Create facility without image
        final response = await http.post(
          Uri.parse('$baseUrl/facilities'),
          headers: await getHeaders(),
          body: jsonEncode(facilityData),
        );
        return jsonDecode(response.body);
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> updateFacility(
      String facilityId, Map<String, dynamic> facilityData) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/facilities/$facilityId'),
        headers: await getHeaders(),
        body: jsonEncode(facilityData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Compartment APIs
  static Future<Map<String, dynamic>> getFacilityCompartments(
      String facilityId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/compartments/facility/$facilityId'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  static Future<Map<String, dynamic>> createCompartment(
      Map<String, dynamic> compartmentData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/compartments'),
        headers: await getHeaders(),
        body: jsonEncode(compartmentData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> updateCompartment(
      String compartmentId, Map<String, dynamic> compartmentData) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/compartments/$compartmentId'),
        headers: await getHeaders(),
        body: jsonEncode(compartmentData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Temperature APIs
  static Future<Map<String, dynamic>> getTemperatureLogs(String facilityId,
      {int hours = 24}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/temperature/logs/$facilityId?hours=$hours'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }

  static Future<Map<String, dynamic>> addTemperatureLog(
      Map<String, dynamic> logData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/temperature/logs'),
        headers: await getHeaders(),
        body: jsonEncode(logData),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getActiveAlerts(String facilityId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/temperature/alerts/$facilityId'),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'data': []
      };
    }
  }
}
