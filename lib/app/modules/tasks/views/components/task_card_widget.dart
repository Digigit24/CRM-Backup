// lib/app/modules/tasks/widgets/task_card_widget.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/models/task_model.dart';

class TaskCardWidget extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onStatusToggle;

  const TaskCardWidget({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getPriorityColor().withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status checkbox
            GestureDetector(
              onTap: onStatusToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: task.isDone ? _getPriorityColor() : Colors.transparent,
                  border: Border.all(color: _getPriorityColor(), width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: task.isDone
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ),

            const SizedBox(width: 12),

            // Task content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Task title
                  Text(
                    task.title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isDone
                          ? theme.textTheme.bodyMedium?.color?.withOpacity(0.5)
                          : theme.textTheme.bodyLarge?.color,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Task metadata
                  Row(
                    children: [
                      // Due date
                      if (task.dueDate != null) ...[
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: task.isOverdue
                              ? Colors.red
                              : theme.textTheme.bodySmall?.color?.withOpacity(
                                  0.6,
                                ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDueDate(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: task.isOverdue
                                ? Colors.red
                                : theme.textTheme.bodySmall?.color?.withOpacity(
                                    0.6,
                                  ),
                            fontWeight: task.isOverdue
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],

                      // Priority indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getPriorityColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          task.priorityDisplayName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getPriorityColor(),
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Task list indicator
                      if (task.description != null &&
                          task.description!.isNotEmpty) ...[
                        Text(
                          'In Admin Task List',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.5),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Checklist progress
                  if (task.hasChecklist) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 14,
                          color: theme.textTheme.bodySmall?.color?.withOpacity(
                            0.6,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${task.completedChecklistItems}/${task.totalChecklistItems} completed',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: task.checklistCompletionPercentage / 100,
                            backgroundColor: Colors.grey.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getPriorityColor(),
                            ),
                            minHeight: 3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Priority indicator dot
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _getPriorityColor(),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskModel.priorityLow:
        return Colors.green;
      case TaskModel.priorityMedium:
        return Colors.orange;
      case TaskModel.priorityHigh:
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  String _formatDueDate() {
    if (task.dueDate == null) return '';

    final now = DateTime.now();
    final dueDate = task.dueDate!;
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);

    final difference = taskDate.difference(today).inDays;

    if (difference == 0) {
      // Today - show time
      final hour = dueDate.hour;
      final minute = dueDate.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$displayHour:$minute $period';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference < 0) {
      return 'Overdue';
    } else {
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[dueDate.month - 1]} ${dueDate.day}';
    }
  }
}
