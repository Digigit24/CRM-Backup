// lib/app/modules/tasks/views/task_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/global_widgets/custom_header.dart';
import 'package:crm/app/global_widgets/custom_app_drawer.dart';
import '../controllers/task_controller.dart';
import './components/date_header_widget.dart';
import './components/task_list_widget.dart';
import './components/task_filter_widget.dart';

class TaskView extends GetView<TaskController> {
  const TaskView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: CustomAppDrawer(
        userName: 'User',
        userRole: 'Member',
        selectedIndex: 2, // Tasks
        onItemSelected: (index) {
          // TODO: integrate with main shell/tab switch if needed
          Get.back();
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header with menu button opening drawer
            Builder(
              builder: (ctx) => CustomHeader(
                name: 'User',
                subtitle: 'My Work',
                onMenuTap: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),

            // Date Header
            DateHeaderWidget(),

            // Filter Row
            const TaskFilterWidget(),

            // Debug Panel
            _DebugTasksPanel(),

            // Task List
            const Expanded(child: TaskListWidget()),
          ],
        ),
      ),
    );
  }

  // Deprecated: inline app bar replaced by CustomHeader
}

class _DebugTasksPanel extends GetView<TaskController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(
        () => Card(
          color: theme.cardColor,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bug_report, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Debug: Task Fetch',
                      style: theme.textTheme.titleSmall,
                    ),
                    const Spacer(),
                    Switch.adaptive(
                      value: controller.onlyAssignedToMe.value,
                      onChanged: controller.setOnlyAssignedToMe,
                      activeColor: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      controller.onlyAssignedToMe.value
                          ? 'Assigned to me'
                          : 'All tasks',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _chip(theme, 'Fetched: ${controller.lastFetchCount.value}'),
                    _chip(
                      theme,
                      'Selected: ${controller.selectedDateFormatted}',
                    ),
                    _chip(theme, 'Filter: ${controller.selectedFilter.value}'),
                  ],
                ),
                if (controller.lastError.value.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Error: ${controller.lastError.value}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: controller.refreshTasks,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reload'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(ThemeData theme, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color:
            theme.chipTheme.backgroundColor ??
            theme.hoverColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: theme.textTheme.bodySmall),
    );
  }
}
