// lib/app/modules/payments/controllers/payment_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crm/app/data/models/payment_model.dart';
import 'package:crm/app/data/repositories/payment_repository.dart';

class PaymentController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final PaymentRepository _paymentRepository = PaymentRepository();

  // Observable lists
  final RxList<PaymentModel> payments = <PaymentModel>[].obs;
  final RxList<PaymentModel> filteredPayments = <PaymentModel>[].obs;
  final Rx<PaymentSummary?> paymentSummary = Rx<PaymentSummary?>(null);

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;

  // Pagination
  final RxInt currentPage = 0.obs;
  final RxInt itemsPerPage = 20.obs;
  final RxBool hasMoreData = true.obs;

  // Filters
  final RxString selectedType = 'all'.obs;
  final RxString selectedStatus = 'all'.obs;
  final RxString selectedMethod = 'all'.obs;
  final RxString selectedCurrency = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);
  final RxDouble minAmount = 0.0.obs;
  final RxDouble maxAmount = double.infinity.obs;

  // Form controllers
  final formKey = GlobalKey<FormState>();
  final typeController = TextEditingController();
  final amountController = TextEditingController();
  final currencyController = TextEditingController();
  final methodController = TextEditingController();
  final referenceController = TextEditingController();
  final notesController = TextEditingController();
  final statusController = TextEditingController();
  final dateController = TextEditingController();

  // Animation controller for UI effects
  late AnimationController animationController;
  late Animation<double> fadeAnimation;

  // Selected payment for details/editing
  final Rx<PaymentModel?> selectedPayment = Rx<PaymentModel?>(null);

  // Statistics
  final RxDouble totalIncoming = 0.0.obs;
  final RxDouble totalOutgoing = 0.0.obs;
  final RxDouble netAmount = 0.0.obs;
  final RxInt totalCount = 0.obs;
  final RxInt pendingCount = 0.obs;
  final RxInt clearedCount = 0.obs;
  final RxInt failedCount = 0.obs;

  // Real-time subscription
  RealtimeChannel? _realtimeChannel;

  // Constants for dropdowns - UPDATED TO MATCH API
  final List<String> paymentTypes = [
    'all',
    PaymentModel.typeIncoming,
    PaymentModel.typeOutgoing,
  ];

  final List<String> paymentStatuses = [
    'all',
    PaymentModel.statusPending,
    PaymentModel.statusCleared,
    PaymentModel.statusFailed,
  ];

  final List<String> paymentMethods = [
    'all',
    PaymentModel.methodCash,
    PaymentModel.methodBankTransfer,
    PaymentModel.methodUpi,
    PaymentModel.methodCard,
    PaymentModel.methodCheque,
    PaymentModel.methodOnline,
    PaymentModel.methodWallet,
  ];

  final List<String> currencies = [
    'all',
    PaymentModel.currencyINR,
    PaymentModel.currencyUSD,
    PaymentModel.currencyEUR,
    PaymentModel.currencyGBP,
  ];

  @override
  void onInit() {
    super.onInit();

    try {
      // Initialize animation controller
      animationController = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );

      fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
      );

      // Initialize form controllers
      _initializeFormControllers();

      // Set up listeners for real-time filtering
      _setupFilterListeners();

      // Setup real-time subscription
      _setupRealtimeSubscription();

      // Load initial data
      loadPayments();
      loadPaymentSummary();

      animationController.forward();

      print('PaymentController initialized successfully');
    } catch (e) {
      print('Error initializing PaymentController: $e');
      // Basic fallback initialization
      try {
        animationController = AnimationController(
          duration: const Duration(milliseconds: 300),
          vsync: this,
        );
        fadeAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(animationController);
        _initializeFormControllers();
        animationController.forward();
      } catch (fallbackError) {
        print('Fallback initialization also failed: $fallbackError');
      }
    }
  }

  @override
  void onClose() {
    try {
      // Unsubscribe from real-time updates
      _realtimeChannel?.unsubscribe();

      animationController.dispose();
      _disposeFormControllers();

      print('PaymentController disposed successfully');
    } catch (e) {
      print('Error disposing PaymentController: $e');
      // Force dispose critical resources
      try {
        animationController.dispose();
      } catch (_) {}
      try {
        _disposeFormControllers();
      } catch (_) {}
    }
    super.onClose();
  }

  void _initializeFormControllers() {
    try {
      typeController.text = PaymentModel.typeIncoming;
      currencyController.text = PaymentModel.currencyINR;
      statusController.text = PaymentModel.statusCleared;
      dateController.text = DateTime.now().toIso8601String().split('T')[0];

      // Initialize other controllers with empty strings to prevent null errors
      amountController.text = '';
      methodController.text = '';
      referenceController.text = '';
      notesController.text = '';
    } catch (e) {
      print('Error initializing form controllers: $e');
      // Fallback initialization
      typeController.text = PaymentModel.typeIncoming;
      currencyController.text = PaymentModel.currencyINR;
      statusController.text = PaymentModel.statusCleared;
      dateController.text = DateTime.now().toIso8601String().split('T')[0];
      amountController.text = '';
      methodController.text = '';
      referenceController.text = '';
      notesController.text = '';
    }
  }

  void _disposeFormControllers() {
    try {
      typeController.dispose();
      amountController.dispose();
      currencyController.dispose();
      methodController.dispose();
      referenceController.dispose();
      notesController.dispose();
      statusController.dispose();
      dateController.dispose();
    } catch (e) {
      print('Error disposing form controllers: $e');
      // Try to dispose each controller individually
      final controllers = [
        typeController,
        amountController,
        currencyController,
        methodController,
        referenceController,
        notesController,
        statusController,
        dateController,
      ];

      for (final controller in controllers) {
        try {
          controller.dispose();
        } catch (_) {
          // Ignore individual disposal errors
        }
      }
    }
  }

  void _setupFilterListeners() {
    // Listen to filter changes and apply filtering
    ever(selectedType, (_) => _applyFilters());
    ever(selectedStatus, (_) => _applyFilters());
    ever(selectedMethod, (_) => _applyFilters());
    ever(selectedCurrency, (_) => _applyFilters());
    ever(searchQuery, (_) => _applyFilters());
    ever(startDate, (_) => _applyFilters());
    ever(endDate, (_) => _applyFilters());
    ever(minAmount, (_) => _applyFilters());
    ever(maxAmount, (_) => _applyFilters());
  }

  void _setupRealtimeSubscription() {
    try {
      _realtimeChannel = _paymentRepository.subscribeToPayments(
        onInsert: (payment) {
          payments.insert(0, payment);
          _applyFilters();
          _updateStatistics();
          Get.snackbar(
            'New Payment',
            'Payment of ${payment.formattedAmount} added',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        },
        onUpdate: (payment) {
          final index = payments.indexWhere((p) => p.id == payment.id);
          if (index != -1) {
            payments[index] = payment;
            _applyFilters();
            _updateStatistics();
          }
        },
        onDelete: (paymentId) {
          payments.removeWhere((p) => p.id == paymentId);
          _applyFilters();
          _updateStatistics();
          Get.snackbar(
            'Payment Deleted',
            'Payment has been removed',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        },
      );
    } catch (e) {
      print('Failed to setup real-time subscription: $e');
    }
  }

  // Load payments with pagination
  Future<void> loadPayments({bool refresh = false}) async {
    try {
      if (refresh) {
        isRefreshing.value = true;
        currentPage.value = 0;
        hasMoreData.value = true;
      } else if (currentPage.value == 0) {
        isLoading.value = true;
      } else {
        isLoadingMore.value = true;
      }

      final offset = currentPage.value * itemsPerPage.value;

      List<PaymentModel> newPayments;

      if (searchQuery.value.isNotEmpty) {
        newPayments = await _paymentRepository.searchPayments(
          searchQuery.value,
          type: selectedType.value != 'all' ? selectedType.value : null,
          status: selectedStatus.value != 'all' ? selectedStatus.value : null,
          offset: offset,
          limit: itemsPerPage.value,
        );
      } else {
        newPayments = await _paymentRepository.getAllPayments(
          type: selectedType.value != 'all' ? selectedType.value : null,
          status: selectedStatus.value != 'all' ? selectedStatus.value : null,
          method: selectedMethod.value != 'all' ? selectedMethod.value : null,
          currency: selectedCurrency.value != 'all'
              ? selectedCurrency.value
              : null,
          startDate: startDate.value,
          endDate: endDate.value,
          minAmount: minAmount.value > 0 ? minAmount.value : null,
          maxAmount: maxAmount.value != double.infinity
              ? maxAmount.value
              : null,
          offset: offset,
          limit: itemsPerPage.value,
        );
      }

      if (refresh || currentPage.value == 0) {
        payments.assignAll(newPayments);
      } else {
        payments.addAll(newPayments);
      }

      // Check if we have more data
      hasMoreData.value = newPayments.length == itemsPerPage.value;

      if (newPayments.isNotEmpty) {
        currentPage.value++;
      }

      _applyFilters();
      _updateStatistics();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load payments: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
      isRefreshing.value = false;
    }
  }

  // Load more payments for pagination
  Future<void> loadMore() async {
    if (!hasMoreData.value || isLoadingMore.value) return;
    await loadPayments();
  }

  // Refresh payments
  Future<void> refreshPayments() async {
    await loadPayments(refresh: true);
  }

  // Load payment summary
  Future<void> loadPaymentSummary() async {
    try {
      final summary = await _paymentRepository.getPaymentStatistics(
        startDate: startDate.value,
        endDate: endDate.value,
        currency: selectedCurrency.value != 'all'
            ? selectedCurrency.value
            : null,
      );

      paymentSummary.value = summary;

      totalIncoming.value = summary.totalIncoming;
      totalOutgoing.value = summary.totalOutgoing;
      netAmount.value = summary.netAmount;
      totalCount.value = summary.totalPayments;
      pendingCount.value = summary.pendingPayments;
      clearedCount.value = summary.clearedPayments;
      failedCount.value = summary.failedPayments;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load payment summary: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Apply filters to the payments list
  void _applyFilters() {
    var filtered = payments.where((payment) {
      // Type filter
      if (selectedType.value != 'all' && payment.type != selectedType.value) {
        return false;
      }

      // Status filter
      if (selectedStatus.value != 'all' &&
          payment.status != selectedStatus.value) {
        return false;
      }

      // Method filter
      if (selectedMethod.value != 'all' &&
          payment.method != selectedMethod.value) {
        return false;
      }

      // Currency filter
      if (selectedCurrency.value != 'all' &&
          payment.currency != selectedCurrency.value) {
        return false;
      }

      // Date range filter
      if (startDate.value != null && payment.date.isBefore(startDate.value!)) {
        return false;
      }

      if (endDate.value != null && payment.date.isAfter(endDate.value!)) {
        return false;
      }

      // Amount range filter
      if (payment.amount < minAmount.value ||
          payment.amount > maxAmount.value) {
        return false;
      }

      // Search query filter
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        return payment.referenceNo?.toLowerCase().contains(query) == true ||
            payment.notes?.toLowerCase().contains(query) == true ||
            payment.methodDisplayName.toLowerCase().contains(query) ||
            payment.statusDisplayName.toLowerCase().contains(query);
      }

      return true;
    }).toList();

    filteredPayments.assignAll(filtered);
  }

  // Update statistics based on filtered payments
  void _updateStatistics() {
    double incoming = 0;
    double outgoing = 0;
    int pending = 0;
    int cleared = 0;
    int failed = 0;

    for (final payment in filteredPayments) {
      if (payment.isIncoming && payment.isCleared) {
        incoming += payment.amount;
      } else if (payment.isOutgoing && payment.isCleared) {
        outgoing += payment.amount;
      }

      switch (payment.status) {
        case PaymentModel.statusPending:
          pending++;
          break;
        case PaymentModel.statusCleared:
          cleared++;
          break;
        case PaymentModel.statusFailed:
          failed++;
          break;
      }
    }

    totalIncoming.value = incoming;
    totalOutgoing.value = outgoing;
    netAmount.value = incoming - outgoing;
    totalCount.value = filteredPayments.length;
    pendingCount.value = pending;
    clearedCount.value = cleared;
    failedCount.value = failed;
  }

  // Create a new payment
  Future<bool> createPayment({required int leadId}) async {
    try {
      isCreating.value = true;

      // Validate required fields manually since we're not using the form key
      if (typeController.text.isEmpty ||
          amountController.text.isEmpty ||
          currencyController.text.isEmpty ||
          statusController.text.isEmpty ||
          dateController.text.isEmpty) {
        throw Exception('Please fill in all required fields');
      }

      final amount = double.tryParse(amountController.text);
      if (amount == null || amount <= 0) {
        throw Exception('Please enter a valid amount');
      }

      final payment = PaymentModel(
        id: 0, // Will be set by database
        leadId: leadId,
        type: typeController.text,
        amount: amount,
        currency: currencyController.text,
        method: methodController.text.isNotEmpty ? methodController.text : null,
        referenceNo: referenceController.text.isNotEmpty
            ? referenceController.text
            : null,
        notes: notesController.text.isNotEmpty ? notesController.text : null,
        date: DateTime.parse(dateController.text),
        status: statusController.text,
        attachmentUrl: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createdPayment = await _paymentRepository.createPayment(payment);

      // Real-time will handle adding to list
      // Clear form
      _clearForm();

      Get.snackbar(
        'Success',
        'Payment created successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create payment: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isCreating.value = false;
    }
  }

  // Update payment status
  Future<void> updatePaymentStatus(
    int paymentId,
    String newStatus, {
    String? notes,
  }) async {
    try {
      isUpdating.value = true;

      await _paymentRepository.updatePaymentStatus(
        paymentId,
        newStatus,
        notes: notes,
      );

      // Real-time will handle updating the list
      Get.snackbar(
        'Success',
        'Payment status updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update payment status: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isUpdating.value = false;
    }
  }

  // Update existing payment
  Future<bool> updatePayment(int paymentId, {required int leadId}) async {
    try {
      isUpdating.value = true;

      // Validate required fields manually
      if (typeController.text.isEmpty ||
          amountController.text.isEmpty ||
          currencyController.text.isEmpty ||
          statusController.text.isEmpty ||
          dateController.text.isEmpty) {
        throw Exception('Please fill in all required fields');
      }

      final amount = double.tryParse(amountController.text);
      if (amount == null || amount <= 0) {
        throw Exception('Please enter a valid amount');
      }

      final updates = <String, dynamic>{
        'lead_id': leadId,
        'type': typeController.text,
        'amount': amount,
        'currency': currencyController.text,
        'method': methodController.text.isNotEmpty
            ? methodController.text
            : null,
        'reference_no': referenceController.text.isNotEmpty
            ? referenceController.text
            : null,
        'notes': notesController.text.isNotEmpty ? notesController.text : null,
        'date': DateTime.parse(dateController.text).toIso8601String(),
        'status': statusController.text,
      };

      await _paymentRepository.updatePayment(paymentId, updates);

      // Real-time will handle updating the list
      _clearForm();

      Get.snackbar(
        'Success',
        'Payment updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update payment: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  // Delete payment
  Future<void> deletePayment(int paymentId) async {
    try {
      await _paymentRepository.deletePayment(paymentId);

      // Real-time will handle removing from list
      Get.snackbar(
        'Success',
        'Payment deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete payment: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Clear form fields
  void _clearForm() {
    try {
      amountController.clear();
      methodController.clear();
      referenceController.clear();
      notesController.clear();
      typeController.text = PaymentModel.typeIncoming;
      currencyController.text = PaymentModel.currencyINR;
      statusController.text = PaymentModel.statusCleared;
      dateController.text = DateTime.now().toIso8601String().split('T')[0];
    } catch (e) {
      print('Error clearing form: $e');
      // Reinitialize controllers if clearing fails
      _initializeFormControllers();
    }
  }

  // Set selected payment for editing
  void selectPayment(PaymentModel payment) {
    try {
      selectedPayment.value = payment;

      // Populate form fields safely
      typeController.text = payment.type;
      amountController.text = payment.amount.toString();
      currencyController.text = payment.currency;
      methodController.text = payment.method ?? '';
      referenceController.text = payment.referenceNo ?? '';
      notesController.text = payment.notes ?? '';
      statusController.text = payment.status;
      dateController.text = payment.date.toIso8601String().split('T')[0];
    } catch (e) {
      print('Error selecting payment: $e');
      // Clear form on error to prevent inconsistent state
      _clearForm();
      selectedPayment.value = payment; // Still set the selected payment
    }
  }

  // Clear selected payment
  void clearSelection() {
    try {
      selectedPayment.value = null;
      _clearForm();
    } catch (e) {
      print('Error clearing selection: $e');
      selectedPayment.value = null;
      // Force reinitialize if clearing fails
      _initializeFormControllers();
    }
  }

  // Quick filter methods
  void showPendingPayments() {
    selectedStatus.value = PaymentModel.statusPending;
  }

  void showClearedPayments() {
    selectedStatus.value = PaymentModel.statusCleared;
  }

  void showFailedPayments() {
    selectedStatus.value = PaymentModel.statusFailed;
  }

  void showIncomingPayments() {
    selectedType.value = PaymentModel.typeIncoming;
  }

  void showOutgoingPayments() {
    selectedType.value = PaymentModel.typeOutgoing;
  }

  void showRecentPayments() {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    startDate.value = thirtyDaysAgo;
    endDate.value = DateTime.now();
  }

  // Clear all filters
  void clearFilters() {
    selectedType.value = 'all';
    selectedStatus.value = 'all';
    selectedMethod.value = 'all';
    selectedCurrency.value = 'all';
    searchQuery.value = '';
    startDate.value = null;
    endDate.value = null;
    minAmount.value = 0.0;
    maxAmount.value = double.infinity;
  }

  // Export payments (placeholder for future implementation)
  Future<void> exportPayments() async {
    // TODO: Implement export functionality
    Get.snackbar(
      'Info',
      'Export functionality coming soon',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Validate form fields
  String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }

    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'Enter a valid amount';
    }

    return null;
  }

  String? validateLeadId(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lead ID is required';
    }

    final leadId = int.tryParse(value);
    if (leadId == null || leadId <= 0) {
      return 'Enter a valid Lead ID';
    }

    return null;
  }

  String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }

    try {
      DateTime.parse(value);
      return null;
    } catch (e) {
      return 'Enter a valid date';
    }
  }

  // Get display text for filters
  String get filterDisplayText {
    final filters = <String>[];

    if (selectedType.value != 'all') {
      filters.add('Type: ${selectedType.value}');
    }

    if (selectedStatus.value != 'all') {
      filters.add('Status: ${selectedStatus.value}');
    }

    if (selectedMethod.value != 'all') {
      filters.add('Method: ${selectedMethod.value}');
    }

    if (searchQuery.value.isNotEmpty) {
      filters.add('Search: ${searchQuery.value}');
    }

    if (filters.isEmpty) {
      return 'All Payments';
    }

    return filters.join(', ');
  }

  // Get color for payment type
  Color getTypeColor(String type) {
    switch (type) {
      case PaymentModel.typeIncoming:
        return Colors.green;
      case PaymentModel.typeOutgoing:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get color for payment status
  Color getStatusColor(String status) {
    switch (status) {
      case PaymentModel.statusCleared:
        return Colors.green;
      case PaymentModel.statusPending:
        return Colors.orange;
      case PaymentModel.statusFailed:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
