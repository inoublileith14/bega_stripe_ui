import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bega_stripe_ui/bega_stripe_ui.dart';

void main() {
  group('BegaStripeService Tests', () {
    late BegaStripeService stripeService;

    setUp(() {
      stripeService = BegaStripeService();
    });

    test('should not be initialized initially', () {
      expect(stripeService.isInitialized, false);
    });

    test('should handle initialization with publishable key', () async {
      // This test is limited since we can't actually initialize Stripe in tests
      // without proper keys and environment
      expect(stripeService.isInitialized, false);
    });

    test('should throw error when not initialized', () async {
      expect(
        () => stripeService.createPaymentIntent(
          amount: 20.0,
          currency: 'usd',
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('Currency Helper Tests', () {
    test('should find supported currencies by code', () {
      final usd = CurrencyHelper.findByCode('USD');
      expect(usd, isNotNull);
      expect(usd!.code, 'USD');
      expect(usd.name, 'US Dollar');
      expect(usd.symbol, '\$');
    });

    test('should return null for unsupported currency', () {
      final currency = CurrencyHelper.findByCode('INVALID');
      expect(currency, isNull);
    });

    test('should format amount correctly', () {
      final usd = CurrencyHelper.findByCode('USD')!;
      final formatted = CurrencyHelper.formatAmount(25.99, usd);
      expect(formatted, '\$25.99');
    });

    test('should handle zero decimal currencies', () {
      final jpy = CurrencyHelper.findByCode('JPY')!;
      expect(jpy.decimalPlaces, 0);
      final formatted = CurrencyHelper.formatAmount(1000, jpy);
      expect(formatted, '¥1000');
    });

    test('should validate currency codes', () {
      expect(CurrencyHelper.isValidCurrencyCode('USD'), true);
      expect(CurrencyHelper.isValidCurrencyCode('EUR'), true);
      expect(CurrencyHelper.isValidCurrencyCode('INVALID'), false);
    });
  });

  group('Transaction Model Tests', () {
    test('should create transaction with required fields', () {
      final transaction = Transaction(
        id: 'tx_123',
        amount: 29.99,
        currency: 'usd',
        status: TransactionStatus.pending,
        createdAt: DateTime.now(),
      );

      expect(transaction.id, 'tx_123');
      expect(transaction.amount, 29.99);
      expect(transaction.currency, 'usd');
      expect(transaction.status, TransactionStatus.pending);
    });

    test('should provide status checks', () {
      final transaction = Transaction(
        id: 'tx_123',
        amount: 29.99,
        currency: 'usd',
        status: TransactionStatus.succeeded,
        createdAt: DateTime.now(),
      );

      expect(transaction.isSuccessful, true);
      expect(transaction.isFailed, false);
      expect(transaction.isPending, false);
      expect(transaction.displayStatus, 'Completed');
    });

    test('should mark transaction as refunded', () {
      final transaction = Transaction(
        id: 'tx_123',
        amount: 29.99,
        currency: 'usd',
        status: TransactionStatus.succeeded,
        createdAt: DateTime.now(),
      );

      final refundedTransaction = transaction.markAsRefunded(
        refundId: 'refund_123',
      );

      expect(refundedTransaction.status, TransactionStatus.refunded);
      expect(refundedTransaction.refundId, 'refund_123');
      expect(refundedTransaction.isRefunded, true);
    });

    test('should mark transaction as canceled', () {
      final transaction = Transaction(
        id: 'tx_123',
        amount: 29.99,
        currency: 'usd',
        status: TransactionStatus.pending,
        createdAt: DateTime.now(),
      );

      final canceledTransaction = transaction.markAsCanceled(
        cancellationReason: 'User canceled',
      );

      expect(canceledTransaction.status, TransactionStatus.canceled);
      expect(canceledTransaction.cancellationReason, 'User canceled');
      expect(canceledTransaction.isCanceled, true);
    });
  });

  group('Error Handler Tests', () {
    test('should handle validation errors', () {
      final error = BegaErrorHandler.handleValidationError('Invalid input');
      expect(error.type, BegaErrorType.validation);
      expect(error.message, 'Invalid input');
    });

    test('should provide user-friendly messages for validation errors', () {
      final error = BegaErrorHandler.handleValidationError('Invalid card number');
      final message = BegaErrorHandler.getUserFriendlyMessage(error);
      expect(message, 'Invalid card number');
    });

    test('should handle generic errors', () {
      final error = BegaErrorHandler.handleGenericError('Something went wrong');
      expect(error.type, BegaErrorType.unknown);
      expect(error.message, 'Something went wrong');
    });
  });

  group('Widget Tests', () {
    testWidgets('BegaCardInput should render', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: BegaCardInput(),
            ),
          ),
        ),
      );

      // Verify the widget renders without throwing
      expect(find.byType(BegaCardInput), findsOneWidget);
    });

    testWidgets('BegaPaymentButton should render', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: BegaPaymentButton(
                amount: 25.0,
                currency: 'usd',
              ),
            ),
          ),
        ),
      );

      // Verify the widget renders without throwing
      expect(find.byType(BegaPaymentButton), findsOneWidget);
      expect(find.text('Pay Now'), findsOneWidget);
    });
  });
}
