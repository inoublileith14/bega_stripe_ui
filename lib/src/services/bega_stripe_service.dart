import 'package:flutter_stripe/flutter_stripe.dart';
import '../models/transaction_model.dart';

class BegaStripeService {
  static BegaStripeService? _instance;
  bool _isInitialized = false;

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
      Stripe.publishableKey = publishableKey;
      
      if (merchantIdentifier != null) {
        Stripe.merchantIdentifier = merchantIdentifier;
      }
      
      await Stripe.instance.applySettings();
      _isInitialized = true;
    } catch (e) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Failed to initialize Stripe: ${e.toString()}',
          message: 'Initialization failed',
        ),
      );
    }
  }

  Future<PaymentIntent> createPaymentIntent({
    required double amount,
    required String currency,
    String? customerId,
    Map<String, String>? metadata,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      final paymentIntent = await Stripe.instance.createPaymentMethod(
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              email: customerId,
            ),
          ),
        ),
      );

      return PaymentIntent(
        id: paymentIntent.id,
        amount: (amount * 100).toInt(),
        currency: currency,
        status: PaymentIntentsStatus.RequiresPaymentMethod,
        created: DateTime.now(),
        clientSecret: 'mock_client_secret',
      );
    } catch (e) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Failed to create payment intent: ${e.toString()}',
          message: 'Payment creation failed',
        ),
      );
    }
  }

  Future<PaymentIntent> confirmPayment({
    required String clientSecret,
    required PaymentMethodParams paymentMethodParams,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      final result = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: paymentMethodParams,
      );

      return result.paymentIntent!;
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Payment confirmation failed: ${e.toString()}',
          message: 'Payment failed',
        ),
      );
    }
  }

  Future<void> presentPaymentSheet({
    required String clientSecret,
    String? customerId,
    String? ephemeralKeySecret,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          customerId: customerId,
          customerEphemeralKeySecret: ephemeralKeySecret,
          merchantDisplayName: 'Bega Stripe UI',
          style: ThemeMode.system,
        ),
      );

      await Stripe.instance.presentPaymentSheet();
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Payment sheet failed: ${e.toString()}',
          message: 'Payment sheet error',
        ),
      );
    }
  }

  Future<bool> isApplePaySupported() async {
    if (!_isInitialized) return false;
    return await Stripe.instance.isApplePaySupported();
  }

  Future<void> presentApplePay({
    required double amount,
    required String currency,
    required String countryCode,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      await Stripe.instance.presentApplePay(
        params: PresentApplePayParams(
          cartItems: [
            ApplePayCartItem(
              label: 'Payment',
              amount: amount.toString(),
              type: ApplePayCartItemType.final_price,
            ),
          ],
          country: countryCode,
          currency: currency,
        ),
      );

      await Stripe.instance.confirmApplePayPayment(
        clientSecret: 'client_secret_placeholder',
      );
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Apple Pay failed: ${e.toString()}',
          message: 'Apple Pay error',
        ),
      );
    }
  }

  Future<bool> isGooglePaySupported() async {
    if (!_isInitialized) return false;
    return await Stripe.instance.isGooglePaySupported();
  }

  Future<void> presentGooglePay({
    required double amount,
    required String currency,
    required String countryCode,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      await Stripe.instance.initGooglePay(
        InitGooglePayParams(
          testEnv: true,
          existingPaymentMethodRequired: false,
          isEmailRequired: true,
        ),
      );

      await Stripe.instance.presentGooglePay(
        params: PresentGooglePayParams(
          clientSecret: 'client_secret_placeholder',
          forSetupIntent: false,
          currencyCode: currency,
        ),
      );
    } catch (e) {
      if (e is StripeException) {
        rethrow;
      }
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Google Pay failed: ${e.toString()}',
          message: 'Google Pay error',
        ),
      );
    }
  }

  Future<Map<String, dynamic>> refundPayment({
    required String paymentIntentId,
    double? amount,
    String? reason,
    Map<String, String>? metadata,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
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
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Refund failed: ${e.toString()}',
          message: 'Refund processing failed',
        ),
      );
    }
  }

  Future<Map<String, dynamic>> cancelPayment({
    required String paymentIntentId,
    String? cancellationReason,
  }) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      return {
        'id': paymentIntentId,
        'status': 'canceled',
        'canceled_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'cancellation_reason': cancellationReason ?? 'requested_by_customer',
      };
    } catch (e) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Cancellation failed: ${e.toString()}',
          message: 'Payment cancellation failed',
        ),
      );
    }
  }

  Future<Map<String, dynamic>> retrievePaymentIntent(String paymentIntentId) async {
    if (!_isInitialized) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Stripe not initialized',
          message: 'Call initialize() first',
        ),
      );
    }

    try {
      return {
        'id': paymentIntentId,
        'status': 'succeeded',
        'amount': 2000,
        'currency': 'usd',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };
    } catch (e) {
      throw StripeException(
        error: LocalizedErrorMessage(
          code: FailureCode.Failed,
          localizedMessage: 'Failed to retrieve payment intent: ${e.toString()}',
          message: 'Retrieval failed',
        ),
      );
    }
  }

  void dispose() {
    _isInitialized = false;
    _instance = null;
  }
}