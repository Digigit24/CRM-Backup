// lib/app/data/models/payment_model.dart

class PaymentModel {
  final int id;
  final int leadId;
  final String type;
  final double amount;
  final String currency;
  final String? method;
  final String? referenceNo;
  final String? notes;
  final DateTime date;
  final String status;
  final String? attachmentUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  PaymentModel({
    required this.id,
    required this.leadId,
    required this.type,
    required this.amount,
    required this.currency,
    this.method,
    this.referenceNo,
    this.notes,
    required this.date,
    required this.status,
    this.attachmentUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as int,
      leadId: json['lead_id'] as int,
      type: json['type'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'INR',
      method: json['method'] as String?,
      referenceNo: json['reference_no'] as String?,
      notes: json['notes'] as String?,
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
      status: json['status'] as String? ?? '',
      attachmentUrl: json['attachment_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'type': type,
      'amount': amount,
      'currency': currency,
      'method': method,
      'reference_no': referenceNo,
      'notes': notes,
      'date': date.toIso8601String(),
      'status': status,
      'attachment_url': attachmentUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    final json = <String, dynamic>{
      'lead_id': leadId,
      'type': type,
      'amount': amount,
      'currency': currency,
      'date': date.toIso8601String(),
      'status': status,
    };

    if (method != null) json['method'] = method;
    if (referenceNo != null) json['reference_no'] = referenceNo;
    if (notes != null) json['notes'] = notes;
    if (attachmentUrl != null) json['attachment_url'] = attachmentUrl;

    return json;
  }

  // Payment type constants - MATCH API ENUM
  static const String typeIncoming = 'INCOMING';
  static const String typeOutgoing = 'OUTGOING';

  // Payment status constants - MATCH API ENUM
  static const String statusPending = 'PENDING';
  static const String statusCleared = 'CLEARED';
  static const String statusFailed = 'FAILED';

  // Payment method constants
  static const String methodCash = 'cash';
  static const String methodBankTransfer = 'bank_transfer';
  static const String methodUpi = 'upi';
  static const String methodCard = 'card';
  static const String methodCheque = 'cheque';
  static const String methodOnline = 'online';
  static const String methodWallet = 'wallet';

  // Currency constants
  static const String currencyINR = 'INR';
  static const String currencyUSD = 'USD';
  static const String currencyEUR = 'EUR';
  static const String currencyGBP = 'GBP';

  // Utility methods
  bool get isIncoming => type == typeIncoming;
  bool get isOutgoing => type == typeOutgoing;
  bool get isCleared => status == statusCleared;
  bool get isPending => status == statusPending;
  bool get isFailed => status == statusFailed;
  bool get hasAttachment => attachmentUrl != null && attachmentUrl!.isNotEmpty;
  bool get hasReference => referenceNo != null && referenceNo!.isNotEmpty;

  // Get formatted amount with currency
  String get formattedAmount {
    switch (currency) {
      case currencyINR:
        return '₹${amount.toStringAsFixed(2)}';
      case currencyUSD:
        return '\$${amount.toStringAsFixed(2)}';
      case currencyEUR:
        return '€${amount.toStringAsFixed(2)}';
      case currencyGBP:
        return '£${amount.toStringAsFixed(2)}';
      default:
        return '$currency ${amount.toStringAsFixed(2)}';
    }
  }

  // Get display name for payment method
  String get methodDisplayName {
    switch (method) {
      case methodCash:
        return 'Cash';
      case methodBankTransfer:
        return 'Bank Transfer';
      case methodUpi:
        return 'UPI';
      case methodCard:
        return 'Card';
      case methodCheque:
        return 'Cheque';
      case methodOnline:
        return 'Online';
      case methodWallet:
        return 'Wallet';
      default:
        return method ?? 'Unknown';
    }
  }

  // Get display name for payment status
  String get statusDisplayName {
    switch (status) {
      case statusPending:
        return 'Pending';
      case statusCleared:
        return 'Cleared';
      case statusFailed:
        return 'Failed';
      default:
        return status;
    }
  }

  // Get display name for payment type
  String get typeDisplayName {
    switch (type) {
      case typeIncoming:
        return 'Incoming';
      case typeOutgoing:
        return 'Outgoing';
      default:
        return type;
    }
  }

  // Get status color for UI
  String get statusColor {
    switch (status) {
      case statusCleared:
        return '#4CAF50'; // Green
      case statusPending:
        return '#FF9800'; // Orange
      case statusFailed:
        return '#F44336'; // Red
      default:
        return '#757575'; // Grey
    }
  }

  // Get type color for UI
  String get typeColor {
    switch (type) {
      case typeIncoming:
        return '#4CAF50'; // Green
      case typeOutgoing:
        return '#F44336'; // Red
      default:
        return '#757575'; // Grey
    }
  }

  // Check if payment is recent (within last 7 days)
  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(date);
    return difference.inDays <= 7;
  }

  // Check if payment is overdue (for pending payments older than 30 days)
  bool get isOverdue {
    if (status != statusPending) return false;
    final now = DateTime.now();
    final difference = now.difference(date);
    return difference.inDays > 30;
  }

  // Copy with method for easy updates
  PaymentModel copyWith({
    int? id,
    int? leadId,
    String? type,
    double? amount,
    String? currency,
    String? method,
    String? referenceNo,
    String? notes,
    DateTime? date,
    String? status,
    String? attachmentUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      leadId: leadId ?? this.leadId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      method: method ?? this.method,
      referenceNo: referenceNo ?? this.referenceNo,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      status: status ?? this.status,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'PaymentModel(id: $id, leadId: $leadId, type: $type, amount: $formattedAmount, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Helper class for payment statistics
class PaymentSummary {
  final double totalIncoming;
  final double totalOutgoing;
  final double netAmount;
  final int totalPayments;
  final int clearedPayments;
  final int pendingPayments;
  final int failedPayments;
  final Map<String, double> amountByMethod;
  final Map<String, int> countByStatus;
  final PaymentModel? lastPayment;

  PaymentSummary({
    required this.totalIncoming,
    required this.totalOutgoing,
    required this.netAmount,
    required this.totalPayments,
    required this.clearedPayments,
    required this.pendingPayments,
    required this.failedPayments,
    required this.amountByMethod,
    required this.countByStatus,
    this.lastPayment,
  });

  Map<String, dynamic> toJson() {
    return {
      'total_incoming': totalIncoming,
      'total_outgoing': totalOutgoing,
      'net_amount': netAmount,
      'total_payments': totalPayments,
      'cleared_payments': clearedPayments,
      'pending_payments': pendingPayments,
      'failed_payments': failedPayments,
      'amount_by_method': amountByMethod,
      'count_by_status': countByStatus,
      'last_payment': lastPayment?.toJson(),
    };
  }
}
