import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bega_stripe_ui/bega_stripe_ui.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bega Stripe UI Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PaymentDemoPage(),
    );
  }
}

class PaymentDemoPage extends ConsumerStatefulWidget {
  const PaymentDemoPage({super.key});

  @override
  ConsumerState<PaymentDemoPage> createState() => _PaymentDemoPageState();
}

class _PaymentDemoPageState extends ConsumerState<PaymentDemoPage> {
  final _amountController = TextEditingController(text: '20.00');
  final _currencyController = TextEditingController(text: 'usd');
  CardDetails? _cardDetails;
  String? _validationError;
  String _paymentStatus = 'Ready to pay';
  Color _statusColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      final stripeService = ref.read(stripeServiceProvider);
      await stripeService.initialize(
        publishableKey: 'pk_test_51234567890abcdef', // Replace with your publishable key
        merchantIdentifier: 'merchant.bega.stripe.ui',
      );
      
      final supabaseService = ref.read(supabaseServiceProvider);
      await supabaseService.initialize(
        url: 'https://your-project.supabase.co', // Replace with your Supabase URL
        anonKey: 'your-anon-key', // Replace with your anon key
      );
      
      setState(() {
        _paymentStatus = 'Services initialized';
        _statusColor = Colors.green;
      });
    } catch (e) {
      setState(() {
        _paymentStatus = 'Initialization failed: ${e.toString()}';
        _statusColor = Colors.red;
      });
    }
  }

  void _onPaymentSuccess() {
    setState(() {
      _paymentStatus = 'Payment succeeded!';
      _statusColor = Colors.green;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment completed successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _onPaymentFailure(String error) {
    setState(() {
      _paymentStatus = 'Payment failed: $error';
      _statusColor = Colors.red;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment failed: $error'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _onRefund() {
    setState(() {
      _paymentStatus = 'Refund processed';
      _statusColor = Colors.orange;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Refund processed successfully!'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _onCancel() {
    setState(() {
      _paymentStatus = 'Payment canceled';
      _statusColor = Colors.orange;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment was canceled'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  double? get _amount {
    try {
      return double.parse(_amountController.text);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(paymentLoadingProvider);
    final paymentError = ref.watch(paymentErrorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bega Stripe UI Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8.0),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            _paymentStatus,
                            style: TextStyle(color: _statusColor),
                          ),
                        ),
                      ],
                    ),
                    if (paymentError != null) ...[
                      const SizedBox(height: 8.0),
                      Text(
                        'Error: $paymentError',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            // Payment Amount Input
            Text(
              'Payment Details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16.0),
            
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      border: OutlineInputBorder(),
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    controller: _currencyController,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24.0),
            
            // Card Input
            Text(
              'Card Details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16.0),
            
            BegaCardInput(
              onCardChanged: (card) {
                setState(() {
                  _cardDetails = card;
                });
              },
              onValidationChanged: (error) {
                setState(() {
                  _validationError = error;
                });
              },
            ),
            
            const SizedBox(height: 24.0),
            
            // Payment Buttons
            Text(
              'Payment Options',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16.0),
            
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else
              BegaPaymentButton(
                amount: _amount,
                currency: _currencyController.text.toLowerCase(),
                enableApplePay: true,
                enableGooglePay: true,
                onPaymentSuccess: _onPaymentSuccess,
                onPaymentFailure: _onPaymentFailure,
                onRefund: _onRefund,
                onCancel: _onCancel,
                buttonText: 'Pay \$${_amountController.text}',
              ),
            
            const SizedBox(height: 24.0),
            
            // Additional Actions
            Text(
              'Additional Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16.0),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _onRefund,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Simulate Refund'),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _onCancel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Simulate Cancel'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24.0),
            
            // Card Validation Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Card Validation',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8.0),
                    Text('Complete: ${_cardDetails?.complete ?? false}'),
                    Text('Valid Number: ${_cardDetails?.validNumber ?? false}'),
                    Text('Valid Expiry: ${_cardDetails?.validExpiryDate ?? false}'),
                    Text('Valid CVC: ${_cardDetails?.validCVC ?? false}'),
                    if (_validationError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'Error: $_validationError',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _currencyController.dispose();
    super.dispose();
  }
}
