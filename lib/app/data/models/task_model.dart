// lib/app/data/models/task_model.dart

class TaskModel {
  final int id;
  final int leadId;
  final String title;
  final String? description;
  final String status;
  final String priority;
  final DateTime? dueDate;
  final String? assigneeUserId;
  final String? reporterUserId;
  final List<ChecklistItem>? checklist;
  final int attachmentsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  TaskModel({
    required this.id,
    required this.leadId,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.dueDate,
    this.assigneeUserId,
    this.reporterUserId,
    this.checklist,
    required this.attachmentsCount,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as int,
      leadId: json['lead_id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      status: json['status'] as String? ?? statusTodo,
      priority: json['priority'] as String? ?? priorityMedium,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      assigneeUserId: json['assignee_user_id'] as String?,
      reporterUserId: json['reporter_user_id'] as String?,
      checklist: json['checklist'] != null
          ? (json['checklist'] as List)
                .map((item) => ChecklistItem.fromJson(item))
                .toList()
          : null,
      attachmentsCount: json['attachments_count'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'due_date': dueDate?.toIso8601String(),
      'assignee_user_id': assigneeUserId,
      'reporter_user_id': reporterUserId,
      'checklist': checklist?.map((item) => item.toJson()).toList(),
      'attachments_count': attachmentsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    final json = <String, dynamic>{
      'lead_id': leadId,
      'title': title,
      'status': status,
      'priority': priority,
      'attachments_count': attachmentsCount,
    };

    if (description != null) json['description'] = description;
    if (dueDate != null) json['due_date'] = dueDate!.toIso8601String();
    if (assigneeUserId != null) json['assignee_user_id'] = assigneeUserId;
    if (reporterUserId != null) json['reporter_user_id'] = reporterUserId;
    if (checklist != null) {
      json['checklist'] = checklist!.map((item) => item.toJson()).toList();
    }

    return json;
  }

  // Task status constants - Updated to match database enum (uppercase)
  static const String statusTodo = 'TODO';
  static const String statusInProgress = 'IN_PROGRESS';
  static const String statusDone = 'DONE';

  // Priority constants - Updated to match database enum (uppercase)
  static const String priorityLow = 'LOW';
  static const String priorityMedium = 'MEDIUM';
  static const String priorityHigh = 'HIGH';

  // Utility methods
  bool get isTodo => status == statusTodo;
  bool get isInProgress => status == statusInProgress;
  bool get isDone => status == statusDone;
  bool get isCompleted => isDone;

  bool get isLowPriority => priority == priorityLow;
  bool get isMediumPriority => priority == priorityMedium;
  bool get isHighPriority => priority == priorityHigh;

  bool get hasAssignee => assigneeUserId != null && assigneeUserId!.isNotEmpty;
  bool get hasReporter => reporterUserId != null && reporterUserId!.isNotEmpty;
  bool get hasDueDate => dueDate != null;
  bool get hasDescription => description != null && description!.isNotEmpty;
  bool get hasChecklist => checklist != null && checklist!.isNotEmpty;
  bool get hasAttachments => attachmentsCount > 0;

  // Check if task is overdue
  bool get isOverdue {
    if (dueDate == null || isDone) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  // Check if task is due soon (within next 24 hours)
  bool get isDueSoon {
    if (dueDate == null || isDone) return false;
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    return dueDate!.isBefore(tomorrow) && dueDate!.isAfter(now);
  }

  // Get checklist completion percentage
  double get checklistCompletionPercentage {
    if (checklist == null || checklist!.isEmpty) return 0.0;
    final completedItems = checklist!.where((item) => item.done).length;
    return (completedItems / checklist!.length) * 100;
  }

  // Get number of completed checklist items
  int get completedChecklistItems {
    if (checklist == null) return 0;
    return checklist!.where((item) => item.done).length;
  }

  // Get total checklist items
  int get totalChecklistItems {
    return checklist?.length ?? 0;
  }

  // Check if all checklist items are completed
  bool get isChecklistCompleted {
    if (checklist == null || checklist!.isEmpty) return true;
    return checklist!.every((item) => item.done);
  }

  // Get display name for status
  String get statusDisplayName {
    switch (status) {
      case statusTodo:
        return 'To Do';
      case statusInProgress:
        return 'In Progress';
      case statusDone:
        return 'Done';
      default:
        return status;
    }
  }

  // Get display name for priority
  String get priorityDisplayName {
    switch (priority) {
      case priorityLow:
        return 'Low';
      case priorityMedium:
        return 'Medium';
      case priorityHigh:
        return 'High';
      default:
        return priority;
    }
  }

  // Get status color for UI
  String get statusColor {
    switch (status) {
      case statusTodo:
        return '#757575'; // Grey
      case statusInProgress:
        return '#2196F3'; // Blue
      case statusDone:
        return '#4CAF50'; // Green
      default:
        return '#757575'; // Grey
    }
  }

  // Get priority color for UI
  String get priorityColor {
    switch (priority) {
      case priorityLow:
        return '#4CAF50'; // Green
      case priorityMedium:
        return '#FF9800'; // Orange
      case priorityHigh:
        return '#F44336'; // Red
      default:
        return '#757575'; // Grey
    }
  }

  // Get priority order for sorting (higher number = higher priority)
  int get priorityOrder {
    switch (priority) {
      case priorityHigh:
        return 3;
      case priorityMedium:
        return 2;
      case priorityLow:
        return 1;
      default:
        return 0;
    }
  }

  // Get status order for sorting
  int get statusOrder {
    switch (status) {
      case statusTodo:
        return 1;
      case statusInProgress:
        return 2;
      case statusDone:
        return 3;
      default:
        return 0;
    }
  }

  // Get days until due date
  int? get daysUntilDue {
    if (dueDate == null) return null;
    final now = DateTime.now();
    final difference = dueDate!.difference(now);
    return difference.inDays;
  }

  // Get hours until due date
  int? get hoursUntilDue {
    if (dueDate == null) return null;
    final now = DateTime.now();
    final difference = dueDate!.difference(now);
    return difference.inHours;
  }

  // Copy with method for easy updates
  TaskModel copyWith({
    int? id,
    int? leadId,
    String? title,
    String? description,
    String? status,
    String? priority,
    DateTime? dueDate,
    String? assigneeUserId,
    String? reporterUserId,
    List<ChecklistItem>? checklist,
    int? attachmentsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      leadId: leadId ?? this.leadId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      assigneeUserId: assigneeUserId ?? this.assigneeUserId,
      reporterUserId: reporterUserId ?? this.reporterUserId,
      checklist: checklist ?? this.checklist,
      attachmentsCount: attachmentsCount ?? this.attachmentsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  String toString() {
    return 'TaskModel(id: $id, leadId: $leadId, title: $title, status: $status, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Checklist item model
class ChecklistItem {
  final String text;
  final bool done;

  ChecklistItem({required this.text, required this.done});

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      text: json['text'] as String? ?? '',
      done: json['done'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'done': done};
  }

  ChecklistItem copyWith({String? text, bool? done}) {
    return ChecklistItem(text: text ?? this.text, done: done ?? this.done);
  }

  @override
  String toString() {
    return 'ChecklistItem(text: $text, done: $done)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChecklistItem && other.text == text && other.done == done;
  }

  @override
  int get hashCode => text.hashCode ^ done.hashCode;
}

// Helper class for task statistics
class TaskSummary {
  final int totalTasks;
  final int todoTasks;
  final int inProgressTasks;
  final int doneTasks;
  final int overdueTasks;
  final int dueSoonTasks;
  final Map<String, int> tasksByPriority;
  final Map<String, int> tasksByStatus;
  final TaskModel? lastUpdatedTask;
  final double completionPercentage;

  TaskSummary({
    required this.totalTasks,
    required this.todoTasks,
    required this.inProgressTasks,
    required this.doneTasks,
    required this.overdueTasks,
    required this.dueSoonTasks,
    required this.tasksByPriority,
    required this.tasksByStatus,
    this.lastUpdatedTask,
    required this.completionPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'total_tasks': totalTasks,
      'todo_tasks': todoTasks,
      'in_progress_tasks': inProgressTasks,
      'done_tasks': doneTasks,
      'overdue_tasks': overdueTasks,
      'due_soon_tasks': dueSoonTasks,
      'tasks_by_priority': tasksByPriority,
      'tasks_by_status': tasksByStatus,
      'last_updated_task': lastUpdatedTask?.toJson(),
      'completion_percentage': completionPercentage,
    };
  }
}
