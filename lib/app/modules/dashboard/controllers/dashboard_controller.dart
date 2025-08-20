import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lead_model.dart';
import '../../../data/repositories/lead_repository.dart';
import '../../../data/repositories/lead_order_repository.dart';

class DashboardController extends GetxController {
  final LeadRepository _leadRepository = LeadRepository();
  final LeadOrderRepository _leadOrderRepository = LeadOrderRepository();

  // Observable properties
  final _leads = <LeadModel>[].obs;
  final _filteredLeads = <LeadModel>[].obs;
  final _isLoading = false.obs;
  final _error = Rxn<String>();
  final _searchQuery = ''.obs;
  final _selectedPriority = Rxn<String>();
  final _selectedStatus = Rxn<int>();
  // lead_id -> position (position order is per current status of the lead)
  final Map<int, double> _leadPositions = {};

  // Getters
  List<LeadModel> get leads => _leads;
  List<LeadModel> get filteredLeads => _filteredLeads;
  bool get isLoading => _isLoading.value;
  String? get error => _error.value;
  String get searchQuery => _searchQuery.value;
  String? get selectedPriority => _selectedPriority.value;
  int? get selectedStatus => _selectedStatus.value;

  // Statistics
  int get totalLeads => _leads.length;
  int get highPriorityLeads =>
      _leads.where((lead) => lead.priority.toLowerCase() == 'high').length;
  double get totalValue =>
      _leads.fold(0.0, (sum, lead) => sum + (lead.valueAmount ?? 0.0));
  int get leadsThisMonth => _leads.where((lead) {
    final now = DateTime.now();
    return (lead.createdAt?.month == now.month) &&
        (lead.createdAt?.year == now.year);
  }).length;

  @override
  void onInit() {
    super.onInit();
    fetchLeads();
  }

