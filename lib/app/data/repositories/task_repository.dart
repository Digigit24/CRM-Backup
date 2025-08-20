// lib/app/data/repositories/task_repository.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crm/app/data/models/task_model.dart';
import 'dart:developer' as developer;

class TaskRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  void _debugLog(
    String method,
    Map<String, dynamic> params, [
    dynamic response,
  ]) {
    developer.log('🔧 TaskRepository.$method', name: 'TaskRepository');
    developer.log('📥 Params: ${params.toString()}', name: 'TaskRepository');
    if (response != null) {
      developer.log(
        '📤 Response: ${response.toString()}',
        name: 'TaskRepository',
      );
    }
  }

  // Get all tasks for a specific lead with proper ordering
  Future<List<TaskModel>> getTasksByLeadId(
    int leadId, {
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {'leadId': leadId, 'offset': offset, 'limit': limit};
    _debugLog('getTasksByLeadId', params);

    try {
      final response = await _supabase
          .from('tasks')
          .select('*')
          .eq('lead_id', leadId)
          .order('status', ascending: true)
          .order('priority', ascending: false)
          .order('due_date', ascending: true, nullsFirst: false)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksByLeadId', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksByLeadId error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks for lead $leadId: $e');
    }
  }

  // Get all tasks with optional filters
  Future<List<TaskModel>> getAllTasks({
    String? status,
    String? priority,
    String? assigneeUserId,
    String? reporterUserId,
    DateTime? dueDateStart,
    DateTime? dueDateEnd,
    List<String>? priorities,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'status': status,
      'priority': priority,
      'assigneeUserId': assigneeUserId,
      'reporterUserId': reporterUserId,
      'dueDateStart': dueDateStart?.toIso8601String(),
      'dueDateEnd': dueDateEnd?.toIso8601String(),
      'priorities': priorities,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getAllTasks', params);

    try {
      var query = _supabase.from('tasks').select('*');

      // Apply filters
      if (status != null) {
        query = query.eq('status', status);
      }

      if (priority != null) {
        query = query.eq('priority', priority);
      }

      if (priorities != null && priorities.isNotEmpty) {
        query = query.inFilter('priority', priorities);
      }

      if (assigneeUserId != null) {
        query = query.eq('assignee_user_id', assigneeUserId);
      }

      if (reporterUserId != null) {
        query = query.eq('reporter_user_id', reporterUserId);
      }

      if (dueDateStart != null) {
        query = query.gte('due_date', dueDateStart.toIso8601String());
      }

      if (dueDateEnd != null) {
        query = query.lte('due_date', dueDateEnd.toIso8601String());
      }

      // Apply ordering and pagination
      final response = await query
          .order('status', ascending: true)
          .order('priority', ascending: false)
          .order('due_date', ascending: true, nullsFirst: false)
          .range(offset, offset + limit - 1);

      _debugLog('getAllTasks', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getAllTasks error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks: $e');
    }
  }

  // Get a specific task by ID
  Future<TaskModel?> getTaskById(int id) async {
    final params = {'id': id};
    _debugLog('getTaskById', params);

    try {
      final response = await _supabase
          .from('tasks')
          .select('*')
          .eq('id', id)
          .maybeSingle();

      _debugLog('getTaskById', params, response);

      if (response == null) return null;

      return TaskModel.fromJson(response);
    } catch (e) {
      developer.log('❌ getTaskById error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch task $id: $e');
    }
  }

  // Create a new task
  Future<TaskModel> createTask(TaskModel task) async {
    final insertData = task.toInsertJson();
    _debugLog('createTask', {'task': insertData});

    try {
      final response = await _supabase
          .from('tasks')
          .insert(insertData)
          .select()
          .single();

      _debugLog('createTask', {'task': insertData}, response);

      return TaskModel.fromJson(response);
    } catch (e) {
      developer.log('❌ createTask error: $e', name: 'TaskRepository');
      throw Exception('Failed to create task: $e');
    }
  }

  // Create a simple task with minimal required fields
  Future<TaskModel> createSimpleTask({
    required int leadId,
    required String title,
    String? description,
    String status = TaskModel.statusTodo,
    String priority = TaskModel.priorityMedium,
    DateTime? dueDate,
    String? assigneeUserId,
    String? reporterUserId,
    List<ChecklistItem>? checklist,
  }) async {
    final params = {
      'leadId': leadId,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'dueDate': dueDate?.toIso8601String(),
      'assigneeUserId': assigneeUserId,
      'reporterUserId': reporterUserId,
    };
    _debugLog('createSimpleTask', params);

    final task = TaskModel(
      id: 0, // Will be set by database
      leadId: leadId,
      title: title,
      description: description,
      status: status,
      priority: priority,
      dueDate: dueDate,
      assigneeUserId: assigneeUserId,
      reporterUserId: reporterUserId,
      checklist: checklist,
      attachmentsCount: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return createTask(task);
  }

  // Update an existing task
  Future<TaskModel> updateTask(int id, Map<String, dynamic> updates) async {
    final params = {'id': id, 'updates': updates};
    _debugLog('updateTask', params);

    try {
      // Add updated_at timestamp
      final updateData = Map<String, dynamic>.from(updates);
      updateData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('tasks')
          .update(updateData)
          .eq('id', id)
          .select()
          .single();

      _debugLog('updateTask', params, response);

      return TaskModel.fromJson(response);
    } catch (e) {
      developer.log('❌ updateTask error: $e', name: 'TaskRepository');
      throw Exception('Failed to update task $id: $e');
    }
  }

  // Update task status
  Future<TaskModel> updateTaskStatus(int id, String status) async {
    final params = {'id': id, 'status': status};
    _debugLog('updateTaskStatus', params);

    final updates = <String, dynamic>{'status': status};

    // If marking as done, set completed_at timestamp
    if (status == TaskModel.statusDone) {
      updates['completed_at'] = DateTime.now().toIso8601String();
    } else if (status != TaskModel.statusDone) {
      // If changing from done to another status, clear completed_at
      updates['completed_at'] = null;
    }

    return updateTask(id, updates);
  }

  // Update task priority
  Future<TaskModel> updateTaskPriority(int id, String priority) async {
    final params = {'id': id, 'priority': priority};
    _debugLog('updateTaskPriority', params);

    return updateTask(id, {'priority': priority});
  }

  // Update task assignee
  Future<TaskModel> updateTaskAssignee(int id, String? assigneeUserId) async {
    final params = {'id': id, 'assigneeUserId': assigneeUserId};
    _debugLog('updateTaskAssignee', params);

    return updateTask(id, {'assignee_user_id': assigneeUserId});
  }

  // Update task due date
  Future<TaskModel> updateTaskDueDate(int id, DateTime? dueDate) async {
    final params = {'id': id, 'dueDate': dueDate?.toIso8601String()};
    _debugLog('updateTaskDueDate', params);

    return updateTask(id, {'due_date': dueDate?.toIso8601String()});
  }

  // Update task checklist
  Future<TaskModel> updateTaskChecklist(
    int id,
    List<ChecklistItem> checklist,
  ) async {
    final params = {
      'id': id,
      'checklist': checklist.map((e) => e.toJson()).toList(),
    };
    _debugLog('updateTaskChecklist', params);

    return updateTask(id, {
      'checklist': checklist.map((item) => item.toJson()).toList(),
    });
  }

  // Add checklist item
  Future<TaskModel> addChecklistItem(
    int id,
    String text, {
    bool done = false,
  }) async {
    final params = {'id': id, 'text': text, 'done': done};
    _debugLog('addChecklistItem', params);

    try {
      final task = await getTaskById(id);
      if (task == null) throw Exception('Task not found');

      final currentChecklist = task.checklist ?? [];
      final newChecklist = [
        ...currentChecklist,
        ChecklistItem(text: text, done: done),
      ];

      return updateTaskChecklist(id, newChecklist);
    } catch (e) {
      developer.log('❌ addChecklistItem error: $e', name: 'TaskRepository');
      throw Exception('Failed to add checklist item: $e');
    }
  }

  // Update checklist item
  Future<TaskModel> updateChecklistItem(
    int id,
    int itemIndex,
    ChecklistItem updatedItem,
  ) async {
    final params = {
      'id': id,
      'itemIndex': itemIndex,
      'updatedItem': updatedItem.toJson(),
    };
    _debugLog('updateChecklistItem', params);

    try {
      final task = await getTaskById(id);
      if (task == null) throw Exception('Task not found');

      final currentChecklist = task.checklist ?? [];
      if (itemIndex < 0 || itemIndex >= currentChecklist.length) {
        throw Exception('Invalid checklist item index');
      }

      final newChecklist = [...currentChecklist];
      newChecklist[itemIndex] = updatedItem;

      return updateTaskChecklist(id, newChecklist);
    } catch (e) {
      developer.log('❌ updateChecklistItem error: $e', name: 'TaskRepository');
      throw Exception('Failed to update checklist item: $e');
    }
  }

  // Remove checklist item
  Future<TaskModel> removeChecklistItem(int id, int itemIndex) async {
    final params = {'id': id, 'itemIndex': itemIndex};
    _debugLog('removeChecklistItem', params);

    try {
      final task = await getTaskById(id);
      if (task == null) throw Exception('Task not found');

      final currentChecklist = task.checklist ?? [];
      if (itemIndex < 0 || itemIndex >= currentChecklist.length) {
        throw Exception('Invalid checklist item index');
      }

      final newChecklist = [...currentChecklist];
      newChecklist.removeAt(itemIndex);

      return updateTaskChecklist(id, newChecklist);
    } catch (e) {
      developer.log('❌ removeChecklistItem error: $e', name: 'TaskRepository');
      throw Exception('Failed to remove checklist item: $e');
    }
  }

  // Update attachments count
  Future<TaskModel> updateAttachmentsCount(int id, int count) async {
    final params = {'id': id, 'count': count};
    _debugLog('updateAttachmentsCount', params);

    return updateTask(id, {'attachments_count': count});
  }

  // Upsert task (insert or update on conflict)
  Future<TaskModel> upsertTask(TaskModel task) async {
    final data = task.toJson();
    final params = {'task': data};
    _debugLog('upsertTask', params);

    try {
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('tasks')
          .upsert(data)
          .select()
          .single();

      _debugLog('upsertTask', params, response);

      return TaskModel.fromJson(response);
    } catch (e) {
      developer.log('❌ upsertTask error: $e', name: 'TaskRepository');
      throw Exception('Failed to upsert task: $e');
    }
  }

  // Delete a task
  Future<void> deleteTask(int id) async {
    final params = {'id': id};
    _debugLog('deleteTask', params);

    try {
      await _supabase.from('tasks').delete().eq('id', id);

      _debugLog('deleteTask', params, 'Success');
    } catch (e) {
      developer.log('❌ deleteTask error: $e', name: 'TaskRepository');
      throw Exception('Failed to delete task $id: $e');
    }
  }

  // Get tasks by status
  Future<List<TaskModel>> getTasksByStatus(
    String status, {
    int? leadId,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'status': status,
      'leadId': leadId,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getTasksByStatus', params);

    try {
      var query = _supabase.from('tasks').select('*').eq('status', status);

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      final response = await query
          .order('priority', ascending: false)
          .order('due_date', ascending: true, nullsFirst: false)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksByStatus', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksByStatus error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks by status: $e');
    }
  }

  // Get tasks by priority
  Future<List<TaskModel>> getTasksByPriority(
    String priority, {
    int? leadId,
    String? status,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'priority': priority,
      'leadId': leadId,
      'status': status,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getTasksByPriority', params);

    try {
      var query = _supabase.from('tasks').select('*').eq('priority', priority);

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('due_date', ascending: true, nullsFirst: false)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksByPriority', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksByPriority error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks by priority: $e');
    }
  }

  // Get tasks assigned to a user
  Future<List<TaskModel>> getTasksByAssignee(
    String assigneeUserId, {
    String? status,
    String? priority,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'assigneeUserId': assigneeUserId,
      'status': status,
      'priority': priority,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getTasksByAssignee', params);

    try {
      var query = _supabase
          .from('tasks')
          .select('*')
          .eq('assignee_user_id', assigneeUserId);

      if (status != null) {
        query = query.eq('status', status);
      }

      if (priority != null) {
        query = query.eq('priority', priority);
      }

      final response = await query
          .order('status', ascending: true)
          .order('priority', ascending: false)
          .order('due_date', ascending: true, nullsFirst: false)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksByAssignee', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksByAssignee error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks by assignee: $e');
    }
  }

  // Get tasks reported by a user
  Future<List<TaskModel>> getTasksByReporter(
    String reporterUserId, {
    String? status,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'reporterUserId': reporterUserId,
      'status': status,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getTasksByReporter', params);

    try {
      var query = _supabase
          .from('tasks')
          .select('*')
          .eq('reporter_user_id', reporterUserId);

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksByReporter', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksByReporter error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks by reporter: $e');
    }
  }

  // Get overdue tasks
  Future<List<TaskModel>> getOverdueTasks({
    int? leadId,
    String? assigneeUserId,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'leadId': leadId,
      'assigneeUserId': assigneeUserId,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getOverdueTasks', params);

    try {
      var query = _supabase
          .from('tasks')
          .select('*')
          .neq('status', TaskModel.statusDone)
          .not('due_date', 'is', null)
          .lt('due_date', DateTime.now().toIso8601String());

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (assigneeUserId != null) {
        query = query.eq('assignee_user_id', assigneeUserId);
      }

      final response = await query
          .order('due_date', ascending: true)
          .range(offset, offset + limit - 1);

      _debugLog('getOverdueTasks', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getOverdueTasks error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch overdue tasks: $e');
    }
  }

  // Get tasks due soon (within next 24 hours)
  Future<List<TaskModel>> getTasksDueSoon({
    int? leadId,
    String? assigneeUserId,
    int hoursAhead = 24,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'leadId': leadId,
      'assigneeUserId': assigneeUserId,
      'hoursAhead': hoursAhead,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getTasksDueSoon', params);

    try {
      final now = DateTime.now();
      final futureTime = now.add(Duration(hours: hoursAhead));

      var query = _supabase
          .from('tasks')
          .select('*')
          .neq('status', TaskModel.statusDone)
          .not('due_date', 'is', null)
          .gte('due_date', now.toIso8601String())
          .lte('due_date', futureTime.toIso8601String());

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (assigneeUserId != null) {
        query = query.eq('assignee_user_id', assigneeUserId);
      }

      final response = await query
          .order('due_date', ascending: true)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksDueSoon', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksDueSoon error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks due soon: $e');
    }
  }

  // Get tasks by date range
  Future<List<TaskModel>> getTasksByDateRange(
    DateTime startDate,
    DateTime endDate, {
    int? leadId,
    String? status,
    String? assigneeUserId,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'leadId': leadId,
      'status': status,
      'assigneeUserId': assigneeUserId,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('getTasksByDateRange', params);

    try {
      var query = _supabase
          .from('tasks')
          .select('*')
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (status != null) {
        query = query.eq('status', status);
      }

      if (assigneeUserId != null) {
        query = query.eq('assignee_user_id', assigneeUserId);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      _debugLog('getTasksByDateRange', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ getTasksByDateRange error: $e', name: 'TaskRepository');
      throw Exception('Failed to fetch tasks by date range: $e');
    }
  }

  // Search tasks by title or description
  Future<List<TaskModel>> searchTasks(
    String searchTerm, {
    int? leadId,
    String? status,
    String? assigneeUserId,
    int offset = 0,
    int limit = 50,
  }) async {
    final params = {
      'searchTerm': searchTerm,
      'leadId': leadId,
      'status': status,
      'assigneeUserId': assigneeUserId,
      'offset': offset,
      'limit': limit,
    };
    _debugLog('searchTasks', params);

    try {
      var query = _supabase
          .from('tasks')
          .select('*')
          .or('title.ilike.%$searchTerm%,description.ilike.%$searchTerm%');

      if (leadId != null) {
        query = query.eq('lead_id', leadId);
      }

      if (status != null) {
        query = query.eq('status', status);
      }

      if (assigneeUserId != null) {
        query = query.eq('assignee_user_id', assigneeUserId);
      }

      final response = await query
          .order('updated_at', ascending: false)
          .range(offset, offset + limit - 1);

      _debugLog('searchTasks', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ searchTasks error: $e', name: 'TaskRepository');
      throw Exception('Failed to search tasks: $e');
    }
  }

  // Get task summary for a lead
  Future<TaskSummary> getTaskSummaryByLeadId(int leadId) async {
    final params = {'leadId': leadId};
    _debugLog('getTaskSummaryByLeadId', params);

    try {
      final tasks = await getTasksByLeadId(leadId, limit: 1000);

      int todoTasks = 0;
      int inProgressTasks = 0;
      int doneTasks = 0;
      int overdueTasks = 0;
      int dueSoonTasks = 0;

      final tasksByPriority = <String, int>{};
      final tasksByStatus = <String, int>{};

      for (final task in tasks) {
        // Count by status
        switch (task.status) {
          case TaskModel.statusTodo:
            todoTasks++;
            break;
          case TaskModel.statusInProgress:
            inProgressTasks++;
            break;
          case TaskModel.statusDone:
            doneTasks++;
            break;
        }

        // Count overdue and due soon
        if (task.isOverdue) overdueTasks++;
        if (task.isDueSoon) dueSoonTasks++;

        // Count by priority
        tasksByPriority[task.priority] =
            (tasksByPriority[task.priority] ?? 0) + 1;

        // Count by status
        tasksByStatus[task.status] = (tasksByStatus[task.status] ?? 0) + 1;
      }

      final lastUpdatedTask = tasks.isNotEmpty
          ? tasks.reduce((a, b) => a.updatedAt.isAfter(b.updatedAt) ? a : b)
          : null;

      final completionPercentage = tasks.isNotEmpty
          ? (doneTasks / tasks.length) * 100
          : 0.0;

      final summary = TaskSummary(
        totalTasks: tasks.length,
        todoTasks: todoTasks,
        inProgressTasks: inProgressTasks,
        doneTasks: doneTasks,
        overdueTasks: overdueTasks,
        dueSoonTasks: dueSoonTasks,
        tasksByPriority: tasksByPriority,
        tasksByStatus: tasksByStatus,
        lastUpdatedTask: lastUpdatedTask,
        completionPercentage: completionPercentage,
      );

      _debugLog('getTaskSummaryByLeadId', params, summary.toJson());

      return summary;
    } catch (e) {
      developer.log(
        '❌ getTaskSummaryByLeadId error: $e',
        name: 'TaskRepository',
      );
      throw Exception('Failed to get task summary for lead $leadId: $e');
    }
  }

  // Bulk create tasks
  Future<List<TaskModel>> createBulkTasks(List<TaskModel> tasks) async {
    final insertData = tasks.map((t) => t.toInsertJson()).toList();
    final params = {'tasks': insertData};
    _debugLog('createBulkTasks', params);

    try {
      final response = await _supabase
          .from('tasks')
          .insert(insertData)
          .select();

      _debugLog('createBulkTasks', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ createBulkTasks error: $e', name: 'TaskRepository');
      throw Exception('Failed to create bulk tasks: $e');
    }
  }

  // Bulk update task status
  Future<List<TaskModel>> bulkUpdateTaskStatus(
    List<int> taskIds,
    String status,
  ) async {
    final params = {'taskIds': taskIds, 'status': status};
    _debugLog('bulkUpdateTaskStatus', params);

    try {
      final updates = <String, dynamic>{'status': status};

      // If marking as done, set completed_at timestamp
      if (status == TaskModel.statusDone) {
        updates['completed_at'] = DateTime.now().toIso8601String();
      } else if (status != TaskModel.statusDone) {
        updates['completed_at'] = null;
      }

      updates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('tasks')
          .update(updates)
          .inFilter('id', taskIds)
          .select();

      _debugLog('bulkUpdateTaskStatus', params, response);

      return (response as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();
    } catch (e) {
      developer.log('❌ bulkUpdateTaskStatus error: $e', name: 'TaskRepository');
      throw Exception('Failed to bulk update task status: $e');
    }
  }

  // Subscribe to real-time changes
  RealtimeChannel subscribeToTasks({
    required Function(TaskModel) onInsert,
    required Function(TaskModel) onUpdate,
    required Function(int) onDelete,
  }) {
    _debugLog('subscribeToTasks', {'subscription': 'starting'});

    return _supabase
        .channel('tasks-feed')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'tasks',
          callback: (payload) {
            developer.log(
              '🔔 Task inserted: ${payload.newRecord}',
              name: 'TaskRepository',
            );
            final task = TaskModel.fromJson(payload.newRecord);
            onInsert(task);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'tasks',
          callback: (payload) {
            developer.log(
              '🔔 Task updated: ${payload.newRecord}',
              name: 'TaskRepository',
            );
            final task = TaskModel.fromJson(payload.newRecord);
            onUpdate(task);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'tasks',
          callback: (payload) {
            developer.log(
              '🔔 Task deleted: ${payload.oldRecord}',
              name: 'TaskRepository',
            );
            final id = payload.oldRecord['id'] as int;
            onDelete(id);
          },
        )
        .subscribe();
  }
}
