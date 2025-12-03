import 'dart:convert';
import 'package:http/http.dart' as http;

class SuitsService {
  static const String baseUrl = 'http://localhost:8000/api';
  
  Future<Map<String, dynamic>> fetchSuits({
    required String token,
    String? lastId,
    int limit = 8,
  }) async {
    try {
      final queryParams = {
        'limit': limit.toString(),
        if (lastId != null && lastId != '0') 'lastId': lastId,
      };
      
      final uri = Uri.parse('$baseUrl/suits').replace(queryParameters: queryParams);
      
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load suits: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> likeUser({
    required String token,
    required String targetUserId,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/suits/like');
      
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'targetUserId': targetUserId}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to like user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> passUser({
    required String token,
    required String targetUserId,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/suits/pass');
      
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'targetUserId': targetUserId}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to pass user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
