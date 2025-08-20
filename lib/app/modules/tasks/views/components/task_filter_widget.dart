// lib/app/modules/tasks/widgets/task_filter_widget.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';

class TaskFilterWidget extends GetView<TaskController> {
  const TaskFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Obx(() {
        return Row(
          children: [
            // Filter chips
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All', 'all', Icons.list_rounded, theme),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'Overdue',
                      'overdue',
                      Icons.warning_rounded,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'High Priority',
                      'high_priority',
                      Icons.priority_high_rounded,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'Incomplete',
                      'incomplete',
                      Icons.radio_button_unchecked,
                      theme,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFilterChip(
    String label,
    String filterValue,
    IconData icon,
    ThemeData theme,
  ) {
    final isSelected = controller.selectedFilter.value == filterValue;

    return GestureDetector(
      onTap: () => controller.changeFilter(filterValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor : theme.cardColor,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected
                ? theme.primaryColor
                : theme.dividerColor.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Colors.white
                  : theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? Colors.white
                    : theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
