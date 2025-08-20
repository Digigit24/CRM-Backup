// lib/app/data/repositories/lead_activity_repository.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crm/app/data/models/lead_activity_model.dart';

class LeadActivityRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all activities for a specific lead with pagination
  Future<List<LeadActivityModel>> getActivitiesByLeadId(
    int leadId, {
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _supabase
          .from('lead_activities')
          .select('*')
          .eq('lead_id', leadId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch activities for lead $leadId: $e');
    }
  }

  // Get all activities with optional filters
  Future<List<LeadActivityModel>> getAllActivities({
    String? activityType,
    String? createdBy,
    DateTime? startDate,
    DateTime? endDate,
    String? contentSearch,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase.from('lead_activities').select('*');

      // Apply filters
      if (activityType != null) {
        query = query.eq('activity_type', activityType);
      }

      if (createdBy != null) {
        query = query.eq('created_by', createdBy);
      }

      if (startDate != null) {
        query = query.gte('created_at', startDate.toIso8601String());
      }

      if (endDate != null) {
        query = query.lte('created_at', endDate.toIso8601String());
      }

      if (contentSearch != null && contentSearch.isNotEmpty) {
        query = query.ilike('content', '%$contentSearch%');
      }

      // Apply ordering and pagination
      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch activities: $e');
    }
  }

  // Get a specific activity by ID
  Future<LeadActivityModel?> getActivityById(int id) async {
    try {
      final response = await _supabase
          .from('lead_activities')
          .select('*')
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;

      return LeadActivityModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch activity $id: $e');
    }
  }

  // Create a new activity
  Future<LeadActivityModel> createActivity(LeadActivityModel activity) async {
    try {
      final response = await _supabase
          .from('lead_activities')
          .insert(activity.toInsertJson())
          .select()
          .single();

      return LeadActivityModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create activity: $e');
    }
  }

  // Create a call activity
  Future<LeadActivityModel> createCallActivity({
    required int leadId,
    required String content,
    required String createdBy,
    int? durationSec,
    String? recordingUrl,
    DateTime? nextFollowUpAt,
  }) async {
    final meta = <String, dynamic>{};
    if (durationSec != null) meta['duration_sec'] = durationSec;
    if (recordingUrl != null) meta['recording_url'] = recordingUrl;

    final activity = LeadActivityModel(
      id: 0, // Will be set by database
      leadId: leadId,
      activityType: LeadActivityModel.typeCall,
      content: content,
      meta: meta.isNotEmpty ? meta : null,
      createdBy: createdBy,
      createdAt: DateTime.now(),
      nextFollowUpAt: nextFollowUpAt,
    );

    return createActivity(activity);
  }

  // Create an email activity
  Future<LeadActivityModel> createEmailActivity({
    required int leadId,
    required String content,
    required String createdBy,
    String? to,
    String? subject,
    String? messageId,
    DateTime? nextFollowUpAt,
  }) async {
    final meta = <String, dynamic>{};
    if (to != null) meta['to'] = to;
    if (subject != null) meta['subject'] = subject;
    if (messageId != null) meta['message_id'] = messageId;

    final activity = LeadActivityModel(
      id: 0, // Will be set by database
      leadId: leadId,
      activityType: LeadActivityModel.typeEmail,
      content: content,
      meta: meta.isNotEmpty ? meta : null,
      createdBy: createdBy,
      createdAt: DateTime.now(),
      nextFollowUpAt: nextFollowUpAt,
    );

    return createActivity(activity);
  }

  // Create a meeting activity
  Future<LeadActivityModel> createMeetingActivity({
    required int leadId,
    required String content,
    required String createdBy,
    int? durationSec,
    String? meetingType,
    List<String>? attendees,
    DateTime? nextFollowUpAt,
  }) async {
    final meta = <String, dynamic>{};
    if (durationSec != null) meta['duration_sec'] = durationSec;
    if (meetingType != null) meta['meeting_type'] = meetingType;
    if (attendees != null) meta['attendees'] = attendees;

    final activity = LeadActivityModel(
      id: 0, // Will be set by database
      leadId: leadId,
      activityType: LeadActivityModel.typeMeeting,
      content: content,
      meta: meta.isNotEmpty ? meta : null,
      createdBy: createdBy,
      createdAt: DateTime.now(),
      nextFollowUpAt: nextFollowUpAt,
    );

    return createActivity(activity);
  }

  // Create a simple note activity
  Future<LeadActivityModel> createNoteActivity({
    required int leadId,
    required String content,
    required String createdBy,
    String? channel,
    DateTime? nextFollowUpAt,
  }) async {
    final meta = <String, dynamic>{};
    if (channel != null) meta['channel'] = channel;

    final activity = LeadActivityModel(
      id: 0, // Will be set by database
      leadId: leadId,
      activityType: LeadActivityModel.typeNote,
      content: content,
      meta: meta.isNotEmpty ? meta : null,
      createdBy: createdBy,
      createdAt: DateTime.now(),
      nextFollowUpAt: nextFollowUpAt,
    );

    return createActivity(activity);
  }

  // Update an existing activity
  Future<LeadActivityModel> updateActivity(
    int id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final response = await _supabase
          .from('lead_activities')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return LeadActivityModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update activity $id: $e');
    }
  }

  // Update activity content
  Future<LeadActivityModel> updateActivityContent(
    int id,
    String newContent,
  ) async {
    return updateActivity(id, {'content': newContent});
  }

  // Update next follow-up date
  Future<LeadActivityModel> updateNextFollowUp(
    int id,
    DateTime? nextFollowUpAt,
  ) async {
    return updateActivity(id, {
      'next_follow_up_at': nextFollowUpAt?.toIso8601String(),
    });
  }

  // Delete an activity
  Future<void> deleteActivity(int id) async {
    try {
      await _supabase.from('lead_activities').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete activity $id: $e');
    }
  }

  // Get activities by date range
  Future<List<LeadActivityModel>> getActivitiesByDateRange(
    DateTime startDate,
    DateTime endDate, {
    int? leadId,
    int offset = 0,
    int limit = 50,
  }) async {
    try {
      var query = _supabase
          .from('lead_activities')
          .select('*')
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch activities by date range: $e');
    }
  }

  // Get recent activities (last N days)
  Future<List<LeadActivityModel>> getRecentActivities({
    int days = 7,
    int? leadId,
    int limit = 20,
  }) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return getActivitiesByDateRange(
      cutoffDate,
      DateTime.now(),
      leadId: leadId,
      limit: limit,
    );
  }

  // Get activities by type for a lead
  Future<List<LeadActivityModel>> getActivitiesByTypeAndLead(
    int leadId,
    String activityType, {
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _supabase
          .from('lead_activities')
          .select('*')
          .eq('lead_id', leadId)
          .eq('activity_type', activityType)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch activities by type and lead: $e');
    }
  }

  // Get activities by user
  Future<List<LeadActivityModel>> getActivitiesByUser(
    String userId, {
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _supabase
          .from('lead_activities')
          .select('*')
          .eq('created_by', userId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch activities by user: $e');
    }
  }

  // Get activities with upcoming follow-ups
  Future<List<LeadActivityModel>> getActivitiesWithUpcomingFollowUps({
    DateTime? beforeDate,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase
          .from('lead_activities')
          .select('*')
          .not('next_follow_up_at', 'is', null);

      if (beforeDate != null) {
        query = query.lte('next_follow_up_at', beforeDate.toIso8601String());
      }

      final response = await query
          .order('next_follow_up_at', ascending: true)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch activities with follow-ups: $e');
    }
  }

  // Get overdue follow-ups
  Future<List<LeadActivityModel>> getOverdueFollowUps({
    int offset = 0,
    int limit = 20,
  }) async {
    return getActivitiesWithUpcomingFollowUps(
      beforeDate: DateTime.now(),
      offset: offset,
      limit: limit,
    );
  }

  // Get activity summary for a lead
  Future<ActivitySummary> getActivitySummaryByLeadId(int leadId) async {
    try {
      final activities = await getActivitiesByLeadId(leadId, limit: 1000);

      final typeCounts = <String, int>{};
      for (final activity in activities) {
        typeCounts[activity.activityType] =
            (typeCounts[activity.activityType] ?? 0) + 1;
      }

      final lastActivity = activities.isNotEmpty ? activities.first : null;

      return ActivitySummary(
        totalActivities: activities.length,
        activityCounts: typeCounts,
        lastActivity: lastActivity,
        lastActivityDate: lastActivity?.createdAt,
      );
    } catch (e) {
      throw Exception('Failed to get activity summary for lead $leadId: $e');
    }
  }

  // Bulk create activities
  Future<List<LeadActivityModel>> createBulkActivities(
    List<LeadActivityModel> activities,
  ) async {
    try {
      final insertData = activities.map((a) => a.toInsertJson()).toList();

      final response = await _supabase
          .from('lead_activities')
          .insert(insertData)
          .select();

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to create bulk activities: $e');
    }
  }

  // Search activities by content
  Future<List<LeadActivityModel>> searchActivities(
    String searchTerm, {
    int? leadId,
    String? activityType,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      var query = _supabase
          .from('lead_activities')
          .select('*')
          .ilike('content', '%$searchTerm%');

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (activityType != null) {
        query = query.eq('activity_type', activityType);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeadActivityModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search activities: $e');
    }
  }

  // Subscribe to real-time changes
  RealtimeChannel subscribeToActivities({
    required Function(LeadActivityModel) onInsert,
    required Function(LeadActivityModel) onUpdate,
    required Function(int) onDelete,
  }) {
    return _supabase
        .channel('lead-activities-feed')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'lead_activities',
          callback: (payload) {
            final activity = LeadActivityModel.fromJson(payload.newRecord);
            onInsert(activity);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'lead_activities',
          callback: (payload) {
            final activity = LeadActivityModel.fromJson(payload.newRecord);
            onUpdate(activity);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'lead_activities',
          callback: (payload) {
            final id = payload.oldRecord['id'] as int;
            onDelete(id);
          },
        )
        .subscribe();
  }
}

// Helper class for activity summaries
class ActivitySummary {
  final int totalActivities;
  final Map<String, int> activityCounts;
  final LeadActivityModel? lastActivity;
  final DateTime? lastActivityDate;

  ActivitySummary({
    required this.totalActivities,
    required this.activityCounts,
    this.lastActivity,
    this.lastActivityDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'total_activities': totalActivities,
      'activity_counts': activityCounts,
      'last_activity': lastActivity?.toJson(),
      'last_activity_date': lastActivityDate?.toIso8601String(),
    };
  }
}