  // Fetch all leads
  Future<void> fetchLeads() async {
    try {
      _isLoading.value = true;
      _error.value = null;

      final fetchedLeads = await _leadRepository.getAllLeads();
      _leads.value = fetchedLeads;
      await _loadLeadOrders();
      _applyFilters();
    } catch (e) {
      _error.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to fetch leads: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _loadLeadOrders() async {
    try {
      final ids = _leads.map((e) => e.id).toList();
      final orders = await _leadOrderRepository.getOrdersForLeadIds(ids);
      // Keep only the row that matches the lead's current status
      final statusByLead = {for (final l in _leads) l.id: l.statusId};
      _leadPositions.clear();
      for (final o in orders) {
        final currentStatus = statusByLead[o.leadId];
        if (currentStatus == o.statusId) {
          _leadPositions[o.leadId] = o.position;
        }
      }
      // Do not normalize here to avoid unexpectedly resetting order when filtering chips.
    } catch (_) {
      // Ignore ordering load errors to avoid blocking UI
    }
  }

  // Create new lead
  Future<void> createLead(LeadModel lead) async {
    try {
      _isLoading.value = true;

      final newLead = await _leadRepository.insertLead(lead);
      _leads.add(newLead);
      _applyFilters();

      Get.snackbar(
        'Success',
        'Lead created successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create lead: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Update lead
  Future<void> updateLead(int id, Map<String, dynamic> updates) async {
    try {
      _isLoading.value = true;

      final updatedLead = await _leadRepository.updateLead(id, updates);
      final index = _leads.indexWhere((lead) => lead.id == id);

      if (index != -1) {
        _leads[index] = updatedLead;
        _applyFilters();
      }

      Get.snackbar(
        'Success',
        'Lead updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update lead: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Delete lead
  Future<void> deleteLead(int id) async {
    try {
      _isLoading.value = true;

      await _leadRepository.deleteLead(id);
      _leads.removeWhere((lead) => lead.id == id);
      _applyFilters();

      Get.snackbar(
        'Success',
        'Lead deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete lead: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Search leads
  void searchLeads(String query) {
    _searchQuery.value = query;
    _applyFilters();
  }

  // Filter by priority
  void filterByPriority(String? priority) {
    _selectedPriority.value = priority;
    _applyFilters();
  }

  // Filter by status
  void filterByStatus(int? statusId) {
    _selectedStatus.value = statusId;
    _applyFilters();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery.value = '';
    _selectedPriority.value = null;
    _selectedStatus.value = null;
    _applyFilters();
  }

  // Apply filters to leads
  void _applyFilters() {
    var filtered = _leads.toList();

    // Apply search filter
    if (_searchQuery.value.isNotEmpty) {
      final query = _searchQuery.value.toLowerCase();
      filtered = filtered
          .where(
            (lead) =>
                (lead.name?.toLowerCase() ?? '').contains(query) ||
                (lead.email?.toLowerCase() ?? '').contains(query) ||
                (lead.company?.toLowerCase() ?? '').contains(query) ||
                lead.phone.contains(query),
          )
          .toList();
    }

    // Apply priority filter
    if (_selectedPriority.value != null) {
      filtered = filtered
          .where(
            (lead) =>
                lead.priority.toLowerCase() ==
                _selectedPriority.value!.toLowerCase(),
          )
          .toList();
    }

    // Apply status filter
    if (_selectedStatus.value != null) {
      filtered = filtered
          .where((lead) => lead.statusId == _selectedStatus.value)
          .toList();
    }

    // Sort by position (smaller = higher). Fallback to createdAt then id
    filtered.sort((a, b) {
      final pa = _leadPositions[a.id];
      final pb = _leadPositions[b.id];
      if (pa != null && pb != null && pa != pb) return pa.compareTo(pb);
      if (pa != null && pb == null) return -1;
      if (pa == null && pb != null) return 1;
      // fallback: newer first (desc)
      int c;
      if (b.createdAt == null && a.createdAt == null) {
        c = 0;
      } else if (b.createdAt == null) {
        c = 1;
      } else if (a.createdAt == null) {
        c = -1;
      } else {
        c = b.createdAt!.compareTo(a.createdAt!);
      }
      if (c != 0) return c;
      return a.id.compareTo(b.id);
    });

    _filteredLeads.value = filtered;
  }

  // Reorder within the currently filtered list (UI-only ordering)
  void reorderFiltered(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _filteredLeads.length) return;
    if (newIndex < 0 || newIndex > _filteredLeads.length) return;

    // Flutter's Reorderable callbacks provide newIndex after removal adjustment
    if (newIndex > oldIndex) newIndex -= 1;

    final item = _filteredLeads.removeAt(oldIndex);
    _filteredLeads.insert(newIndex, item);
    // Notify listeners
    _filteredLeads.refresh();

    // Compute and persist new position within the same status group
    await _persistReorderForLead(item, newIndex);
  }

  Future<void> _persistReorderForLead(
    LeadModel moved,
    int newIndexInFiltered,
  ) async {
    // Find neighboring items with the same status in the filtered list
    final status = moved.statusId;
    int? prevIdx;
    int? nextIdx;
    for (int i = newIndexInFiltered - 1; i >= 0; i--) {
      if (_filteredLeads[i].statusId == status) {
        prevIdx = i;
        break;
      }
    }
    for (int i = newIndexInFiltered + 1; i < _filteredLeads.length; i++) {
      if (_filteredLeads[i].statusId == status) {
        nextIdx = i;
        break;
      }
    }
    double? prevPos = prevIdx != null
        ? _leadPositions[_filteredLeads[prevIdx].id]
        : null;
    double? nextPos = nextIdx != null
        ? _leadPositions[_filteredLeads[nextIdx].id]
        : null;

    double newPos;
    if (prevPos != null && nextPos != null && prevPos != nextPos) {
      newPos = (prevPos + nextPos) / 2.0;
    } else if (prevPos != null && (nextPos == null || prevPos == nextPos)) {
      newPos = prevPos - 1000.0;
    } else if (nextPos != null) {
      newPos = nextPos + 1000.0;
    } else {
      // No neighbors visible in this filter. Use existing global bounds for this status.
      final statusPositions = _leads
          .where((l) => l.statusId == status)
          .map((l) => _leadPositions[l.id])
          .whereType<double>()
          .toList();
      if (statusPositions.isNotEmpty) {
        // If placing with no visible neighbors, append to the end by default.
        final maxPos = statusPositions.reduce((a, b) => a > b ? a : b);
        newPos = maxPos + 1000.0;
      } else {
        // First ever item for this status
        newPos = 1000.0;
      }
    }

    _leadPositions[moved.id] = newPos;
    try {
      await _leadOrderRepository.upsertOrder(
        leadId: moved.id,
        statusId: status,
        position: newPos,
      );
    } catch (_) {
      // ignore persist error for UX; positions still applied locally
    }
  }

  // Removed automatic normalization helpers that relied on filtered views,
  // as they could reset ordering when toggling chips.

  // Get lead by ID
  LeadModel? getLeadById(int id) {
    try {
      return _leads.firstWhere((lead) => lead.id == id);
    } catch (e) {
      return null;
    }
  }

  // Refresh leads
  Future<void> refreshLeads() async {
    await fetchLeads();
  }

  // Show confirmation dialog for delete
  Future<void> showDeleteConfirmation(LeadModel lead) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Lead'),
        content: Text('Are you sure you want to delete "${lead.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (result == true) {
      await deleteLead(lead.id);
    }
  }
}
