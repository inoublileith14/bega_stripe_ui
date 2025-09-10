import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter/material.dart';

class BegaStripeService {
  static BegaStripeService? _instance;
  bool _isInitialized = false;
  String? _publishableKey;

  BegaStripeService._internal();

  factory BegaStripeService() {
    _instance ??= BegaStripeService._internal();
    return _instance!;
  }

  bool get isInitialized => _isInitialized;

  Future<void> initialize({
    required String publishableKey,
    String? merchantIdentifier,
  }) async {
    try {
      _publishableKey = publishableKey;
      Stripe.publishableKey = publishableKey;
      if (merchantIdentifier != null) {
        Stripe.merchantIdentifier = merchantIdentifier;
      }
      await Stripe.instance.applySettings();
      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize Stripe: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> createPaymentIntent({
    required double amount,
    required String currency,
    String? customerId,
    Map<String, String>? metadata,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      // This would typically be done on your backend
      // For demo purposes, returning mock data that matches Stripe's structure
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      return {
        'id': 'pi_$timestamp',
        'amount': (amount * 100).toInt(),
        'currency': currency,
        'status': 'requires_payment_method',
        'created': timestamp ~/ 1000,
        'client_secret': 'pi_${timestamp}_secret_demo',
        'customer': customerId,
        'metadata': metadata ?? {},
      };
    } catch (e) {
      throw Exception('Failed to create payment intent: ${e.toString()}');
    }
  }

  Future<void> presentPaymentSheet({
    required String clientSecret,
    String? customerId,
    String? ephemeralKeySecret,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          customerId: customerId,
          customerEphemeralKeySecret: ephemeralKeySecret,
          merchantDisplayName: 'Bega Stripe UI Demo',
          style: ThemeMode.system,
        ),
      );

      await Stripe.instance.presentPaymentSheet();
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw Exception('Payment sheet presentation failed: ${e.toString()}');
    }
  }

  Future<bool> isApplePaySupported() async {
    if (!_isInitialized) return false;
    
    try {
      // Simplified check - in real implementation would use proper Stripe method
      return true; // Mock support for demo
    } catch (e) {
      return false;
    }
  }

  Future<void> presentApplePay({
    required double amount,
    required String currency,
    required String countryCode,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      // Mock Apple Pay - in real implementation would use Stripe's Apple Pay
      await Future.delayed(const Duration(seconds: 1));
      // Throw an error occasionally to simulate real behavior
      if (DateTime.now().millisecond % 4 == 0) {
        throw Exception('Apple Pay was cancelled');
      }
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw Exception('Apple Pay presentation failed: ${e.toString()}');
    }
  }

  Future<bool> isGooglePaySupported() async {
    if (!_isInitialized) return false;
    
    try {
      // Simplified check - in real implementation would use proper Stripe method
      return true; // Mock support for demo
    } catch (e) {
      return false;
    }
  }

  Future<void> presentGooglePay({
    required double amount,
    required String currency,
    required String countryCode,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      // Mock Google Pay - in real implementation would use Stripe's Google Pay
      await Future.delayed(const Duration(seconds: 1));
      // Throw an error occasionally to simulate real behavior  
      if (DateTime.now().millisecond % 4 == 0) {
        throw Exception('Google Pay was cancelled');
      }
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw Exception('Google Pay presentation failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> refundPayment({
    required String paymentIntentId,
    double? amount,
    String? reason,
    Map<String, String>? metadata,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      // In a real implementation, this would call your backend to process the refund
      return {
        'id': 'refund_${DateTime.now().millisecondsSinceEpoch}',
        'payment_intent': paymentIntentId,
        'amount': amount != null ? (amount * 100).toInt() : null,
        'reason': reason ?? 'requested_by_customer',
        'status': 'succeeded',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'metadata': metadata ?? {},
      };
    } catch (e) {
      throw Exception('Refund failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> cancelPayment({
    required String paymentIntentId,
    String? cancellationReason,
  }) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      // In a real implementation, this would call your backend to cancel the payment
      return {
        'id': paymentIntentId,
        'status': 'canceled',
        'canceled_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'cancellation_reason': cancellationReason ?? 'requested_by_customer',
      };
    } catch (e) {
      throw Exception('Payment cancellation failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> retrievePaymentIntent(String paymentIntentId) async {
    if (!_isInitialized) {
      throw Exception('Stripe not initialized. Call initialize() first.');
    }

    try {
      // In a real implementation, this would retrieve from Stripe API
      return {
        'id': paymentIntentId,
        'status': 'succeeded',
        'amount': 2000,
        'currency': 'usd',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };
    } catch (e) {
      throw Exception('Failed to retrieve payment intent: ${e.toString()}');
    }
  }

  void dispose() {
    _isInitialized = false;
    _instance = null;
  }
}
}