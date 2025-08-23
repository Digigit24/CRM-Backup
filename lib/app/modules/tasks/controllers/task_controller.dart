// lib/app/modules/tasks/controllers/task_controller.dart
import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../services/auth_service.dart';

class TaskController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final TaskRepository _taskRepository = TaskRepository();
  final AuthService _authService = Get.find<AuthService>();

  // ----------------- Observable state -----------------
  final RxList<TaskModel> allTasks = <TaskModel>[].obs;
  final RxMap<String, List<TaskModel>> tasksByDate =
      <String, List<TaskModel>>{}.obs;

  final RxList<DateTime> availableDates = <DateTime>[].obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;

  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString selectedFilter = 'all'.obs;

  // Filters / debug
  final RxBool onlyAssignedToMe = true.obs;
  final RxString lastError = ''.obs;
  final RxInt lastFetchCount = 0.obs;

  // ----------------- Animation -----------------
  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  // ----------------- Scrolling -----------------
  // Horizontal date header
  final ScrollController dateScrollController = ScrollController();

  // Vertical list (per-date sections)
  final ItemScrollController itemScrollController = ItemScrollController();
  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();

  // Throttle visibility syncing
  Timer? _positionsDebounce;

  // De-dup index updates while scrolling
  int? _lastSyncedIndex;

  // ----------------- Lifecycle -----------------
  @override
  void onInit() {
    super.onInit();
    _initializeAnimations();
    _initializeDates();

    // Auto-regroup whenever task list changes
    ever<List<TaskModel>>(allTasks, (_) => _groupTasksByDate());

    // Keep header highlight synced to the visible section while scrolling
    itemPositionsListener.itemPositions.addListener(
      _onTaskListPositionsChanged,
    );

    // Initial load, then jump to today and keep header in view
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadTasks();
      _scrollHeaderToSelectedDate();
      _scrollTaskListToDate(selectedDate.value);
    });
  }

  @override
  void onClose() {
    animationController.dispose();
    dateScrollController.dispose();
    _positionsDebounce?.cancel();
    super.onClose();
  }

  // ----------------- Public helpers for UI -----------------
  List<TaskModel> getTasksForDate(DateTime date) {
    final dateKey = _formatDateKey(date);
    final tasks = tasksByDate[dateKey] ?? [];

    switch (selectedFilter.value) {
      case 'overdue':
        return tasks.where((t) => t.isOverdue).toList();
      case 'high_priority':
        return tasks.where((t) => t.isHighPriority).toList();
      case 'incomplete':
        return tasks.where((t) => !t.isDone).toList();
      default:
        return tasks;
    }
  }

  // Backward-compat alias (if some widgets still call tasksFor)
  List<TaskModel> tasksFor(DateTime date) => getTasksForDate(date);

  int getTaskCountForDate(DateTime date) => getTasksForDate(date).length;
  int getOverdueTaskCountForDate(DateTime date) =>
      getTasksForDate(date).where((t) => t.isOverdue).length;

  void changeFilter(String filter) => selectedFilter.value = filter;

  void setOnlyAssignedToMe(bool value) async {
    onlyAssignedToMe.value = value;
    await refreshTasks();
    _scrollTaskListToDate(selectedDate.value);
  }

  // Public wrapper (if header wants to trigger a scroll-to-selected)
  void scrollHeaderToSelected() => _scrollHeaderToSelectedDate();

  // ----------------- Selection & sync -----------------
  void selectDate(DateTime date, {bool shouldScrollList = true}) {
    final normalized = DateTime(date.year, date.month, date.day);
    selectedDate.value = normalized;

    // Ensure the header range includes this date
    _ensureDateInAvailableDates(normalized);

    _scrollHeaderToSelectedDate();
    if (shouldScrollList) {
      _scrollTaskListToDate(normalized);
    }
  }

  void _onTaskListPositionsChanged() {
    // Throttle a bit so we don’t spam updates during fast flings
    _positionsDebounce?.cancel();
    _positionsDebounce = Timer(const Duration(milliseconds: 24), () {
      final positions = itemPositionsListener.itemPositions.value;
      if (positions.isEmpty || availableDates.isEmpty) return;

      // Edges are in [0..1] of viewport (0 = top, 1 = bottom)
      const anchor = 0.28; // ~top third feels natural under the header

      // Prefer the item crossing the anchor line
      final crossing = positions.where(
        (p) => p.itemLeadingEdge <= anchor && p.itemTrailingEdge >= anchor,
      );

      int index;
      if (crossing.isNotEmpty) {
        // If multiple cross, take the one closest to the top
        index = crossing
            .reduce((a, b) => a.itemLeadingEdge < b.itemLeadingEdge ? a : b)
            .index;
      } else {
        // Fallback: first visible item
        final inView = positions.where((p) => p.itemTrailingEdge > 0).toList()
          ..sort((a, b) => a.itemLeadingEdge.compareTo(b.itemLeadingEdge));
        if (inView.isEmpty) return;
        index = inView.first.index;
      }

      index = index.clamp(0, availableDates.length - 1);
      if (_lastSyncedIndex == index) return; // de-dup
      _lastSyncedIndex = index;

      final dateInView = availableDates[index];
      if (!_sameDay(selectedDate.value, dateInView)) {
        selectedDate.value = dateInView;
        _scrollHeaderToSelectedDate(); // keep chip in view
      }
    });
  }

  // ----------------- Scrolling helpers -----------------
  void _scrollTaskListToDate(DateTime date) {
    if (availableDates.isEmpty) return;
    final idx = _indexOfDate(date);
    if (idx < 0) return;

    if (itemScrollController.isAttached) {
      itemScrollController.scrollTo(
        index: idx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        alignment: 0, // top-align section
      );
    }
  }

  void _scrollHeaderToSelectedDate() {
    if (!dateScrollController.hasClients || availableDates.isEmpty) return;

    final idx = _indexOfDate(selectedDate.value);
    if (idx < 0) return;

    // Match DateHeaderWidget sizing
    const chipWidth = 64.0;
    const gap = 12.0;
    const sidePadding = 20.0;

    final target = (idx * (chipWidth + gap)) + sidePadding;
    final max = dateScrollController.position.maxScrollExtent;
    final clamped = target.clamp(0.0, max);

    dateScrollController.animateTo(
      clamped,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  // ----------------- Load & grouping -----------------
  Future<void> loadTasks() async {
    try {
      isLoading.value = true;
      lastError.value = '';

      final tasks = await _taskRepository.getAllTasks(
        assigneeUserId: onlyAssignedToMe.value ? _authService.user?.id : null,
        limit: 1000,
      );

      allTasks.value = tasks;
      lastFetchCount.value = tasks.length;

      // Nice fade-in on first paint
      await Future.delayed(const Duration(milliseconds: 150));
      if (!animationController.isCompleted) animationController.forward();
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
    isRefreshing.value = true;
    await loadTasks();
    isRefreshing.value = false;
  }

  void _groupTasksByDate() {
    final grouped = <String, List<TaskModel>>{};

    for (final task in allTasks) {
      final date = task.dueDate != null
          ? DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day)
          : _today();
      final key = _formatDateKey(date);

      _ensureDateInAvailableDates(date); // header coverage

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(task);
    }

    // Sort within each date (incomplete → priority → time)
    for (final list in grouped.values) {
      list.sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        final prio = b.priorityOrder.compareTo(a.priorityOrder);
        if (prio != 0) return prio;
        if (a.dueDate != null && b.dueDate != null) {
          return a.dueDate!.compareTo(b.dueDate!);
        }
        return 0;
      });
    }

    tasksByDate.assignAll(grouped); // trigger GetX listeners
  }

  // ----------------- CRUD (Optimistic) -----------------
  /// Create a task optimistically: insert local placeholder, then reconcile.
  Future<void> createTask(TaskModel draft) async {
    final due = draft.dueDate != null
        ? DateTime(
            draft.dueDate!.year,
            draft.dueDate!.month,
            draft.dueDate!.day,
          )
        : _today();

    // Temporary negative id to avoid collisions
    final tempId = -DateTime.now().millisecondsSinceEpoch;

    final optimistic = draft.copyWith(
      id: tempId,
      status: draft.status ?? TaskModel.statusTodo,
      completedAt: null,
    );

    // 1) Local insert (instant UI)
    allTasks.add(optimistic);
    _ensureDateInAvailableDates(due);
    selectDate(due, shouldScrollList: false);

    try {
      // 2) Server create
      final created = await _taskRepository.createTask(draft);

      // 3) Replace temp with server record
      final idx = allTasks.indexWhere((t) => t.id == tempId);
      if (idx != -1) {
        allTasks[idx] = created;
      } else {
        allTasks.add(created);
      }

      // Keep selection aligned to created date
      final d = created.dueDate != null
          ? DateTime(
              created.dueDate!.year,
              created.dueDate!.month,
              created.dueDate!.day,
            )
          : _today();
      selectDate(d, shouldScrollList: false);
    } catch (e) {
      // Roll back optimistic insert
      allTasks.removeWhere((t) => t.id == tempId);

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

  /// Toggle status optimistically: flip locally, then commit; revert on error.
  Future<void> toggleTaskStatus(TaskModel task) async {
    final idx = allTasks.indexWhere((t) => t.id == task.id);
    if (idx == -1) return;

    final wasDone = task.isDone;
    final optimistic = task.copyWith(
      status: wasDone ? TaskModel.statusTodo : TaskModel.statusDone,
      completedAt: wasDone ? null : DateTime.now(),
    );

    // Local optimistic flip
    allTasks[idx] = optimistic;

    try {
      await _taskRepository.updateTaskStatus(task.id, optimistic.status!);
      // If backend also mutates fields, optionally re-fetch or merge here.
    } catch (e) {
      // Revert
      allTasks[idx] = task;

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

  /// Server-first (can be made optimistic if you want).
  Future<void> updateTask(int id, Map<String, dynamic> updates) async {
    try {
      final updated = await _taskRepository.updateTask(id, updates);
      final idx = allTasks.indexWhere((t) => t.id == id);
      if (idx != -1) {
        allTasks[idx] = updated;
      }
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
    // Optimistic deletion
    final idx = allTasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final backup = allTasks[idx];
    allTasks.removeAt(idx);

    try {
      await _taskRepository.deleteTask(id);
      Get.snackbar(
        'Success',
        'Task deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );
    } catch (e) {
      // Revert on failure
      allTasks.insert(idx, backup);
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

  // ----------------- Dates & formatting -----------------
  void _initializeDates() {
    final today = _today();
    final dates = <DateTime>[];

    // Past 7 .. next 30
    for (int i = -7; i <= 30; i++) {
      dates.add(DateTime(today.year, today.month, today.day + i));
    }
    dates.sort();
    availableDates.value = dates;
    selectedDate.value = today;
  }

  void _ensureDateInAvailableDates(DateTime date) {
    final exists = availableDates.any((d) => _sameDay(d, date));
    if (!exists) {
      availableDates.add(date);
      availableDates.sort();
    }
  }

  String _formatDateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _indexOfDate(DateTime date) {
    for (int i = 0; i < availableDates.length; i++) {
      if (_sameDay(availableDates[i], date)) return i;
    }
    return -1;
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // ----------------- UI niceties -----------------
  String get selectedDateFormatted {
    final today = _today();
    final selected = selectedDate.value;
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    if (_sameDay(selected, today)) return 'Today';
    if (_sameDay(selected, tomorrow)) return 'Tomorrow';
    if (_sameDay(selected, yesterday)) return 'Yesterday';

    const months = [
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
    final today = _today();
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 1 && diff <= 7) {
      const wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return wd[d.weekday - 1];
    }
    return '${d.day}';
  }

  // ----------------- Animations -----------------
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

  // ----------------- Logging -----------------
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
}
