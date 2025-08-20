import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/lead_status_model.dart';

class LeadStatusRepository {
  final _client = Supabase.instance.client;

  // Fetch all lead statuses
  Future<List<LeadStatusModel>> getAllLeadStatuses() async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Fetch only active lead statuses
  Future<List<LeadStatusModel>> getActiveLeadStatuses() async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('is_active', true)
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Fetch lead statuses with pagination
  Future<List<LeadStatusModel>> getLeadStatuses({
    int offset = 0,
    int limit = 10,
  }) async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .order('order_index', ascending: true)
        .range(offset, offset + limit - 1);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Fetch specific columns
  Future<List<Map<String, dynamic>>> getLeadStatusesWithColumns(
    List<String> columns,
  ) async {
    final response = await _client
        .from('lead_statuses')
        .select(columns.join(','))
        .order('order_index', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  // Get lead status by ID
  Future<LeadStatusModel?> getLeadStatusById(int id) async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return LeadStatusModel.fromJson(response);
  }

  // Get lead status by name
  Future<LeadStatusModel?> getLeadStatusByName(String name) async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('name', name)
        .maybeSingle();

    if (response == null) return null;
    return LeadStatusModel.fromJson(response);
  }

  // Get won statuses
  Future<List<LeadStatusModel>> getWonStatuses() async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('is_won', true)
        .eq('is_active', true)
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Get lost statuses
  Future<List<LeadStatusModel>> getLostStatuses() async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('is_lost', true)
        .eq('is_active', true)
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Get open statuses (neither won nor lost)
  Future<List<LeadStatusModel>> getOpenStatuses() async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('is_won', false)
        .eq('is_lost', false)
        .eq('is_active', true)
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Insert new lead status
  Future<LeadStatusModel> insertLeadStatus(LeadStatusModel leadStatus) async {
    final response = await _client
        .from('lead_statuses')
        .insert(leadStatus.toInsertJson())
        .select()
        .single();
    return LeadStatusModel.fromJson(response);
  }

  // Update lead status
  Future<LeadStatusModel> updateLeadStatus(
    int id,
    Map<String, dynamic> updates,
  ) async {
    // Add updated_at timestamp
    updates['updated_at'] = DateTime.now().toIso8601String();

    final response = await _client
        .from('lead_statuses')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return LeadStatusModel.fromJson(response);
  }

  // Upsert lead status (insert or update on conflict)
  Future<LeadStatusModel> upsertLeadStatus(LeadStatusModel leadStatus) async {
    final response = await _client
        .from('lead_statuses')
        .upsert(leadStatus.toJson())
        .select()
        .single();
    return LeadStatusModel.fromJson(response);
  }

  // Delete lead status (soft delete by setting is_active to false)
  Future<LeadStatusModel> deactivateLeadStatus(int id) async {
    final response = await _client
        .from('lead_statuses')
        .update({
          'is_active': false,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id)
        .select()
        .single();
    return LeadStatusModel.fromJson(response);
  }

  // Hard delete lead status (permanent deletion)
  Future<void> deleteLeadStatus(int id) async {
    await _client.from('lead_statuses').delete().eq('id', id);
  }

  // Reorder lead statuses
  Future<List<LeadStatusModel>> reorderLeadStatuses(List<int> statusIds) async {
    final List<LeadStatusModel> updatedStatuses = [];

    for (int i = 0; i < statusIds.length; i++) {
      final response = await _client
          .from('lead_statuses')
          .update({
            'order_index': i + 1,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', statusIds[i])
          .select()
          .single();
      updatedStatuses.add(LeadStatusModel.fromJson(response));
    }

    return updatedStatuses;
  }

  // Get next order index for new status
  Future<int> getNextOrderIndex() async {
    final response = await _client
        .from('lead_statuses')
        .select('order_index')
        .order('order_index', ascending: false)
        .limit(1);

    if (response.isEmpty) return 1;
    return (response.first['order_index'] as int) + 1;
  }

  // Search lead statuses by name
  Future<List<LeadStatusModel>> searchLeadStatuses(String searchTerm) async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .ilike('name', '%$searchTerm%')
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Get lead statuses count
  Future<int> getLeadStatusesCount({bool? isActive}) async {
    var query = _client.from('lead_statuses').select('*');

    if (isActive != null) {
      query = query.eq('is_active', isActive);
    }

    final response = await query.count(CountOption.exact);
    return response.count;
  }

  // Get lead statuses by color
  Future<List<LeadStatusModel>> getLeadStatusesByColor(String colorHex) async {
    final response = await _client
        .from('lead_statuses')
        .select('*')
        .eq('color_hex', colorHex)
        .order('order_index', ascending: true);
    return (response as List)
        .map((json) => LeadStatusModel.fromJson(json))
        .toList();
  }

  // Subscribe to lead statuses changes
  RealtimeChannel subscribeToLeadStatusesChanges({
    required Function(PostgresChangePayload) onInsert,
    required Function(PostgresChangePayload) onUpdate,
    required Function(PostgresChangePayload) onDelete,
  }) {
    return _client
        .channel('lead_statuses_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'lead_statuses',
          callback: onInsert,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'lead_statuses',
          callback: onUpdate,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'lead_statuses',
          callback: onDelete,
        )
        .subscribe();
  }
}
