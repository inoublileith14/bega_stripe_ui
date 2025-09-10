import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bega_stripe_service.dart';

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
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    if (widget.amount == null) {
      widget.onPaymentFailure?.call('Amount is required for payment processing');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));
      
      // For demo purposes, randomly succeed or fail
      if (DateTime.now().millisecond % 2 == 0) {
        widget.onPaymentSuccess?.call();
      } else {
        throw Exception('Payment failed');
      }
    } catch (e) {
      widget.onPaymentFailure?.call(e.toString());
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _processApplePay() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 1));
      widget.onPaymentSuccess?.call();
    } catch (e) {
      widget.onPaymentFailure?.call('Apple Pay error: ${e.toString()}');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _processGooglePay() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 1));
      widget.onPaymentSuccess?.call();
    } catch (e) {
      widget.onPaymentFailure?.call('Google Pay error: ${e.toString()}');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Widget _buildPaymentSheetButton() {
    return ElevatedButton(
      onPressed: _isProcessing ? null : _processPayment,
      style: widget.buttonStyle,
      child: _isProcessing
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : (widget.child ?? Text(widget.buttonText ?? 'Pay Now')),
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
        onTap: _isProcessing ? null : _processApplePay,
        borderRadius: BorderRadius.circular(8.0),
        child: Center(
          child: _isProcessing
              ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                )
              : const Row(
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
        onTap: _isProcessing ? null : _processGooglePay,
        borderRadius: BorderRadius.circular(8.0),
        child: Center(
          child: _isProcessing
              ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                )
              : const Row(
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
    return Column(
      children: [
        if (widget.enableApplePay) ...[
          _buildApplePayButton(),
          const SizedBox(height: 12.0),
        ],
        if (widget.enableGooglePay) ...[
          _buildGooglePayButton(),
          const SizedBox(height: 12.0),
        ],
        if (widget.enablePaymentSheet)
          _buildPaymentSheetButton(),
      ],
    );
  }
}