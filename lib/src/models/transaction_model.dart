import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

enum TransactionStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('succeeded')
  succeeded,
  @JsonValue('failed')
  failed,
  @JsonValue('canceled')
  canceled,
  @JsonValue('refunded')
  refunded,
}

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required double amount,
    required String currency,
    required TransactionStatus status,
    required DateTime createdAt,
    String? customerId,
    String? paymentIntentId,
    String? refundId,
    String? failureReason,
    String? cancellationReason,
    DateTime? refundedAt,
    DateTime? canceledAt,
    Map<String, dynamic>? metadata,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}

extension TransactionExtensions on Transaction {
  bool get isSuccessful => status == TransactionStatus.succeeded;
  
  bool get isFailed => status == TransactionStatus.failed;
  
  bool get isCanceled => status == TransactionStatus.canceled;
  
  bool get isRefunded => status == TransactionStatus.refunded;
  
  bool get isPending => status == TransactionStatus.pending;
  
  String get displayStatus {
    switch (status) {
      case TransactionStatus.pending:
        return 'Processing';
      case TransactionStatus.succeeded:
        return 'Completed';
      case TransactionStatus.failed:
        return 'Failed';
      case TransactionStatus.canceled:
        return 'Canceled';
      case TransactionStatus.refunded:
        return 'Refunded';
    }
  }
  
  Transaction copyWithStatus(TransactionStatus newStatus) {
    return copyWith(status: newStatus);
  }
  
  Transaction markAsRefunded({
    required String refundId,
    DateTime? refundedAt,
  }) {
    return copyWith(
      status: TransactionStatus.refunded,
      refundId: refundId,
      refundedAt: refundedAt ?? DateTime.now(),
    );
  }
  
  Transaction markAsCanceled({
    String? cancellationReason,
    DateTime? canceledAt,
  }) {
    return copyWith(
      status: TransactionStatus.canceled,
      cancellationReason: cancellationReason,
      canceledAt: canceledAt ?? DateTime.now(),
    );
  }
  
  Transaction markAsFailed({required String failureReason}) {
    return copyWith(
      status: TransactionStatus.failed,
      failureReason: failureReason,
    );
  }
}