// lib/app/modules/tasks/widgets/date_header_widget.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';

class DateHeaderWidget extends GetView<TaskController> {
  const DateHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Obx(() {
        return ListView.builder(
          controller: controller.dateScrollController,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.availableDates.length,
          itemBuilder: (context, index) {
            final date = controller.availableDates[index];
            final isSelected =
                controller.selectedDate.value.year == date.year &&
                controller.selectedDate.value.month == date.month &&
                controller.selectedDate.value.day == date.day;
            final taskCount = controller.getTaskCountForDate(date);
            final overdueCount = controller.getOverdueTaskCountForDate(date);

            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => controller.selectDate(date),
                child: AnimatedContainer(
                  key: ValueKey<String>('date-${date.year}-${date.month}-${date.day}'),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  width: 70,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? theme.colorScheme.primary.withOpacity(0.3)
                            : Colors.black.withOpacity(0.05),
                        blurRadius: isSelected ? 15 : 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Day name
                      Text(
                        _getDayName(date),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isSelected
                              ? Colors.white.withOpacity(0.85)
                              : theme.textTheme.bodySmall?.color?.withOpacity(
                                  0.6,
                                ),
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Day number
                      Text(
                        date.day.toString(),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: isSelected
                              ? Colors.white
                              : theme.textTheme.displaySmall?.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Task indicator
                      if (taskCount > 0) ...[
                        Container(
                          height: 6,
                          width: taskCount > 5 ? 30 : taskCount * 6.0,
                          decoration: BoxDecoration(
                            color: overdueCount > 0
                                ? Colors.red
                                : isSelected
                                    ? Colors.white.withOpacity(0.7)
                                    : theme.colorScheme.primary.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  String _getDayName(DateTime date) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return dayNames[date.weekday - 1];
  }
}
