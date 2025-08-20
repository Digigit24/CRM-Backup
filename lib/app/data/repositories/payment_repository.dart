// lib/app/data/repositories/payment_repository.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crm/app/data/models/payment_model.dart';

class PaymentRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all payments for a specific lead with pagination
  Future<List<PaymentModel>> getPaymentsByLeadId(
    int leadId, {
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _supabase
          .from('payments')
          .select('*')
          .eq('lead_id', leadId)
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch payments for lead $leadId: $e');
    }
  }

  // Get all payments with optional filters
  Future<List<PaymentModel>> getAllPayments({
    String? type,
    String? status,
    String? method,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    double? minAmount,
    double? maxAmount,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase.from('payments').select('*');

      // Apply filters
      if (type != null) {
        query = query.eq('type', type);
      }

      if (status != null) {
        query = query.eq('status', status);
      }

      if (method != null) {
        query = query.eq('method', method);
      }

      if (currency != null) {
        query = query.eq('currency', currency);
      }

      if (startDate != null) {
        query = query.gte('date', startDate.toIso8601String());
      }

      if (endDate != null) {
        query = query.lte('date', endDate.toIso8601String());
      }

      if (minAmount != null) {
        query = query.gte('amount', minAmount);
      }

      if (maxAmount != null) {
        query = query.lte('amount', maxAmount);
      }

      // Apply ordering and pagination
      final response = await query
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch payments: $e');
    }
  }

  // Get a specific payment by ID
  Future<PaymentModel?> getPaymentById(int id) async {
    try {
      final response = await _supabase
          .from('payments')
          .select('*')
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;

      return PaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch payment $id: $e');
    }
  }

  // Create a new payment
  Future<PaymentModel> createPayment(PaymentModel payment) async {
    try {
      final response = await _supabase
          .from('payments')
          .insert(payment.toInsertJson())
          .select()
          .single();

      return PaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  // Create an incoming payment
  Future<PaymentModel> createIncomingPayment({
    required int leadId,
    required double amount,
    required String currency,
    required DateTime date,
    String? method,
    String? referenceNo,
    String? notes,
    String? attachmentUrl,
    String status = PaymentModel.statusCleared,
  }) async {
    final payment = PaymentModel(
      id: 0, // Will be set by database
      leadId: leadId,
      type: PaymentModel.typeIncoming,
      amount: amount,
      currency: currency,
      method: method,
      referenceNo: referenceNo,
      notes: notes,
      date: date,
      status: status,
      attachmentUrl: attachmentUrl,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return createPayment(payment);
  }

  // Create an outgoing payment
  Future<PaymentModel> createOutgoingPayment({
    required int leadId,
    required double amount,
    required String currency,
    required DateTime date,
    String? method,
    String? referenceNo,
    String? notes,
    String? attachmentUrl,
    String status = PaymentModel.statusCleared,
  }) async {
    final payment = PaymentModel(
      id: 0, // Will be set by database
      leadId: leadId,
      type: PaymentModel.typeOutgoing,
      amount: amount,
      currency: currency,
      method: method,
      referenceNo: referenceNo,
      notes: notes,
      date: date,
      status: status,
      attachmentUrl: attachmentUrl,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return createPayment(payment);
  }

  // Update an existing payment
  Future<PaymentModel> updatePayment(
    int id,
    Map<String, dynamic> updates,
  ) async {
    try {
      // Add updated_at timestamp
      updates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('payments')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return PaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update payment $id: $e');
    }
  }

  // Update payment status
  Future<PaymentModel> updatePaymentStatus(
    int id,
    String status, {
    String? notes,
  }) async {
    final updates = <String, dynamic>{'status': status};
    if (notes != null) updates['notes'] = notes;

    return updatePayment(id, updates);
  }

  // Update payment amount
  Future<PaymentModel> updatePaymentAmount(
    int id,
    double amount, {
    String? notes,
  }) async {
    final updates = <String, dynamic>{'amount': amount};
    if (notes != null) updates['notes'] = notes;

    return updatePayment(id, updates);
  }

  // Add attachment to payment
  Future<PaymentModel> addPaymentAttachment(
    int id,
    String attachmentUrl,
  ) async {
    return updatePayment(id, {'attachment_url': attachmentUrl});
  }

  // Upsert payment (insert or update on conflict)
  Future<PaymentModel> upsertPayment(PaymentModel payment) async {
    try {
      final data = payment.toJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('payments')
          .upsert(data)
          .select()
          .single();

      return PaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to upsert payment: $e');
    }
  }

  // Delete a payment
  Future<void> deletePayment(int id) async {
    try {
      await _supabase.from('payments').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete payment $id: $e');
    }
  }

  // Get payments by date range
  Future<List<PaymentModel>> getPaymentsByDateRange(
    DateTime startDate,
    DateTime endDate, {
    int? leadId,
    String? type,
    String? status,
    int offset = 0,
    int limit = 50,
  }) async {
    try {
      var query = _supabase
          .from('payments')
          .select('*')
          .gte('date', startDate.toIso8601String())
          .lte('date', endDate.toIso8601String());

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (type != null) {
        query = query.eq('type', type);
      }

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch payments by date range: $e');
    }
  }

  // Get recent payments (last N days)
  Future<List<PaymentModel>> getRecentPayments({
    int days = 30,
    int? leadId,
    String? type,
    int limit = 20,
  }) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return getPaymentsByDateRange(
      cutoffDate,
      DateTime.now(),
      leadId: leadId,
      type: type,
      limit: limit,
    );
  }

  // Get payments by status
  Future<List<PaymentModel>> getPaymentsByStatus(
    String status, {
    int? leadId,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase.from('payments').select('*').eq('status', status);

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      final response = await query
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch payments by status: $e');
    }
  }

  // Get pending payments
  Future<List<PaymentModel>> getPendingPayments({
    int? leadId,
    int limit = 20,
  }) async {
    return getPaymentsByStatus(
      PaymentModel.statusPending,
      leadId: leadId,
      limit: limit,
    );
  }

  // Get failed payments
  Future<List<PaymentModel>> getFailedPayments({
    int? leadId,
    int limit = 20,
  }) async {
    return getPaymentsByStatus(
      PaymentModel.statusFailed,
      leadId: leadId,
      limit: limit,
    );
  }

  // Get cleared payments
  Future<List<PaymentModel>> getClearedPayments({
    int? leadId,
    int limit = 20,
  }) async {
    return getPaymentsByStatus(
      PaymentModel.statusCleared,
      leadId: leadId,
      limit: limit,
    );
  }

  // Get overdue payments (pending payments older than 30 days)
  Future<List<PaymentModel>> getOverduePayments({
    int? leadId,
    int daysCutoff = 30,
    int limit = 20,
  }) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: daysCutoff));

      var query = _supabase
          .from('payments')
          .select('*')
          .eq('status', PaymentModel.statusPending)
          .lte('date', cutoffDate.toIso8601String());

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      final response = await query
          .order('date', ascending: true)
          .range(0, limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch overdue payments: $e');
    }
  }

  // Get payments by method
  Future<List<PaymentModel>> getPaymentsByMethod(
    String method, {
    int? leadId,
    DateTime? startDate,
    DateTime? endDate,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase.from('payments').select('*').eq('method', method);

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (startDate != null) {
        query = query.gte('date', startDate.toIso8601String());
      }

      if (endDate != null) {
        query = query.lte('date', endDate.toIso8601String());
      }

      final response = await query
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch payments by method: $e');
    }
  }

  // Search payments by reference number or notes
  Future<List<PaymentModel>> searchPayments(
    String searchTerm, {
    int? leadId,
    String? type,
    String? status,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase
          .from('payments')
          .select('*')
          .or('reference_no.ilike.%$searchTerm%,notes.ilike.%$searchTerm%');

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (type != null) {
        query = query.eq('type', type);
      }

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search payments: $e');
    }
  }

  // Get payment summary for a lead
  Future<PaymentSummary> getPaymentSummaryByLeadId(int leadId) async {
    try {
      final payments = await getPaymentsByLeadId(leadId, limit: 1000);

      double totalIncoming = 0;
      double totalOutgoing = 0;
      int clearedPayments = 0;
      int pendingPayments = 0;
      int failedPayments = 0;

      final amountByMethod = <String, double>{};
      final countByStatus = <String, int>{};

      for (final payment in payments) {
        // Calculate totals by type (only cleared payments)
        if (payment.isIncoming && payment.isCleared) {
          totalIncoming += payment.amount;
        } else if (payment.isOutgoing && payment.isCleared) {
          totalOutgoing += payment.amount;
        }

        // Count by status
        switch (payment.status) {
          case PaymentModel.statusCleared:
            clearedPayments++;
            break;
          case PaymentModel.statusPending:
            pendingPayments++;
            break;
          case PaymentModel.statusFailed:
            failedPayments++;
            break;
        }

        // Amount by method (only cleared payments)
        if (payment.isCleared && payment.method != null) {
          amountByMethod[payment.method!] =
              (amountByMethod[payment.method!] ?? 0) + payment.amount;
        }

        // Count by status
        countByStatus[payment.status] =
            (countByStatus[payment.status] ?? 0) + 1;
      }

      final lastPayment = payments.isNotEmpty ? payments.first : null;

      return PaymentSummary(
        totalIncoming: totalIncoming,
        totalOutgoing: totalOutgoing,
        netAmount: totalIncoming - totalOutgoing,
        totalPayments: payments.length,
        clearedPayments: clearedPayments,
        pendingPayments: pendingPayments,
        failedPayments: failedPayments,
        amountByMethod: amountByMethod,
        countByStatus: countByStatus,
        lastPayment: lastPayment,
      );
    } catch (e) {
      throw Exception('Failed to get payment summary for lead $leadId: $e');
    }
  }

  // Get payment statistics for date range
  Future<PaymentSummary> getPaymentStatistics({
    DateTime? startDate,
    DateTime? endDate,
    int? leadId,
    String? currency,
  }) async {
    try {
      final payments = await getPaymentsByDateRange(
        startDate ?? DateTime.now().subtract(const Duration(days: 365)),
        endDate ?? DateTime.now(),
        leadId: leadId,
        limit: 1000,
      );

      // Filter by currency if specified
      final filteredPayments = currency != null
          ? payments.where((p) => p.currency == currency).toList()
          : payments;

      double totalIncoming = 0;
      double totalOutgoing = 0;
      int clearedPayments = 0;
      int pendingPayments = 0;
      int failedPayments = 0;

      final amountByMethod = <String, double>{};
      final countByStatus = <String, int>{};

      for (final payment in filteredPayments) {
        // Calculate totals by type (only cleared payments)
        if (payment.isIncoming && payment.isCleared) {
          totalIncoming += payment.amount;
        } else if (payment.isOutgoing && payment.isCleared) {
          totalOutgoing += payment.amount;
        }

        // Count by status
        switch (payment.status) {
          case PaymentModel.statusCleared:
            clearedPayments++;
            break;
          case PaymentModel.statusPending:
            pendingPayments++;
            break;
          case PaymentModel.statusFailed:
            failedPayments++;
            break;
        }

        // Amount by method (only cleared payments)
        if (payment.isCleared && payment.method != null) {
          amountByMethod[payment.method!] =
              (amountByMethod[payment.method!] ?? 0) + payment.amount;
        }

        // Count by status
        countByStatus[payment.status] =
            (countByStatus[payment.status] ?? 0) + 1;
      }

      final lastPayment = filteredPayments.isNotEmpty
          ? filteredPayments.first
          : null;

      return PaymentSummary(
        totalIncoming: totalIncoming,
        totalOutgoing: totalOutgoing,
        netAmount: totalIncoming - totalOutgoing,
        totalPayments: filteredPayments.length,
        clearedPayments: clearedPayments,
        pendingPayments: pendingPayments,
        failedPayments: failedPayments,
        amountByMethod: amountByMethod,
        countByStatus: countByStatus,
        lastPayment: lastPayment,
      );
    } catch (e) {
      throw Exception('Failed to get payment statistics: $e');
    }
  }

  // Bulk create payments
  Future<List<PaymentModel>> createBulkPayments(
    List<PaymentModel> payments,
  ) async {
    try {
      final insertData = payments.map((p) => p.toInsertJson()).toList();

      final response = await _supabase
          .from('payments')
          .insert(insertData)
          .select();

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to create bulk payments: $e');
    }
  }

  // Subscribe to real-time changes
  RealtimeChannel subscribeToPayments({
    required Function(PaymentModel) onInsert,
    required Function(PaymentModel) onUpdate,
    required Function(int) onDelete,
  }) {
    return _supabase
        .channel('payments-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'payments',
          callback: (payload) {
            final payment = PaymentModel.fromJson(payload.newRecord);
            onInsert(payment);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'payments',
          callback: (payload) {
            final payment = PaymentModel.fromJson(payload.newRecord);
            onUpdate(payment);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'payments',
          callback: (payload) {
            final id = payload.oldRecord['id'] as int;
            onDelete(id);
          },
        )
        .subscribe();
  }
}
