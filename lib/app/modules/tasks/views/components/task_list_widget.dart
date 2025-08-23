// lib/app/modules/tasks/views/components/task_list_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../controllers/task_controller.dart';
import '../../../../data/models/task_model.dart';

class TaskListWidget extends GetView<TaskController> {
  const TaskListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final dates = controller.availableDates;

      if (dates.isEmpty) {
        return Center(
          child: Text('No tasks yet', style: theme.textTheme.bodyMedium),
        );
      }

      return ScrollablePositionedList.builder(
        itemScrollController: controller.itemScrollController,
        itemPositionsListener: controller.itemPositionsListener,
        itemCount: dates.length,
        padding: const EdgeInsets.only(bottom: 24),
        itemBuilder: (context, index) {
          final date = dates[index];
          final tasks = controller.getTasksForDate(date); // List<TaskModel>
          return _DateSection(date: date, tasks: tasks);
        },
      );
    });
  }
}

class _DateSection extends StatelessWidget {
  const _DateSection({required this.date, required this.tasks});

  final DateTime date;
  final List<TaskModel> tasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header (date label)
          Text(
            _formatDate(date),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),

          // Tasks under this date
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 2, top: 8, bottom: 8),
              child: Text(
                'No tasks for this day',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            )
          else
            Column(children: [for (final t in tasks) _TaskTile(task: t)]),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    // e.g. "Thu, 21 Aug 2025"
    return '${_weekday(d.weekday)}, ${d.day.toString().padLeft(2, '0')} '
        '${_month(d.month)} ${d.year}';
  }

  String _weekday(int w) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][w - 1];

  String _month(int m) => const [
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
  ][m - 1];
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});
  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<TaskController>();

    final due = task.dueDate != null
        ? _formatDue(task.dueDate!)
        : 'No due date';
    final priorityColor = controller.getTaskPriorityColor(task);

    return InkWell(
      onTap: () {
        // TODO: open task details if needed
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.onSurface.withOpacity(0.06),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status checkbox
            GestureDetector(
              onTap: () => controller.toggleTaskStatus(task),
              child: Container(
                height: 22,
                width: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: task.isDone
                        ? priorityColor
                        : theme.colorScheme.onSurface.withOpacity(0.35),
                    width: 2,
                  ),
                  color: task.isDone
                      ? priorityColor.withOpacity(0.12)
                      : Colors.transparent,
                ),
                child: task.isDone
                    ? Icon(Icons.check, size: 16, color: priorityColor)
                    : null,
              ),
            ),
            const SizedBox(width: 12),

            // Main content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    task.title ?? 'Untitled',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Meta chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _Chip(text: due),
                      _Chip(text: (task.status ?? 'TODO')),
                      _Chip(
                        text: (task.priority ?? 'MEDIUM').toUpperCase(),
                        bg: priorityColor.withOpacity(0.12),
                        fg: priorityColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Menu
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                // TODO: show actions
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDue(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dd = DateTime(d.year, d.month, d.day);
    final diff = dd.difference(today).inDays;

    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    if (diff == -1) return 'Due yesterday';
    return '${dd.day.toString().padLeft(2, '0')}-'
        '${dd.month.toString().padLeft(2, '0')}-${dd.year}';
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.icon, this.bg, this.fg});
  final String text;
  final IconData? icon;
  final Color? bg;
  final Color? fg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg ?? theme.colorScheme.onSurface.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 12,
              color: fg ?? theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg ?? theme.colorScheme.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
