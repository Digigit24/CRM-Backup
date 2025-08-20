// lib/core/utils/crm_bottom_sheet_utils.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/lead_model.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/lead_repository.dart';
import '../../global_widgets/crm_bottom_sheet_wrapper.dart';

class CrmBottomSheetUtils {
  // =================== LEAD UTILITIES ===================

  static Future<void> showAddLeadBottomSheet(
    BuildContext context, {
    VoidCallback? onLeadSaved,
  }) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.leads,
        onLeadSaved: onLeadSaved,
      ),
    );
  }

  static Future<void> showEditLeadBottomSheet(
    BuildContext context,
    LeadModel lead, {
    VoidCallback? onLeadSaved,
  }) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.leads,
        existingLead: lead,
        onLeadSaved: onLeadSaved,
      ),
    );
  }

  static Future<void> showLeadForm(
    BuildContext context, {
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    if (existingLead != null) {
      await showEditLeadBottomSheet(
        context,
        existingLead,
        onLeadSaved: onLeadSaved,
      );
    } else {
      await showAddLeadBottomSheet(context, onLeadSaved: onLeadSaved);
    }
  }

  // =================== TASK UTILITIES ===================

  static Future<void> showAddTaskBottomSheet(
    BuildContext context, {
    int? leadId,
    VoidCallback? onTaskSaved,
  }) async {
    try {
      // Get available leads for task assignment
      final leadRepository = LeadRepository();
      final leads = await leadRepository.getAllLeads();

      if (leads.isEmpty) {
        Get.snackbar(
          'No Leads Available',
          'Please create at least one lead before adding tasks',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.8),
          colorText: Colors.white,
        );
        return;
      }

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          leadId: leadId,
          onTaskSaved: onTaskSaved,
        ),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load leads: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  static Future<void> showEditTaskBottomSheet(
    BuildContext context,
    TaskModel task, {
    VoidCallback? onTaskSaved,
  }) async {
    try {
      // Get available leads for validation
      final leadRepository = LeadRepository();
      final leads = await leadRepository.getAllLeads();

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          existingTask: task,
          onTaskSaved: onTaskSaved,
        ),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load task data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  static Future<void> showTaskForm(
    BuildContext context, {
    TaskModel? existingTask,
    int? leadId,
    VoidCallback? onTaskSaved,
  }) async {
    if (existingTask != null) {
      await showEditTaskBottomSheet(
        context,
        existingTask,
        onTaskSaved: onTaskSaved,
      );
    } else {
      await showAddTaskBottomSheet(
        context,
        leadId: leadId,
        onTaskSaved: onTaskSaved,
      );
    }
  }

  // =================== ACTIVITY UTILITIES ===================

  static Future<void> showAddActivityBottomSheet(
    BuildContext context, {
    int? leadId,
    VoidCallback? onActivitySaved,
  }) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.activities,
        // Add activity-specific parameters here when needed
      ),
    );
  }

  // =================== PAYMENT UTILITIES ===================

  static Future<void> showAddPaymentBottomSheet(
    BuildContext context, {
    int? leadId,
    VoidCallback? onPaymentSaved,
  }) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.payments,
        // Add payment-specific parameters here when needed
      ),
    );
  }
}

// =================== EXTENSION METHODS ===================

extension CrmBottomSheetExtension on BuildContext {
  // Lead Extensions
  Future<void> showAddLeadSheet({VoidCallback? onLeadSaved}) async {
    await CrmBottomSheetUtils.showAddLeadBottomSheet(
      this,
      onLeadSaved: onLeadSaved,
    );
  }

  Future<void> showEditLeadSheet(
    LeadModel lead, {
    VoidCallback? onLeadSaved,
  }) async {
    await CrmBottomSheetUtils.showEditLeadBottomSheet(
      this,
      lead,
      onLeadSaved: onLeadSaved,
    );
  }

  Future<void> showLeadForm({
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    await CrmBottomSheetUtils.showLeadForm(
      this,
      existingLead: existingLead,
      onLeadSaved: onLeadSaved,
    );
  }

  // Task Extensions
  Future<void> showAddTaskSheet({
    int? leadId,
    VoidCallback? onTaskSaved,
  }) async {
    await CrmBottomSheetUtils.showAddTaskBottomSheet(
      this,
      leadId: leadId,
      onTaskSaved: onTaskSaved,
    );
  }

  Future<void> showEditTaskSheet(
    TaskModel task, {
    VoidCallback? onTaskSaved,
  }) async {
    await CrmBottomSheetUtils.showEditTaskBottomSheet(
      this,
      task,
      onTaskSaved: onTaskSaved,
    );
  }

  Future<void> showTaskForm({
    TaskModel? existingTask,
    int? leadId,
    VoidCallback? onTaskSaved,
  }) async {
    await CrmBottomSheetUtils.showTaskForm(
      this,
      existingTask: existingTask,
      leadId: leadId,
      onTaskSaved: onTaskSaved,
    );
  }

  // Activity Extensions
  Future<void> showAddActivitySheet({
    int? leadId,
    VoidCallback? onActivitySaved,
  }) async {
    await CrmBottomSheetUtils.showAddActivityBottomSheet(
      this,
      leadId: leadId,
      onActivitySaved: onActivitySaved,
    );
  }

  // Payment Extensions
  Future<void> showAddPaymentSheet({
    int? leadId,
    VoidCallback? onPaymentSaved,
  }) async {
    await CrmBottomSheetUtils.showAddPaymentBottomSheet(
      this,
      leadId: leadId,
      onPaymentSaved: onPaymentSaved,
    );
  }
}
