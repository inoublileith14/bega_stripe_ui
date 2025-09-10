import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bega_stripe_service.dart';

final stripeServiceProvider = Provider<BegaStripeService>((ref) {
  return BegaStripeService();
});

final paymentLoadingProvider = StateProvider<bool>((ref) => false);

final paymentErrorProvider = StateProvider<String?>((ref) => null);