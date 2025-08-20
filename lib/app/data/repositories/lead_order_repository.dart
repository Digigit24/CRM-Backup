import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/lead_order_model.dart';

class LeadOrderRepository {
  final _client = Supabase.instance.client;
  static const String table = 'lead_orders';

  Future<List<LeadOrderModel>> getOrdersForLeadIds(List<int> leadIds) async {
    if (leadIds.isEmpty) return [];
    final response = await _client
        .from(table)
        .select('*')
        .inFilter('lead_id', leadIds);
    return (response as List)
        .map((e) => LeadOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LeadOrderModel>> getOrdersByStatus(int statusId) async {
    final response = await _client
        .from(table)
        .select('*')
        .eq('status_id', statusId)
        .order('position', ascending: true);
    return (response as List)
        .map((e) => LeadOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<LeadOrderModel> upsertOrder({
    required int leadId,
    required int statusId,
    required double position,
    int? boardId,
  }) async {
    final payload = {
      'lead_id': leadId,
      'status_id': statusId,
      'position': position,
      if (boardId != null) 'board_id': boardId,
    };
    final response = await _client
        .from(table)
        .upsert(payload, onConflict: 'lead_id,status_id')
        .select()
        .single();
    return LeadOrderModel.fromJson(response as Map<String, dynamic>);
  }

  Future<List<LeadOrderModel>> upsertOrdersBulk(
    List<LeadOrderModel> items,
  ) async {
    if (items.isEmpty) return [];
    final payload = items.map((e) => e.toUpsertPayload()).toList();
    final response = await _client
        .from(table)
        .upsert(payload, onConflict: 'lead_id,status_id')
        .select();
    return (response as List)
        .map((e) => LeadOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
