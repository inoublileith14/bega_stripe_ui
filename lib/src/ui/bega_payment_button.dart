import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../services/bega_stripe_service.dart';
import '../state/stripe_providers.dart';

class BegaPaymentButton extends ConsumerStatefulWidget {
  final VoidCallback? onPaymentSuccess;
  final ValueChanged<String>? onPaymentFailure;
  final VoidCallback? onRefund;
  final VoidCallback? onCancel;
  final double? amount;
  final String? currency;
  final String? customerId;
  final bool enablePaymentSheet;
  final bool enableApplePay;
  final bool enableGooglePay;
  final String? buttonText;
  final ButtonStyle? buttonStyle;
  final Widget? child;

  const BegaPaymentButton({
    Key? key,
    this.onPaymentSuccess,
    this.onPaymentFailure,
    this.onRefund,
    this.onCancel,
    this.amount,
    this.currency = 'usd',
    this.customerId,
    this.enablePaymentSheet = true,
    this.enableApplePay = false,
    this.enableGooglePay = false,
    this.buttonText = 'Pay Now',
    this.buttonStyle,
    this.child,
  }) : super(key: key);

  @override
  ConsumerState<BegaPaymentButton> createState() => _BegaPaymentButtonState();
}

class _BegaPaymentButtonState extends ConsumerState<BegaPaymentButton> {
  bool _isApplePaySupported = false;
  bool _isGooglePaySupported = false;

  @override
  void initState() {
    super.initState();
    _checkPaymentSupport();
  }

  Future<void> _checkPaymentSupport() async {
    final stripeService = ref.read(stripeServiceProvider);
    
    try {
      final applePay = await stripeService.isApplePaySupported();
      final googlePay = await stripeService.isGooglePaySupported();
      
      setState(() {
        _isApplePaySupported = applePay;
        _isGooglePaySupported = googlePay;
      });
    } catch (e) {
      // Handle errors silently for payment method support checks
    }
  }

  Future<void> _processPayment() async {
    if (widget.amount == null) {
      widget.onPaymentFailure?.call('Amount is required for payment processing');
      return;
    }

    final stripeService = ref.read(stripeServiceProvider);
    final isLoading = ref.read(paymentLoadingProvider.notifier);
    final errorProvider = ref.read(paymentErrorProvider.notifier);

    try {
      isLoading.state = true;
      errorProvider.state = null;

      final paymentIntent = await stripeService.createPaymentIntent(
        amount: widget.amount!,
        currency: widget.currency!,
        customerId: widget.customerId,
      );

      await stripeService.presentPaymentSheet(
        clientSecret: paymentIntent.clientSecret ?? '',
        customerId: widget.customerId,
      );

      widget.onPaymentSuccess?.call();
    } on StripeException catch (e) {
      final errorMessage = e.error.localizedMessage ?? 'Payment failed';
      errorProvider.state = errorMessage;
      widget.onPaymentFailure?.call(errorMessage);
    } catch (e) {
      final errorMessage = 'Unexpected error: ${e.toString()}';
      errorProvider.state = errorMessage;
      widget.onPaymentFailure?.call(errorMessage);
    } finally {
      isLoading.state = false;
    }
  }

  Future<void> _processApplePay() async {
    if (widget.amount == null) {
      widget.onPaymentFailure?.call('Amount is required for Apple Pay');
      return;
    }

    final stripeService = ref.read(stripeServiceProvider);
    final isLoading = ref.read(paymentLoadingProvider.notifier);
    final errorProvider = ref.read(paymentErrorProvider.notifier);

    try {
      isLoading.state = true;
      errorProvider.state = null;

      await stripeService.presentApplePay(
        amount: widget.amount!,
        currency: widget.currency!,
        countryCode: 'US',
      );

      widget.onPaymentSuccess?.call();
    } on StripeException catch (e) {
      if (e.error.code != FailureCode.Canceled) {
        final errorMessage = e.error.localizedMessage ?? 'Apple Pay failed';
        errorProvider.state = errorMessage;
        widget.onPaymentFailure?.call(errorMessage);
      }
    } catch (e) {
      final errorMessage = 'Apple Pay error: ${e.toString()}';
      errorProvider.state = errorMessage;
      widget.onPaymentFailure?.call(errorMessage);
    } finally {
      isLoading.state = false;
    }
  }

  Future<void> _processGooglePay() async {
    if (widget.amount == null) {
      widget.onPaymentFailure?.call('Amount is required for Google Pay');
      return;
    }

    final stripeService = ref.read(stripeServiceProvider);
    final isLoading = ref.read(paymentLoadingProvider.notifier);
    final errorProvider = ref.read(paymentErrorProvider.notifier);

    try {
      isLoading.state = true;
      errorProvider.state = null;

      await stripeService.presentGooglePay(
        amount: widget.amount!,
        currency: widget.currency!,
        countryCode: 'US',
      );

      widget.onPaymentSuccess?.call();
    } on StripeException catch (e) {
      if (e.error.code != FailureCode.Canceled) {
        final errorMessage = e.error.localizedMessage ?? 'Google Pay failed';
        errorProvider.state = errorMessage;
        widget.onPaymentFailure?.call(errorMessage);
      }
    } catch (e) {
      final errorMessage = 'Google Pay error: ${e.toString()}';
      errorProvider.state = errorMessage;
      widget.onPaymentFailure?.call(errorMessage);
    } finally {
      isLoading.state = false;
    }
  }

  Widget _buildPaymentSheetButton() {
    return ElevatedButton(
      onPressed: _processPayment,
      style: widget.buttonStyle,
      child: widget.child ??
          Text(widget.buttonText ?? 'Pay Now'),
    );
  }

  Widget _buildApplePayButton() {
    return Container(
      height: 50.0,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: InkWell(
        onTap: _processApplePay,
        borderRadius: BorderRadius.circular(8.0),
        child: const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.apple,
                color: Colors.white,
                size: 20.0,
              ),
              SizedBox(width: 8.0),
              Text(
                'Pay with Apple Pay',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGooglePayButton() {
    return Container(
      height: 50.0,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: InkWell(
        onTap: _processGooglePay,
        borderRadius: BorderRadius.circular(8.0),
        child: const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.payment,
                color: Colors.white,
                size: 20.0,
              ),
              SizedBox(width: 8.0),
              Text(
                'Pay with Google Pay',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(paymentLoadingProvider);

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        if (widget.enableApplePay && _isApplePaySupported) ...[
          _buildApplePayButton(),
          const SizedBox(height: 12.0),
        ],
        if (widget.enableGooglePay && _isGooglePaySupported) ...[
          _buildGooglePayButton(),
          const SizedBox(height: 12.0),
        ],
        if (widget.enablePaymentSheet)
          _buildPaymentSheetButton(),
      ],
    );
  }
}