import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';
import '../models/currency_model.dart';
import '../utils/error_handler.dart';

class BegaSupabaseService {
  static BegaSupabaseService? _instance;
  SupabaseClient? _client;
  bool _isInitialized = false;

  BegaSupabaseService._internal();

  factory BegaSupabaseService() {
    _instance ??= BegaSupabaseService._internal();
    return _instance!;
  }

  bool get isInitialized => _isInitialized;

  Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      
      _client = Supabase.instance.client;
      _isInitialized = true;
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'initialize',
        'url': url,
      });
      throw Exception('Failed to initialize Supabase: ${error.message}');
    }
  }

  Future<void> saveTransaction(Transaction transaction) async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    try {
      await _client!.from('transactions').insert(transaction.toJson());
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'saveTransaction',
        'transactionId': transaction.id,
      });
      throw Exception('Failed to save transaction: ${error.message}');
    }
  }

  Future<void> updateTransactionStatus({
    required String transactionId,
    required TransactionStatus status,
    String? failureReason,
    String? cancellationReason,
    String? refundId,
  }) async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    try {
      final updateData = <String, dynamic>{
        'status': status.name,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (failureReason != null) {
        updateData['failure_reason'] = failureReason;
      }

      if (cancellationReason != null) {
        updateData['cancellation_reason'] = cancellationReason;
        updateData['canceled_at'] = DateTime.now().toIso8601String();
      }

      if (refundId != null) {
        updateData['refund_id'] = refundId;
        updateData['refunded_at'] = DateTime.now().toIso8601String();
      }

      await _client!
          .from('transactions')
          .update(updateData)
          .eq('id', transactionId);
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'updateTransactionStatus',
        'transactionId': transactionId,
        'status': status.name,
      });
      throw Exception('Failed to update transaction status: ${error.message}');
    }
  }

  Future<void> saveRefund({
    required String transactionId,
    required String refundId,
    required double amount,
    required String currency,
    String? reason,
  }) async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    try {
      await _client!.from('refunds').insert({
        'id': refundId,
        'transaction_id': transactionId,
        'amount': amount,
        'currency': currency,
        'reason': reason ?? 'requested_by_customer',
        'created_at': DateTime.now().toIso8601String(),
        'status': 'succeeded',
      });

      await updateTransactionStatus(
        transactionId: transactionId,
        status: TransactionStatus.refunded,
        refundId: refundId,
      );
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'saveRefund',
        'transactionId': transactionId,
        'refundId': refundId,
      });
      throw Exception('Failed to save refund: ${error.message}');
    }
  }

  Future<Transaction?> getTransaction(String transactionId) async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    try {
      final response = await _client!
          .from('transactions')
          .select()
          .eq('id', transactionId)
          .single();

      return Transaction.fromJson(response);
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'getTransaction',
        'transactionId': transactionId,
      });
      return null;
    }
  }

  Future<List<Transaction>> getTransactionsByCustomer(String customerId) async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    try {
      final response = await _client!
          .from('transactions')
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);

      return response.map((data) => Transaction.fromJson(data)).toList();
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'getTransactionsByCustomer',
        'customerId': customerId,
      });
      return [];
    }
  }

  Future<void> seedDatabase() async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    try {
      await _seedCurrencies();
      await _seedTestUsers();
    } catch (e) {
      final error = BegaErrorHandler.handleSupabaseError(e);
      BegaErrorHandler.logError(error, context: {
        'action': 'seedDatabase',
      });
      throw Exception('Failed to seed database: ${error.message}');
    }
  }

  Future<void> _seedCurrencies() async {
    try {
      final currenciesData = CurrencyHelper.supportedCurrencies
          .map((currency) => currency.toJson())
          .toList();

      await _client!.from('currencies').upsert(currenciesData);
    } catch (e) {
      BegaErrorHandler.logError(
        BegaErrorHandler.handleSupabaseError(e),
        context: {'action': '_seedCurrencies'},
      );
    }
  }

  Future<void> _seedTestUsers() async {
    try {
      final testUsers = [
        {
          'id': 'test_user_1',
          'email': 'test1@example.com',
          'name': 'Test User 1',
          'created_at': DateTime.now().toIso8601String(),
        },
        {
          'id': 'test_user_2',
          'email': 'test2@example.com',
          'name': 'Test User 2',
          'created_at': DateTime.now().toIso8601String(),
        },
      ];

      await _client!.from('test_users').upsert(testUsers);
    } catch (e) {
      BegaErrorHandler.logError(
        BegaErrorHandler.handleSupabaseError(e),
        context: {'action': '_seedTestUsers'},
      );
    }
  }

  Future<void> createTables() async {
    if (!_isInitialized || _client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }

    final queries = [
      '''
      CREATE TABLE IF NOT EXISTS currencies (
        code TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        symbol TEXT NOT NULL,
        decimal_places INTEGER DEFAULT 2,
        is_active BOOLEAN DEFAULT true,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS test_users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        amount DECIMAL(10,2) NOT NULL,
        currency TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        customer_id TEXT,
        payment_intent_id TEXT,
        refund_id TEXT,
        failure_reason TEXT,
        cancellation_reason TEXT,
        refunded_at TIMESTAMP WITH TIME ZONE,
        canceled_at TIMESTAMP WITH TIME ZONE,
        metadata JSONB,
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS refunds (
        id TEXT PRIMARY KEY,
        transaction_id TEXT NOT NULL REFERENCES transactions(id),
        amount DECIMAL(10,2) NOT NULL,
        currency TEXT NOT NULL,
        reason TEXT,
        status TEXT DEFAULT 'succeeded',
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
      )
      ''',
    ];

    for (final query in queries) {
      try {
        await _client!.rpc('execute_sql', params: {'query': query});
      } catch (e) {
        BegaErrorHandler.logError(
          BegaErrorHandler.handleSupabaseError(e),
          context: {'action': 'createTables', 'query': query},
        );
      }
    }
  }

  void dispose() {
    _isInitialized = false;
    _client = null;
    _instance = null;
  }
}