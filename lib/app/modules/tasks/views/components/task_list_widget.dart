// lib/app/modules/tasks/widgets/task_list_widget.dart

import 'package:crm/app/data/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';

import '../components/task_card_widget.dart';
import '../../../../global_widgets/crm_bottom_sheet_wrapper.dart';
import '../../../../data/repositories/lead_repository.dart';

class TaskListWidget extends GetView<TaskController> {
  const TaskListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.isLoading.value) {
        return _buildLoadingState(theme);
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date section header
          _buildSectionHeader(theme, context),

          // Task list
          Expanded(child: _buildTaskList(theme, context)),
        ],
      );
    });
  }

  Widget _buildSectionHeader(ThemeData theme, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Section title
          Expanded(
            child: Text(
              controller.selectedDateFormatted,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Add task button
          GestureDetector(
            onTap: () {
              _showAddTaskBottomSheet(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: theme.primaryColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 16, color: theme.primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    'Add a new task',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(ThemeData theme, BuildContext context) {
    final tasks = controller.getTasksForDate(controller.selectedDate.value);

    if (tasks.isEmpty) {
      return _buildEmptyState(theme, context);
    }

    return RefreshIndicator(
      onRefresh: controller.refreshTasks,
      color: theme.primaryColor,
      child: ListView.builder(
        controller: controller.taskScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];

          return SlideTransition(
            position: controller.slideAnimation,
            child: FadeTransition(
              opacity: controller.fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskCardWidget(
                  task: task,
                  onTap: () {
                    _showEditTaskBottomSheet(context, task);
                  },
                  onStatusToggle: () => controller.toggleTaskStatus(task),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 64,
            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks or events',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "Add a new task" to get started',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddTaskBottomSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading tasks...',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddTaskBottomSheet(BuildContext context) async {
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
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          onTaskSaved: () {
            // Refresh tasks after saving
            controller.refreshTasks();
          },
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

  Future<void> _showEditTaskBottomSheet(
    BuildContext context,
    TaskModel task,
  ) async {
    try {
      // Get available leads for task assignment
      final leadRepository = LeadRepository();
      final leads = await leadRepository.getAllLeads();

      // Show the CrmBottomSheetWrapper for editing existing task
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          existingTask: task, // Pass the existing task for editing
          onTaskSaved: () {
            // Refresh tasks after saving
            controller.refreshTasks();
          },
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
}
