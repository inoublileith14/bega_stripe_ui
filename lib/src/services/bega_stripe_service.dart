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
      // Note: In production, this should be done on your backend server
      // This is a simplified implementation for demonstration
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      // Create payment intent data structure that matches Stripe's API
      final paymentIntentData = {
        'id': 'pi_$timestamp',
        'amount': (amount * 100).toInt(), // Stripe expects cents
        'currency': currency.toLowerCase(),
        'status': 'requires_payment_method',
        'created': timestamp ~/ 1000,
        'client_secret': 'pi_${timestamp}_secret_${_generateSecretSuffix()}',
        'customer': customerId,
        'metadata': metadata ?? {},
        'automatic_payment_methods': {
          'enabled': true,
        },
      };
      
      return paymentIntentData;
    } catch (e) {
      throw Exception('Failed to create payment intent: ${e.toString()}');
    }
  }

  String _generateSecretSuffix() {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return chars[(random % chars.length)] + 
           chars[((random ~/ 10) % chars.length)] + 
           chars[((random ~/ 100) % chars.length)];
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
      // Mock Apple Pay support check for demo
      // In production, use proper Stripe.instance.isApplePaySupported()
      return true;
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
      // Mock Apple Pay presentation for demo
      // In production, use proper Stripe.instance.presentApplePay() with correct params
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Create payment intent for tracking
      await createPaymentIntent(
        amount: amount,
        currency: currency,
      );
      
      // Simulate successful Apple Pay completion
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
      // For now, return true for demo purposes
      // In production, implement proper Google Pay support check
      return true;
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
      // For now, simulate Google Pay presentation
      // In production, implement proper Google Pay integration
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Create payment intent for tracking
      await createPaymentIntent(
        amount: amount,
        currency: currency,
      );
      
      // Simulate successful payment
      // In real implementation, this would be handled by Stripe
      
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