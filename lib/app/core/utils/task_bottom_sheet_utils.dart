// lib/core/utils/task_bottom_sheet_utils.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/lead_repository.dart';
import '../../global_widgets/crm_bottom_sheet_wrapper.dart';
import '../../data/models/task_model.dart';

class TaskBottomSheetUtils {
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

      // Show the CrmBottomSheetWrapper for adding new task
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          leadId: leadId, // Pre-select lead if provided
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
      // Get available leads for task assignment (for validation)
      final leadRepository = LeadRepository();
      final leads = await leadRepository.getAllLeads();

      // Show the CrmBottomSheetWrapper for editing existing task
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          existingTask: task, // Pass the existing task for editing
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

  /// Quick helper to show task form from anywhere in the app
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
}

// Extension method for easier access from any BuildContext
extension TaskBottomSheetExtension on BuildContext {
  Future<void> showAddTaskSheet({
    int? leadId,
    VoidCallback? onTaskSaved,
  }) async {
    await TaskBottomSheetUtils.showAddTaskBottomSheet(
      this,
      leadId: leadId,
      onTaskSaved: onTaskSaved,
    );
  }

  Future<void> showEditTaskSheet(
    TaskModel task, {
    VoidCallback? onTaskSaved,
  }) async {
    await TaskBottomSheetUtils.showEditTaskBottomSheet(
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
    await TaskBottomSheetUtils.showTaskForm(
      this,
      existingTask: existingTask,
      leadId: leadId,
      onTaskSaved: onTaskSaved,
    );
  }
}
