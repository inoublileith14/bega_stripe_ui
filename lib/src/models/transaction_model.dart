enum TransactionStatus {
  pending,
  succeeded,
  failed,
  canceled,
  refunded,
}

class Transaction {
  final String id;
  final double amount;
  final String currency;
  final TransactionStatus status;
  final DateTime createdAt;
  final String? customerId;
  final String? paymentIntentId;
  final String? refundId;
  final String? failureReason;
  final String? cancellationReason;
  final DateTime? refundedAt;
  final DateTime? canceledAt;
  final Map<String, dynamic>? metadata;

  const Transaction({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.customerId,
    this.paymentIntentId,
    this.refundId,
    this.failureReason,
    this.cancellationReason,
    this.refundedAt,
    this.canceledAt,
    this.metadata,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TransactionStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      customerId: json['customer_id'] as String?,
      paymentIntentId: json['payment_intent_id'] as String?,
      refundId: json['refund_id'] as String?,
      failureReason: json['failure_reason'] as String?,
      cancellationReason: json['cancellation_reason'] as String?,
      refundedAt: json['refunded_at'] != null 
          ? DateTime.parse(json['refunded_at'] as String) 
          : null,
      canceledAt: json['canceled_at'] != null 
          ? DateTime.parse(json['canceled_at'] as String) 
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'currency': currency,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'customer_id': customerId,
      'payment_intent_id': paymentIntentId,
      'refund_id': refundId,
      'failure_reason': failureReason,
      'cancellation_reason': cancellationReason,
      'refunded_at': refundedAt?.toIso8601String(),
      'canceled_at': canceledAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  Transaction copyWith({
    String? id,
    double? amount,
    String? currency,
    TransactionStatus? status,
    DateTime? createdAt,
    String? customerId,
    String? paymentIntentId,
    String? refundId,
    String? failureReason,
    String? cancellationReason,
    DateTime? refundedAt,
    DateTime? canceledAt,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      customerId: customerId ?? this.customerId,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
      refundId: refundId ?? this.refundId,
      failureReason: failureReason ?? this.failureReason,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      refundedAt: refundedAt ?? this.refundedAt,
      canceledAt: canceledAt ?? this.canceledAt,
      metadata: metadata ?? this.metadata,
    );
  }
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