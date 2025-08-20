// lib/app/modules/lead_detail/controllers/lead_detail_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lead_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/payment_model.dart';
import '../../../data/models/lead_activity_model.dart';
import '../../../data/repositories/lead_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/lead_activity_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class LeadDetailController extends GetxController
        // Allow multiple tickers (TabController + any extra animations)
        with
        GetTickerProviderStateMixin {
  // Repositories
  final LeadRepository _leadRepository = Get.find<LeadRepository>();
  final TaskRepository _taskRepository = Get.find<TaskRepository>();
  final PaymentRepository _paymentRepository = Get.find<PaymentRepository>();
  final LeadActivityRepository _activityRepository =
      Get.find<LeadActivityRepository>();

  // Tab Controller
  late final TabController tabController;

  // Reactive variables
  final _lead = Rxn<LeadModel>();
  final _tasks = <TaskModel>[].obs;
  final _payments = <PaymentModel>[].obs;
  final _activities = <LeadActivityModel>[].obs;
  final _paymentSummary = Rxn<PaymentSummary>();
  final _activitySummary = Rxn<ActivitySummary>();

  final _isLoading = false.obs;
  final _isUpdatingStatus = false.obs;
  final _selectedTabIndex = 0.obs;

  // Getters
  LeadModel? get lead => _lead.value;
  List<TaskModel> get tasks => _tasks;
  List<PaymentModel> get payments => _payments;
  List<LeadActivityModel> get activities => _activities;
  PaymentSummary? get paymentSummary => _paymentSummary.value;
  ActivitySummary? get activitySummary => _activitySummary.value;
  bool get isLoading => _isLoading.value;
  bool get isUpdatingStatus => _isUpdatingStatus.value;
  int get selectedTabIndex => _selectedTabIndex.value;

  // Tabs
  final List<String> tabLabels = ['Details', 'Tasks', 'Activities', 'Payments'];

  @override
  void onInit() {
    super.onInit();

    // Multiple tickers are allowed now
    tabController = TabController(length: tabLabels.length, vsync: this);
    tabController.addListener(() {
      _selectedTabIndex.value = tabController.index;
    });

    // Accept either a LeadModel object or an int leadId
    final args = Get.arguments;
    int? leadId;
    if (args is LeadModel) {
      _lead.value = args; // show immediate data if provided
      leadId = args.id;
    } else if (args is int) {
      leadId = args;
    } else if (args is String) {
      leadId = int.tryParse(args);
    }

    if (leadId != null) {
      loadLeadDetails(leadId);
    } else {
      // Defensive: tell devs if routing forgot to pass id
      Get.snackbar(
        'Lead',
        'No lead id provided',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  // Load all lead details
  Future<void> loadLeadDetails(int leadId) async {
    try {
      _isLoading.value = true;

      await Future.wait([
        _loadLead(leadId),
        _loadTasks(leadId),
        _loadPayments(leadId),
        _loadActivities(leadId),
      ]);

      await Future.wait([
        _loadPaymentSummary(leadId),
        _loadActivitySummary(leadId),
      ]);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load lead details: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _loadLead(int leadId) async {
    // Get lead by ID from repository
    final foundLead = await _leadRepository.getLeadById(leadId);
    if (foundLead == null) {
      throw Exception('Lead not found');
    }
    _lead.value = foundLead;
  }

  Future<void> _loadTasks(int leadId) async {
    final taskList = await _taskRepository.getTasksByLeadId(leadId);
    _tasks.assignAll(taskList);
  }

  Future<void> _loadPayments(int leadId) async {
    final paymentList = await _paymentRepository.getPaymentsByLeadId(leadId);
    _payments.assignAll(paymentList);
  }

  Future<void> _loadActivities(int leadId) async {
    final activityList = await _activityRepository.getActivitiesByLeadId(
      leadId,
    );
    _activities.assignAll(activityList);
  }

  Future<void> _loadPaymentSummary(int leadId) async {
    final summary = await _paymentRepository.getPaymentSummaryByLeadId(leadId);
    _paymentSummary.value = summary;
  }

  Future<void> _loadActivitySummary(int leadId) async {
    final summary = await _activityRepository.getActivitySummaryByLeadId(
      leadId,
    );
    _activitySummary.value = summary;
  }

  Future<void> refreshData() async {
    if (lead?.id != null) {
      await loadLeadDetails(lead!.id);
    }
  }

  Future<void> updateLeadStatus(int newStatusId) async {
    if (lead == null) return;

    try {
      _isUpdatingStatus.value = true;

      // Update lead status using repository
      final result = await _leadRepository.updateLead(lead!.id, {
        'status_id': newStatusId,
      });
      _lead.value = result;

      // Create status change activity
      await _activityRepository.createNoteActivity(
        leadId: lead!.id,
        content: 'Status changed from ${lead!.statusId} to $newStatusId',
        createdBy: '00000000-0000-0000-0000-000000000000', // Current user ID
      );

      await _loadActivities(lead!.id);

      Get.snackbar(
        'Success',
        'Lead status updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update status: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isUpdatingStatus.value = false;
    }
  }

  // Calls / SMS / Email
  Future<void> makeCall() async {
    if (lead?.phone == null) return;
    final Uri phoneUri = Uri(scheme: 'tel', path: lead!.phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
      await _activityRepository.createCallActivity(
        leadId: lead!.id,
        content: 'Outbound call made to ${lead!.phone}',
        createdBy: '00000000-0000-0000-0000-000000000000',
        durationSec: null,
      );
      await _loadActivities(lead!.id);
    } else {
      Get.snackbar(
        'Error',
        'Could not make call',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> sendSMS() async {
    if (lead?.phone == null) return;
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: lead!.phone,
      queryParameters: {'body': 'Hello ${lead!.name}, '},
    );
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
      await _activityRepository.createNoteActivity(
        leadId: lead!.id,
        content: 'SMS sent to ${lead!.phone}',
        createdBy: '00000000-0000-0000-0000-000000000000',
        channel: 'sms',
      );
      await _loadActivities(lead!.id);
    } else {
      Get.snackbar(
        'Error',
        'Could not send SMS',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> sendEmail() async {
    if (lead?.email == null) return;
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: lead!.email,
      queryParameters: {
        'subject': 'Follow up - ${lead!.company}',
        'body': 'Dear ${lead!.name},\n\n',
      },
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
      await _activityRepository.createEmailActivity(
        leadId: lead!.id,
        content: 'Email sent to ${lead!.email}',
        createdBy: '00000000-0000-0000-0000-000000000000',
        to: lead!.email,
        subject: 'Follow up - ${lead!.company}',
      );
      await _loadActivities(lead!.id);
    } else {
      Get.snackbar(
        'Error',
        'Could not send email',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> addNote(String content) async {
    if (lead == null || content.trim().isEmpty) return;
    try {
      await _activityRepository.createNoteActivity(
        leadId: lead!.id,
        content: content.trim(),
        createdBy: '00000000-0000-0000-0000-000000000000',
      );
      await _loadActivities(lead!.id);
      Get.snackbar(
        'Success',
        'Note added successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add note: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> updateTaskStatus(int taskId, String status) async {
    try {
      await _taskRepository.updateTaskStatus(taskId, status);
      await _loadTasks(lead!.id);
      Get.snackbar(
        'Success',
        'Task updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update task: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> toggleChecklistItem(int taskId, int itemIndex, bool done) async {
    try {
      final task = tasks.firstWhere((t) => t.id == taskId);
      if (task.checklist != null && itemIndex < task.checklist!.length) {
        final updatedItem = task.checklist![itemIndex].copyWith(done: done);
        await _taskRepository.updateChecklistItem(
          taskId,
          itemIndex,
          updatedItem,
        );
        await _loadTasks(lead!.id);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update checklist: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> updatePaymentStatus(int paymentId, String status) async {
    try {
      await _paymentRepository.updatePaymentStatus(paymentId, status);
      await _loadPayments(lead!.id);
      await _loadPaymentSummary(lead!.id);
      Get.snackbar(
        'Success',
        'Payment updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update payment: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> addPayment({
    required String type,
    required double amount,
    String? method,
    String? referenceNo,
    String? notes,
    DateTime? date,
    String status = PaymentModel.statusPending,
    String? attachmentUrl,
  }) async {
    if (lead == null) return;
    try {
      final dt = date ?? DateTime.now();
      if (type == PaymentModel.typeIncoming) {
        await _paymentRepository.createIncomingPayment(
          leadId: lead!.id,
          amount: amount,
          currency: lead!.valueCurrency,
          date: dt,
          method: method,
          referenceNo: referenceNo,
          notes: notes,
          attachmentUrl: attachmentUrl,
          status: status,
        );
      } else {
        await _paymentRepository.createOutgoingPayment(
          leadId: lead!.id,
          amount: amount,
          currency: lead!.valueCurrency,
          date: dt,
          method: method,
          referenceNo: referenceNo,
          notes: notes,
          attachmentUrl: attachmentUrl,
          status: status,
        );
      }

      await _loadPayments(lead!.id);
      await _loadPaymentSummary(lead!.id);

      Get.snackbar(
        'Success',
        'Payment added successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add payment: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void navigateToTab(int index) {
    tabController.animateTo(index);
  }

  int getTaskCountByStatus(String status) {
    return tasks.where((task) => task.status == status).length;
  }

  int get overdueTasksCount {
    final now = DateTime.now();
    return tasks
        .where(
          (t) =>
              t.dueDate != null &&
              t.dueDate!.isBefore(now) &&
              t.status != TaskModel.statusDone,
        )
        .length;
  }
}
