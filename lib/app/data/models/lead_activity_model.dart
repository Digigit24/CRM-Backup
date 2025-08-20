// lib/app/data/models/lead_activity_model.dart

class LeadActivityModel {
  final int id;
  final int leadId;
  final String activityType;
  final String content;
  final Map<String, dynamic>? meta;
  final String createdBy;
  final DateTime createdAt;
  final DateTime? nextFollowUpAt;

  LeadActivityModel({
    required this.id,
    required this.leadId,
    required this.activityType,
    required this.content,
    this.meta,
    required this.createdBy,
    required this.createdAt,
    this.nextFollowUpAt,
  });

  factory LeadActivityModel.fromJson(Map<String, dynamic> json) {
    return LeadActivityModel(
      id: json['id'] as int,
      leadId: json['lead_id'] as int,
      activityType: json['activity_type'] as String? ?? '',
      content: json['content'] as String? ?? '',
      meta: json['meta'] != null
          ? Map<String, dynamic>.from(json['meta'])
          : null,
      createdBy: json['created_by'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      nextFollowUpAt: json['next_follow_up_at'] != null
          ? DateTime.parse(json['next_follow_up_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'activity_type': activityType,
      'content': content,
      'meta': meta,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'next_follow_up_at': nextFollowUpAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    final json = <String, dynamic>{
      'lead_id': leadId,
      'activity_type': activityType,
      'content': content,
      'created_by': createdBy,
    };

    if (meta != null) json['meta'] = meta;
    if (nextFollowUpAt != null) {
      json['next_follow_up_at'] = nextFollowUpAt!.toIso8601String();
    }

    return json;
  }

  // Helper methods for activity types
  static const String typeCall = 'call';
  static const String typeEmail = 'email';
  static const String typeMeeting = 'meeting';
  static const String typeNote = 'note';
  static const String typeTask = 'task';
  static const String typeFollowUp = 'follow_up';
  static const String typeDemo = 'demo';
  static const String typeProposal = 'proposal';
  static const String typeContract = 'contract';
  static const String typeStatusChange = 'status_change';
  static const String typeSms = 'sms';
  static const String typeWhatsapp = 'whatsapp';

  // Utility methods for meta data
  int? get durationSec => meta?['duration_sec'] as int?;
  String? get recordingUrl => meta?['recording_url'] as String?;
  String? get channel => meta?['channel'] as String?;
  String? get direction => meta?['direction'] as String?;
  String? get to => meta?['to'] as String?;
  String? get subject => meta?['subject'] as String?;
  String? get messageId => meta?['message_id'] as String?;
  String? get filename => meta?['filename'] as String?;

  // Utility methods
  bool get hasFollowUp => nextFollowUpAt != null;
  bool get isFollowUpOverdue =>
      nextFollowUpAt != null && nextFollowUpAt!.isBefore(DateTime.now());
  bool get hasRecording => recordingUrl != null && recordingUrl!.isNotEmpty;

  // Get duration in minutes (converted from seconds)
  int? get durationMin =>
      durationSec != null ? (durationSec! / 60).round() : null;

  // Check if it's a call activity
  bool get isCall => activityType == typeCall;
  bool get isEmail => activityType == typeEmail;
  bool get isMeeting => activityType == typeMeeting;
  bool get isNote => activityType == typeNote;

  // Copy with method for easy updates
  LeadActivityModel copyWith({
    int? id,
    int? leadId,
    String? activityType,
    String? content,
    Map<String, dynamic>? meta,
    String? createdBy,
    DateTime? createdAt,
    DateTime? nextFollowUpAt,
  }) {
    return LeadActivityModel(
      id: id ?? this.id,
      leadId: leadId ?? this.leadId,
      activityType: activityType ?? this.activityType,
      content: content ?? this.content,
      meta: meta ?? this.meta,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      nextFollowUpAt: nextFollowUpAt ?? this.nextFollowUpAt,
    );
  }

  @override
  String toString() {
    return 'LeadActivityModel(id: $id, leadId: $leadId, type: $activityType, content: $content)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LeadActivityModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
