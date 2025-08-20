class LeadOrderModel {
  final int id;
  final int leadId;
  final int statusId;
  final double position;
  final int? boardId;
  final DateTime updatedAt;

  LeadOrderModel({
    required this.id,
    required this.leadId,
    required this.statusId,
    required this.position,
    this.boardId,
    required this.updatedAt,
  });

  factory LeadOrderModel.fromJson(Map<String, dynamic> json) {
    return LeadOrderModel(
      id: json['id'] as int,
      leadId: json['lead_id'] as int,
      statusId: json['status_id'] as int,
      position: (json['position'] as num).toDouble(),
      boardId: json['board_id'] as int?,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'status_id': statusId,
      'position': position,
      'board_id': boardId,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toUpsertPayload() {
    return {
      'lead_id': leadId,
      'status_id': statusId,
      'position': position,
      if (boardId != null) 'board_id': boardId,
    };
  }
}
