// lib/app/modules/tasks/controllers/task_controller.dart

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:async';
import 'dart:developer' as developer;
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../services/auth_service.dart';

class TaskController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final TaskRepository _taskRepository = TaskRepository();
  final AuthService _authService = Get.find<AuthService>();

  // Observable variables
  final RxList<TaskModel> allTasks = <TaskModel>[].obs;
  final RxMap<String, List<TaskModel>> tasksByDate =
      <String, List<TaskModel>>{}.obs;
  final RxList<DateTime> availableDates = <DateTime>[].obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString selectedFilter = 'all'.obs;

  // Debug and filtering controls
  final RxBool onlyAssignedToMe = true.obs;
  final RxString lastError = ''.obs;
  final RxInt lastFetchCount = 0.obs;

  // Animation controllers
  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  // Scroll controllers
  final ScrollController dateScrollController = ScrollController();
  final ScrollController taskScrollController = ScrollController();

  // Keys for each date section in the vertical task list (by formatted date key)
  final Map<String, GlobalKey> sectionKeys = {};

  // Guard to avoid feedback loops when we programmatically scroll
  bool _isProgrammaticScroll = false;

  // Global key to measure vertical list position for dynamic anchor
  final GlobalKey listViewKey = GlobalKey(debugLabel: 'tasks_vertical_list');

  // Debounce timer for scroll events
  Timer? _scrollDebounce;

  void _debugLog(
    String method,
    Map<String, dynamic> params, [
    dynamic response,
  ]) {
    developer.log('🎮 TaskController.$method', name: 'TaskController');
    developer.log('📥 Params: ${params.toString()}', name: 'TaskController');
    if (response != null) {
      developer.log(
        '📤 Response: ${response.toString()}',
        name: 'TaskController',
      );
    }
  }

  @override
  void onInit() {
    super.onInit();
    _initializeAnimations();
    _initializeDates();
    loadTasks();
  }

  // Convenience: upcoming/future dates including today
  List<DateTime> get futureDates {
    final today = DateTime.now();
    final t = DateTime(today.year, today.month, today.day);
    return availableDates.where((d) {
      final dd = DateTime(d.year, d.month, d.day);
      return !dd.isBefore(t);
    }).toList();
  }

  // Programmatically scroll the vertical list to bring a date section into view
  Future<void> scrollToDate(DateTime date) async {
    final params = {'date': date.toIso8601String()};
    _debugLog('scrollToDate', params);

    final key = sectionKeys[_formatDateKey(date)];
    final context = key?.currentContext;
    if (context == null) return;

    _isProgrammaticScroll = true;
    try {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.0,
      );
    } finally {
      // small delay to let scroll settle
      await Future.delayed(const Duration(milliseconds: 50));
      _isProgrammaticScroll = false;
    }
  }

  // Called by the list when the visible section changes due to user scroll
  void onVisibleDateChanged(DateTime date) {
    if (_isProgrammaticScroll) return;
    // Only update if the day changed
    final sel = selectedDate.value;
    if (sel.year == date.year &&
        sel.month == date.month &&
        sel.day == date.day) {
      return;
    }
    // Update selected date and keep the horizontal header in sync
    // Do not scroll the vertical list again (avoid feedback loop)
    selectDate(date, shouldScrollList: false);
  }

  void _handleTaskListScroll() {
    if (_isProgrammaticScroll) return;
    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(
      const Duration(milliseconds: 30),
      _evaluateVisibleSection,
    );
  }

  void _evaluateVisibleSection() {
    if (_isProgrammaticScroll) return;

    // 50% from top of the screen as the anchor line
    final listCtx = listViewKey.currentContext;
    double anchorY = 0.0;
    if (listCtx != null) {
      final size = MediaQuery.of(listCtx).size;
      anchorY = size.height * 0.5;
    }

    DateTime? firstBelowOrAtAnchor;
    DateTime? lastAboveAnchor;

    for (final d in futureDates) {
      final key = sectionKeys[_formatDateKey(d)];
      final ctx = key?.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject();
      if (box is RenderBox) {
        final offset = box.localToGlobal(Offset.zero);
        if (offset.dy >= anchorY) {
          firstBelowOrAtAnchor ??= d;
          break;
        } else {
          lastAboveAnchor = d;
        }
      }
    }

    final chosen = firstBelowOrAtAnchor ?? lastAboveAnchor;
    if (chosen != null) {
      onVisibleDateChanged(chosen);
    }
  }

  // Public: allow widgets to trigger evaluation (e.g., after build)
  void evaluateVisibleSection() => _evaluateVisibleSection();

  @override
  void onClose() {
    animationController.dispose();
    dateScrollController.dispose();
    taskScrollController.dispose();
    _scrollDebounce?.cancel();
    super.onClose();
  }

  void _initializeAnimations() {
    animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    animationController.forward();
  }

  void _initializeDates() {
    final now = DateTime.now();
    final dates = <DateTime>[];

    // Add past 7 days, today, and next 30 days
    for (int i = -7; i <= 30; i++) {
      dates.add(DateTime(now.year, now.month, now.day + i));
    }

    availableDates.value = dates;
    selectedDate.value = DateTime(now.year, now.month, now.day);

    // Prepare section keys for visible/upcoming dates
    sectionKeys.clear();
    for (final d in availableDates) {
      final key = _formatDateKey(d);
      sectionKeys[key] = GlobalKey(debugLabel: 'task_section_$key');
    }

    // Listen to vertical scroll to update header selection based on visible section
    taskScrollController.addListener(_handleTaskListScroll);
  }

  Future<void> loadTasks() async {
    final params = {
      'onlyAssignedToMe': onlyAssignedToMe.value,
      'userId': _authService.user?.id,
    };
    _debugLog('loadTasks', params);

    try {
      isLoading.value = true;
      lastError.value = '';

      final tasks = await _taskRepository.getAllTasks(
        assigneeUserId: onlyAssignedToMe.value ? _authService.user?.id : null,
        limit: 1000,
      );

      allTasks.value = tasks;
      lastFetchCount.value = tasks.length;
      _groupTasksByDate();

      _debugLog('loadTasks', params, {'taskCount': tasks.length});

      // Animate in the content
      await Future.delayed(const Duration(milliseconds: 300));
      animationController.forward();
    } catch (e) {
      lastError.value = e.toString();
      developer.log('❌ loadTasks error: $e', name: 'TaskController');
      Get.snackbar(
        'Error',
        'Failed to load tasks: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshTasks() async {
    _debugLog('refreshTasks', {});
    isRefreshing.value = true;
    await loadTasks();
    isRefreshing.value = false;
  }

  void _groupTasksByDate() {
    final grouped = <String, List<TaskModel>>{};

    for (final task in allTasks) {
      String dateKey;

      if (task.dueDate != null) {
        final dueDate = DateTime(
          task.dueDate!.year,
          task.dueDate!.month,
          task.dueDate!.day,
        );
        dateKey = _formatDateKey(dueDate);
      } else {
        // Tasks without due date go to today
        final today = DateTime.now();
        dateKey = _formatDateKey(DateTime(today.year, today.month, today.day));
      }

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(task);
    }

    // Sort tasks within each date by priority and due time
    for (final tasks in grouped.values) {
      tasks.sort((a, b) {
        // First by status (incomplete tasks first)
        if (a.isDone != b.isDone) {
          return a.isDone ? 1 : -1;
        }
        // Then by priority
        final priorityComparison = b.priorityOrder.compareTo(a.priorityOrder);
        if (priorityComparison != 0) return priorityComparison;

        // Then by due time if both have due dates
        if (a.dueDate != null && b.dueDate != null) {
          return a.dueDate!.compareTo(b.dueDate!);
        }

        return 0;
      });
    }

    tasksByDate.value = grouped;
  }

  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  List<TaskModel> getTasksForDate(DateTime date) {
    final dateKey = _formatDateKey(date);
    final tasks = tasksByDate[dateKey] ?? [];

    // Apply filters - Updated to match available statuses and priorities
    switch (selectedFilter.value) {
      case 'overdue':
        return tasks.where((task) => task.isOverdue).toList();
      case 'high_priority':
        return tasks.where((task) => task.isHighPriority).toList();
      case 'incomplete':
        return tasks.where((task) => !task.isDone).toList();
      default:
        return tasks;
    }
  }

  int getTaskCountForDate(DateTime date) {
    return getTasksForDate(date).length;
  }

  int getOverdueTaskCountForDate(DateTime date) {
    return getTasksForDate(date).where((task) => task.isOverdue).length;
  }

  void selectDate(DateTime date, {bool shouldScrollList = true}) {
    final params = {
      'date': date.toIso8601String(),
      'shouldScrollList': shouldScrollList,
    };
    _debugLog('selectDate', params);

    selectedDate.value = DateTime(date.year, date.month, date.day);

    // Scroll to show the selected date in the date header
    final index = availableDates.indexWhere(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );

    if (index != -1 && dateScrollController.hasClients) {
      // Item extent ~ 70 width + 12 right padding; left list padding = 16
      const double itemExtent = 82.0;
      const double listLeftPadding = 16.0;
      final viewport = dateScrollController.position.viewportDimension;
      double target = index * itemExtent + listLeftPadding;
      // Center the item
      target -= (viewport / 2) - (itemExtent / 2);
      // Clamp to bounds
      final max = dateScrollController.position.maxScrollExtent;
      if (target < 0) target = 0;
      if (target > max) target = max;
      dateScrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }

    // Also scroll the vertical task list to this date section (if requested)
    if (shouldScrollList) {
      scrollToDate(selectedDate.value);
    }
  }

  void changeFilter(String filter) {
    final params = {'filter': filter};
    _debugLog('changeFilter', params);
    selectedFilter.value = filter;
  }

  void setOnlyAssignedToMe(bool value) {
    final params = {'value': value};
    _debugLog('setOnlyAssignedToMe', params);
    onlyAssignedToMe.value = value;
    refreshTasks();
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    final params = {
      'taskId': task.id,
      'currentStatus': task.status,
      'currentIsDone': task.isDone,
    };
    _debugLog('toggleTaskStatus', params);

    try {
      final newStatus = task.isDone
          ? TaskModel.statusTodo
          : TaskModel.statusDone;

      _debugLog('toggleTaskStatus', {...params, 'newStatus': newStatus});

      await _taskRepository.updateTaskStatus(task.id, newStatus);

      // Update local task
      final index = allTasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        allTasks[index] = task.copyWith(
          status: newStatus,
          completedAt: newStatus == TaskModel.statusDone
              ? DateTime.now()
              : null,
        );
        _groupTasksByDate();
      }

      // Show success feedback
      Get.snackbar(
        'Success',
        task.isDone ? 'Task marked as incomplete' : 'Task completed!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      _debugLog('toggleTaskStatus', params, 'Success');
    } catch (e) {
      developer.log('❌ toggleTaskStatus error: $e', name: 'TaskController');
      Get.snackbar(
        'Error',
        'Failed to update task: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  Future<void> createTask(TaskModel task) async {
    final params = {'task': task.toJson()};
    _debugLog('createTask', params);

    try {
      final createdTask = await _taskRepository.createTask(task);
      allTasks.add(createdTask);
      _groupTasksByDate();

      _debugLog('createTask', params, createdTask.toJson());
    } catch (e) {
      developer.log('❌ createTask error: $e', name: 'TaskController');
      Get.snackbar(
        'Error',
        'Failed to create task: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      rethrow;
    }
  }

  Future<void> updateTask(int id, Map<String, dynamic> updates) async {
    final params = {'id': id, 'updates': updates};
    _debugLog('updateTask', params);

    try {
      final updatedTask = await _taskRepository.updateTask(id, updates);

      final index = allTasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        allTasks[index] = updatedTask;
        _groupTasksByDate();
      }

      _debugLog('updateTask', params, updatedTask.toJson());
    } catch (e) {
      developer.log('❌ updateTask error: $e', name: 'TaskController');
      Get.snackbar(
        'Error',
        'Failed to update task: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      rethrow;
    }
  }

  Future<void> deleteTask(int id) async {
    final params = {'id': id};
    _debugLog('deleteTask', params);

    try {
      await _taskRepository.deleteTask(id);
      allTasks.removeWhere((t) => t.id == id);
      _groupTasksByDate();

      Get.snackbar(
        'Success',
        'Task deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );

      _debugLog('deleteTask', params, 'Success');
    } catch (e) {
      developer.log('❌ deleteTask error: $e', name: 'TaskController');
      Get.snackbar(
        'Error',
        'Failed to delete task: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  String get selectedDateFormatted {
    final now = DateTime.now();
    final selected = selectedDate.value;
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    if (selected == today) {
      return 'Today';
    } else if (selected == tomorrow) {
      return 'Tomorrow';
    } else if (selected == yesterday) {
      return 'Yesterday';
    } else {
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[selected.month - 1]} ${selected.day}';
    }
  }

  Color getTaskPriorityColor(TaskModel task) {
    switch (task.priority) {
      case TaskModel.priorityLow:
        return Colors.green;
      case TaskModel.priorityMedium:
        return Colors.orange;
      case TaskModel.priorityHigh:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getRelativeDateString(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(date.year, date.month, date.day);

    final difference = selected.difference(today).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference > 1 && difference <= 7) {
      final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return weekdays[date.weekday - 1];
    } else {
      return '${date.day}';
    }
  }

  GlobalKey? sectionKeyFor(DateTime date) => sectionKeys[_formatDateKey(date)];
}
