import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bega_supabase_service.dart';

final supabaseServiceProvider = Provider<BegaSupabaseService>((ref) {
  return BegaSupabaseService();
});

final transactionLoadingProvider = StateProvider<bool>((ref) => false);

final transactionErrorProvider = StateProvider<String?>((ref) => null);