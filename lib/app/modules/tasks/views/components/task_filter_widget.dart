import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../../../../core/theme/color_theme.dart';

class TaskFilterWidget extends GetView<TaskController> {
  const TaskFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter Tasks',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: Obx(() {
              return ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildModernFilterChip(
                    context,
                    'All Tasks',
                    'all',
                    Icons.list_rounded,
                    controller.selectedFilter.value == 'all',
                    () => controller.changeFilter('all'),
                  ),
                  const SizedBox(width: 12),
                  _buildModernFilterChip(
                    context,
                    'To Do',
                    'incomplete',
                    Icons.radio_button_unchecked_rounded,
                    controller.selectedFilter.value == 'incomplete',
                    () => controller.changeFilter('incomplete'),
                  ),
                  const SizedBox(width: 12),
                  _buildModernFilterChip(
                    context,
                    'High Priority',
                    'high_priority',
                    Icons.priority_high_rounded,
                    controller.selectedFilter.value == 'high_priority',
                    () => controller.changeFilter('high_priority'),
                  ),
                  const SizedBox(width: 12),
                  _buildModernFilterChip(
                    context,
                    'Overdue',
                    'overdue',
                    Icons.warning_rounded,
                    controller.selectedFilter.value == 'overdue',
                    () => controller.changeFilter('overdue'),
                  ),
                  const SizedBox(width: 12),
                  _buildModernFilterChip(
                    context,
                    'Assigned to Me',
                    'assigned_to_me',
                    Icons.person_rounded,
                    controller.onlyAssignedToMe.value,
                    () => controller.setOnlyAssignedToMe(
                      !controller.onlyAssignedToMe.value,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildModernFilterChip(
    BuildContext context,
    String label,
    String filterValue,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: AppColors.blueGradient)
              : null,
          color: isSelected ? null : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : theme.colorScheme.onSurface.withOpacity(0.1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Colors.white
                  : theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
