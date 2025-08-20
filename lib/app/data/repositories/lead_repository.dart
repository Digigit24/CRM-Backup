import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/lead_model.dart';

class LeadRepository {
  final _client = Supabase.instance.client;

  // Fetch all leads
  Future<List<LeadModel>> getAllLeads() async {
    final response = await _client.from('leads').select('*');
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Fetch leads with pagination
  Future<List<LeadModel>> getLeads({int offset = 0, int limit = 10}) async {
    final response = await _client
        .from('leads')
        .select('*')
        .range(offset, offset + limit - 1);
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Fetch specific columns
  Future<List<Map<String, dynamic>>> getLeadsWithColumns(
    List<String> columns,
  ) async {
    final response = await _client.from('leads').select(columns.join(','));
    return List<Map<String, dynamic>>.from(response);
  }

  // Fetch leads with filtering
  Future<List<LeadModel>> getFilteredLeads({
    String? priority,
    String? nameFilter,
    DateTime? createdAfter,
    DateTime? createdBefore,
  }) async {
    var query = _client.from('leads').select('*');

    if (priority != null) {
      query = query.eq('priority', priority);
    }

    if (nameFilter != null) {
      query = query.ilike('name', '%$nameFilter%');
    }

    if (createdAfter != null) {
      query = query.gte('created_at', createdAfter.toIso8601String());
    }

    if (createdBefore != null) {
      query = query.lte('created_at', createdBefore.toIso8601String());
    }

    final response = await query;
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Get lead by ID
  Future<LeadModel?> getLeadById(int id) async {
    final response = await _client
        .from('leads')
        .select('*')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return LeadModel.fromJson(response);
  }

  // Insert new lead
  Future<LeadModel> insertLead(LeadModel lead) async {
    final response = await _client
        .from('leads')
        .insert(lead.toInsertJson())
        .select()
        .single();
    return LeadModel.fromJson(response);
  }

  // Update lead
  Future<LeadModel> updateLead(int id, Map<String, dynamic> updates) async {
    final response = await _client
        .from('leads')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return LeadModel.fromJson(response);
  }

  // Upsert lead (insert or update on conflict)
  Future<LeadModel> upsertLead(LeadModel lead) async {
    final response = await _client
        .from('leads')
        .upsert(lead.toJson())
        .select()
        .single();
    return LeadModel.fromJson(response);
  }

  // Delete lead
  Future<void> deleteLead(int id) async {
    await _client.from('leads').delete().eq('id', id);
  }

  // Get leads by owner
  Future<List<LeadModel>> getLeadsByOwner(String ownerUserId) async {
    final response = await _client
        .from('leads')
        .select('*')
        .eq('owner_user_id', ownerUserId);
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Get leads by status
  Future<List<LeadModel>> getLeadsByStatus(int statusId) async {
    final response = await _client
        .from('leads')
        .select('*')
        .eq('status_id', statusId);
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Get high priority leads
  Future<List<LeadModel>> getHighPriorityLeads() async {
    final response = await _client
        .from('leads')
        .select('*')
        .eq('priority', 'high');
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Search leads by name, email, or company
  Future<List<LeadModel>> searchLeads(String searchTerm) async {
    final response = await _client
        .from('leads')
        .select('*')
        .or(
          'name.ilike.%$searchTerm%,email.ilike.%$searchTerm%,company.ilike.%$searchTerm%',
        );
    return (response as List).map((json) => LeadModel.fromJson(json)).toList();
  }

  // Get leads count
  Future<int> getLeadsCount() async {
    final response = await _client
        .from('leads')
        .select('*')
        .count(CountOption.exact);
    return response.count;
  }
}
