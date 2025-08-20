// lib/app/modules/kanban/controllers/kanban_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lead_model.dart';
import '../../../data/models/lead_status_model.dart';
import '../../../data/repositories/lead_repository.dart';
import '../../../data/repositories/lead_status_repository.dart';

/// Payload used while dragging a card for accurate source info.
class DragPayload {
  final LeadModel lead;
  final int fromStatusId;
  final int fromIndex;
  DragPayload({
    required this.lead,
    required this.fromStatusId,
    required this.fromIndex,
  });
}

class KanbanController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final LeadRepository _leadRepository = LeadRepository();
  final LeadStatusRepository _statusRepository = LeadStatusRepository();

  // ====== TUNABLE CONSTANTS (keep in sync with your view) ======
  static const double columnWidth = 280; // width of each column
  static const double columnGap = 14; // gap between columns (your view uses 14)
  static const double boardHorizontalPadding =
      12; // outer horizontal padding (your view uses 12)

  // Auto-scroll step-by-column with pause
  static const double edgeThreshold =
      48; // px from screen edge to trigger step (smaller = less sensitive)
  static const Duration stepAnimDuration = Duration(milliseconds: 280);
  static const Duration stepPauseDuration = Duration(milliseconds: 240);
  // =============================================================

  // Observable data
  final RxList<LeadStatusModel> statuses = <LeadStatusModel>[].obs;
  final RxMap<int, List<LeadModel>> kanbanBoard = <int, List<LeadModel>>{}.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString searchQuery = ''.obs;
  final RxList<LeadModel> searchResults = <LeadModel>[].obs;
  final RxBool isSearching = false.obs;

  // Drag mode state
  final RxBool isDragMode = false.obs;
  void startDragMode() => isDragMode.value = true;
  void endDragMode() {
    isDragMode.value = false;
    clearPreview();
    _isStepScrolling = false;
  }

  // Reorder preview state (visual placeholder while dragging)
  final RxnInt previewStatusId = RxnInt();
  final RxInt previewIndex = (-1).obs;

  void setPreview(int statusId, int index) {
    previewStatusId.value = statusId;
    previewIndex.value = index;
  }

  void clearPreview() {
    previewStatusId.value = null;
    previewIndex.value = -1;
  }

  void clearPreviewIf(int statusId, int index) {
    if (previewStatusId.value == statusId && previewIndex.value == index) {
      clearPreview();
    }
  }

  // Horizontal board scroll controller (used for auto-scroll while dragging)
  final ScrollController boardScrollController = ScrollController();

  // Step-scrolling guard
  bool _isStepScrolling = false;
  DateTime _lastStepAt = DateTime.fromMillisecondsSinceEpoch(0);

  // Animation controllers
  late AnimationController cardAnimationController;
  late Animation<double> cardSlideAnimation;
  late Animation<double> cardFadeAnimation;

  // UI state
  final RxBool showSearch = false.obs;
  final RxString selectedFilter = 'all'.obs;
  final RxList<String> teamMembers = <String>[].obs;

  // Statistics
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAnimations();
    _initializeKanbanBoard();
    loadTeamMembers();
    loadStatistics();
  }

  @override
  void onReady() {
    super.onReady();
    cardAnimationController.forward();
  }

  @override
  void onClose() {
    cardAnimationController.dispose();
    boardScrollController.dispose();
    super.onClose();
  }

  void _initializeAnimations() {
    cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    cardSlideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: cardAnimationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutQuart),
      ),
    );

    cardFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: cardAnimationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  Future<void> _initializeKanbanBoard() async {
    // Load statuses first, then initialize the map keys, then load data
    try {
      isLoading.value = true;
      final s = await _statusRepository.getActiveLeadStatuses();
      statuses.assignAll(s);
      // Ensure consistent order by 'orderIndex'
      statuses.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      for (final st in statuses) {
        kanbanBoard[st.id] = <LeadModel>[];
      }
      await loadKanbanData();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadKanbanData() async {
    try {
      isLoading.value = true;
      final allLeads = await _leadRepository.getAllLeads();

      // Clear existing data
      for (final status in statuses) {
        kanbanBoard[status.id] = <LeadModel>[];
      }

      // Group leads by status
      for (final lead in allLeads) {
        if (kanbanBoard.containsKey(lead.statusId)) {
          kanbanBoard[lead.statusId]!.add(lead);
        }
      }

      kanbanBoard.refresh();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load kanban data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
        icon: const Icon(Icons.error_outline, color: Colors.red),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshKanbanData() async {
    try {
      isRefreshing.value = true;
      await loadKanbanData();
      await loadStatistics();
      Get.snackbar(
        'Refreshed',
        'Kanban board updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
        icon: const Icon(Icons.refresh, color: Colors.green),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to refresh data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Finalize move/reorder on drop.
  Future<void> handleDrop(
    DragPayload payload,
    int targetStatusId,
    int insertIndex,
  ) async {
    try {
      // If dropping within the same column, do nothing (no reordering during drag mode)
      if (payload.fromStatusId == targetStatusId) {
        clearPreview();
        endDragMode();
        return;
      }
      final sourceList = List<LeadModel>.from(
        kanbanBoard[payload.fromStatusId] ?? [],
      );
      final oldIndex = sourceList.indexWhere((l) => l.id == payload.lead.id);
      if (oldIndex == -1) return;

      final lead = sourceList.removeAt(oldIndex);

      final targetList = List<LeadModel>.from(
        kanbanBoard[targetStatusId] ?? [],
      );
      int clampedIndex = insertIndex < 0
          ? 0
          : (insertIndex > targetList.length ? targetList.length : insertIndex);

      // No reordering within same column; only insert into a different column

      final updatedLead = LeadModel(
        id: lead.id,
        name: lead.name,
        phone: lead.phone,
        email: lead.email,
        company: lead.company,
        title: lead.title,
        statusId: targetStatusId,
        priority: lead.priority,
        valueAmount: lead.valueAmount,
        valueCurrency: lead.valueCurrency,
        source: lead.source,
        ownerUserId: lead.ownerUserId,
        lastContactedAt: lead.lastContactedAt,
        nextFollowUpAt: lead.nextFollowUpAt,
        notes: lead.notes,
        city: lead.city,
        state: lead.state,
        country: lead.country,
        postalCode: lead.postalCode,
        createdAt: lead.createdAt,
        updatedAt: DateTime.now(),
      );
      targetList.insert(clampedIndex, updatedLead);

      kanbanBoard[payload.fromStatusId] = sourceList;
      kanbanBoard[targetStatusId] = targetList;
      kanbanBoard.refresh();

      if (payload.fromStatusId != targetStatusId) {
        await _leadRepository.updateLead(lead.id, {
          'status_id': targetStatusId,
        });
        await loadStatistics();
      }
    } catch (e) {
      await loadKanbanData();
      Get.snackbar(
        'Error',
        'Failed to move/reorder: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
        icon: const Icon(Icons.error_outline, color: Colors.red),
      );
    } finally {
      clearPreview();
      endDragMode();
    }
  }

  // Existing method kept if used elsewhere
  Future<void> moveLeadToStatus(LeadModel lead, int newStatusId) async {
    if (lead.statusId == newStatusId) return;

    try {
      final oldStatusId = lead.statusId;
      final updatedLead = LeadModel(
        id: lead.id,
        name: lead.name,
        phone: lead.phone,
        email: lead.email,
        company: lead.company,
        title: lead.title,
        statusId: newStatusId,
        priority: lead.priority,
        valueAmount: lead.valueAmount,
        valueCurrency: lead.valueCurrency,
        source: lead.source,
        ownerUserId: lead.ownerUserId,
        lastContactedAt: lead.lastContactedAt,
        nextFollowUpAt: lead.nextFollowUpAt,
        notes: lead.notes,
        city: lead.city,
        state: lead.state,
        country: lead.country,
        postalCode: lead.postalCode,
        createdAt: lead.createdAt,
        updatedAt: DateTime.now(),
      );

      kanbanBoard[oldStatusId]?.remove(lead);
      kanbanBoard[newStatusId]?.add(updatedLead);
      kanbanBoard.refresh();

      await _leadRepository.updateLead(lead.id, {'status_id': newStatusId});
      await loadStatistics();

      final statusName =
          statuses.firstWhereOrNull((s) => s.id == newStatusId)?.name ??
          newStatusId.toString();
      Get.snackbar(
        'Lead Updated',
        '${lead.name} moved to $statusName',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withOpacity(0.1),
        colorText: Colors.blue,
        icon: const Icon(Icons.swap_horiz, color: Colors.blue),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      await loadKanbanData();
      Get.snackbar(
        'Error',
        'Failed to update lead status: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
        icon: const Icon(Icons.error_outline, color: Colors.red),
      );
    }
  }

  // ====== STEP-BY-COLUMN AUTO SCROLL WHILE DRAGGING ======
  void handleDragUpdate(Offset globalPosition, BuildContext context) {
    if (!boardScrollController.hasClients) return;

    final width = MediaQuery.of(context).size.width;

    if (globalPosition.dx >= width - edgeThreshold) {
      _stepScroll(direction: 1);
    } else if (globalPosition.dx <= edgeThreshold) {
      _stepScroll(direction: -1);
    }
  }

  Future<void> _stepScroll({required int direction}) async {
    if (!boardScrollController.hasClients) return;
    if (_isStepScrolling) return;

    final now = DateTime.now();
    if (now.difference(_lastStepAt) < stepPauseDuration) return;

    final pos = boardScrollController.position;
    final double step = columnWidth + columnGap;

    final double current = pos.pixels;
    final double base = (current - boardHorizontalPadding).clamp(
      0.0,
      pos.maxScrollExtent,
    );

    final double idx = base / step;
    int nextIndex;
    if (direction > 0) {
      nextIndex = idx.floor() + 1; // right
    } else {
      nextIndex = idx.ceil() - 1; // left
    }

    double target = boardHorizontalPadding + nextIndex * step;
    target = target.clamp(0.0, pos.maxScrollExtent);

    if ((target - current).abs() < 1.0) {
      _lastStepAt = DateTime.now();
      return;
    }

    _isStepScrolling = true;
    try {
      await boardScrollController.animateTo(
        target,
        duration: stepAnimDuration,
        curve: Curves.easeOutCubic,
      );
    } catch (_) {
      // ignore
    } finally {
      _lastStepAt = DateTime.now();
      await Future.delayed(stepPauseDuration);
      _isStepScrolling = false;
    }
  }
  // ========================================================

  // Search functionality
  void toggleSearch() {
    showSearch.value = !showSearch.value;
    if (!showSearch.value) {
      searchQuery.value = '';
      searchResults.clear();
      isSearching.value = false;
    }
  }

  Future<void> searchLeads(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }

    try {
      isSearching.value = true;
      searchQuery.value = query;
      final results = await _leadRepository.searchLeads(query);
      searchResults.value = results;
    } catch (e) {
      Get.snackbar(
        'Search Error',
        'Failed to search leads: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.orange,
      );
    } finally {
      isSearching.value = false;
    }
  }

  // Load team members
  Future<void> loadTeamMembers() async {
    try {
      // Get unique owner user IDs from leads
      final allLeads = await _leadRepository.getAllLeads();
      final uniqueOwners = allLeads
          .map((lead) => lead.ownerUserId)
          .toSet()
          .toList();
      teamMembers.value = uniqueOwners.whereType<String>().toList();
    } catch (e) {
      // ignore
      // print('Error loading team members: $e');
    }
  }

  // Load statistics
  Future<void> loadStatistics() async {
    try {
      final allLeads = await _leadRepository.getAllLeads();
      final totalLeads = allLeads.length;
      final totalValue = allLeads.fold<double>(
        0,
        (sum, lead) => sum + (lead.valueAmount ?? 0),
      );
      final highPriorityLeads = allLeads
          .where((lead) => lead.priority.toLowerCase() == 'high')
          .length;

      statistics.value = {
        'totalLeads': totalLeads,
        'totalValue': totalValue,
        'highPriorityLeads': highPriorityLeads,
      };
    } catch (e) {
      // ignore
      // print('Error loading statistics: $e');
    }
  }

  int getLeadsCount(int statusId) {
    return kanbanBoard[statusId]?.length ?? 0;
  }

  double getTotalValueForStatus(int statusId) {
    final leads = kanbanBoard[statusId] ?? [];
    return leads.fold<double>(0, (sum, lead) => sum + (lead.valueAmount ?? 0));
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.blue;
      case 'high':
        return Colors.orange;
      case 'urgent':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color getStatusColor(int statusId) {
    switch (statusId) {
      case 1:
        return Colors.blue; // New
      case 2:
        return Colors.cyan; // Contacted
      case 3:
        return Colors.orange; // Qualified
      case 4:
        return Colors.green; // Won
      case 5:
        return Colors.red; // Lost
      default:
        return Colors.grey;
    }
  }

  void openLeadDetails(LeadModel lead) {
    print("ritik");
    Get.toNamed('/lead-detail', arguments: lead);
  }

  void openAddLead() {
    Get.toNamed('/add-lead');
  }

  String formatCurrency(double amount, String currency) {
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return '\$${amount.toStringAsFixed(0)}';
    }
  }

  String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) return '${difference.inDays} days ago';
    if (difference.inDays > 0) return '${difference.inDays}d ago';
    if (difference.inHours > 0) return '${difference.inHours}h ago';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
    return 'Just now';
  }
}
