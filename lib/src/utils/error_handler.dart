import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum BegaErrorType {
  stripe,
  supabase,
  network,
  validation,
  unknown,
}

class BegaError {
  final BegaErrorType type;
  final String message;
  final String? code;
  final dynamic originalError;

  const BegaError({
    required this.type,
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'BegaError($type): $message';
}

class BegaErrorHandler {
  static BegaError handleStripeError(dynamic error) {
    if (error is StripeException) {
      return BegaError(
        type: BegaErrorType.stripe,
        message: error.error.localizedMessage ?? 'Stripe error occurred',
        code: error.error.code.name,
        originalError: error,
      );
    }
    
    return BegaError(
      type: BegaErrorType.stripe,
      message: 'Unknown Stripe error: ${error.toString()}',
      originalError: error,
    );
  }

  static BegaError handleSupabaseError(dynamic error) {
    if (error is PostgrestException) {
      return BegaError(
        type: BegaErrorType.supabase,
        message: error.message,
        code: error.code,
        originalError: error,
      );
    }
    
    if (error is AuthException) {
      return BegaError(
        type: BegaErrorType.supabase,
        message: error.message,
        originalError: error,
      );
    }
    
    if (error is StorageException) {
      return BegaError(
        type: BegaErrorType.supabase,
        message: error.message,
        originalError: error,
      );
    }
    
    return BegaError(
      type: BegaErrorType.supabase,
      message: 'Unknown Supabase error: ${error.toString()}',
      originalError: error,
    );
  }

  static BegaError handleNetworkError(dynamic error) {
    return BegaError(
      type: BegaErrorType.network,
      message: 'Network error: ${error.toString()}',
      originalError: error,
    );
  }

  static BegaError handleValidationError(String message) {
    return BegaError(
      type: BegaErrorType.validation,
      message: message,
    );
  }

  static BegaError handleGenericError(dynamic error) {
    if (error is StripeException) {
      return handleStripeError(error);
    }
    
    if (error is PostgrestException || error is AuthException || error is StorageException) {
      return handleSupabaseError(error);
    }
    
    return BegaError(
      type: BegaErrorType.unknown,
      message: error.toString(),
      originalError: error,
    );
  }

  static String getUserFriendlyMessage(BegaError error) {
    switch (error.type) {
      case BegaErrorType.stripe:
        return _getStripeUserMessage(error);
      case BegaErrorType.supabase:
        return _getSupabaseUserMessage(error);
      case BegaErrorType.network:
        return 'Please check your internet connection and try again.';
      case BegaErrorType.validation:
        return error.message;
      case BegaErrorType.unknown:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  static String _getStripeUserMessage(BegaError error) {
    switch (error.code) {
      case 'CardDeclined':
        return 'Your card was declined. Please try a different payment method.';
      case 'ExpiredCard':
        return 'Your card has expired. Please use a different card.';
      case 'IncorrectCvc':
        return 'The security code you entered is incorrect.';
      case 'ProcessingError':
        return 'There was an error processing your payment. Please try again.';
      case 'IncorrectNumber':
        return 'The card number you entered is incorrect.';
      case 'InvalidExpiryMonth':
      case 'InvalidExpiryYear':
        return 'The expiry date you entered is invalid.';
      case 'Canceled':
        return 'Payment was canceled.';
      default:
        return error.message.isNotEmpty 
            ? error.message 
            : 'Payment failed. Please try again.';
    }
  }

  static String _getSupabaseUserMessage(BegaError error) {
    if (error.message.contains('network') || error.message.contains('timeout')) {
      return 'Connection issue. Please check your internet and try again.';
    }
    
    if (error.message.contains('unauthorized') || error.message.contains('permission')) {
      return 'You don\'t have permission to perform this action.';
    }
    
    if (error.message.contains('not found')) {
      return 'The requested data could not be found.';
    }
    
    return 'A database error occurred. Please try again later.';
  }

  static void logError(BegaError error, {Map<String, dynamic>? context}) {
    print('[BEGA ERROR] ${error.type.name.toUpperCase()}: ${error.message}');
    
    if (context != null) {
      print('[BEGA CONTEXT] ${context.toString()}');
    }
    
    if (error.originalError != null) {
      print('[BEGA ORIGINAL] ${error.originalError.toString()}');
    }
  }
}