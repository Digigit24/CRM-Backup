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

            // Simple toggle for "assigned to me" mode
            _buildAssignedToMeToggle(context),

            // Filter Row
            const TaskFilterWidget(),

            // Task List - properly wrapped to prevent overflow
            const Expanded(child: TaskListWidget()),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignedToMeToggle(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.person_rounded,
            size: 20,
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          const SizedBox(width: 12),
          Text(
            'Show only tasks assigned to me',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Obx(
            () => Switch.adaptive(
              value: controller.onlyAssignedToMe.value,
              onChanged: controller.setOnlyAssignedToMe,
              activeColor: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
