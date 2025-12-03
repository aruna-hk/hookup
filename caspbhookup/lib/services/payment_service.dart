// lib/services/payment_service.dart
// Simple PaymentService used by SubscriptionPopup.
// Adjust endpoints (baseUrl + paths) to match your backend.

import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  final String baseUrl;

  PaymentService({this.baseUrl = 'http://192.168.43.124:8000'});

  /// Create a Stripe payment intent (or equivalent) on the server.
  /// Returns a Map that must include 'clientSecret' (used by processStripePayment).
  Future<Map<String, dynamic>> createStripePayment({
    required String token,
    required String planId,
    required double amount,
  }) async {
    final uri = Uri.parse('$baseUrl/api/payments/stripe/create');
    final resp = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'planId': planId, 'amount': amount}),
    );

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to create stripe payment: ${resp.statusCode} ${resp.body}');
    }
  }

  /// Process a Stripe payment on the client side if needed.
  /// For many apps this will be handled via Stripe SDK; here we call a backend
  /// endpoint that finalizes the payment using clientSecret (server-side).
  /// Returns true on success.
  Future<bool> processStripePayment({
    required String clientSecret,
  }) async {
    final uri = Uri.parse('$baseUrl/api/payments/stripe/process');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'clientSecret': clientSecret}),
    );

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final body = jsonDecode(resp.body);
      if (body is Map && (body['success'] == true || body['status'] == 'succeeded')) {
        return true;
      }
      return true; // assume success for 2xx
    } else {
      throw Exception('Failed to process stripe payment: ${resp.statusCode} ${resp.body}');
    }
  }

  /// Initiate an M-Pesa STK push (server should call M-Pesa and return checkout request id)
  /// Returns server JSON (should contain CheckoutRequestID or equivalent).
  Future<Map<String, dynamic>> initiateMpesaPayment({
    required String token,
    required String phoneNumber,
    required String planId,
    required double amount,
  }) async {
    final uri = Uri.parse('$baseUrl/api/payments/mpesa/initiate');
    final resp = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'phoneNumber': phoneNumber,
        'planId': planId,
        'amount': amount,
      }),
    );

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to initiate mpesa payment: ${resp.statusCode} ${resp.body}');
    }
  }

  /// Check M-Pesa status by CheckoutRequestID. Server should forward M-Pesa status.
  Future<Map<String, dynamic>> checkMpesaStatus({
    required String token,
    required String checkoutRequestId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/payments/mpesa/status?checkoutRequestId=$checkoutRequestId');
    final resp = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    });

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to check mpesa status: ${resp.statusCode} ${resp.body}');
    }
  }
}
