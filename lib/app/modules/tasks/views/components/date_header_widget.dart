// lib/app/modules/tasks/views/components/date_header_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

import '../../controllers/task_controller.dart';
import '../../../../core/theme/color_theme.dart';

class DateHeaderWidget extends GetView<TaskController> {
  const DateHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Obx(() {
        // When the user flings the header, snap selection to the nearest date
        return NotificationListener<UserScrollNotification>(
          onNotification: (n) {
            if (n.direction == ScrollDirection.idle) {
              final offset = controller.dateScrollController.offset;

              const chipWidth = 64.0;
              const gap = 12.0;
              const sidePadding = 20.0;

              int raw = ((offset - sidePadding) / (chipWidth + gap)).round();
              raw = raw.clamp(0, controller.availableDates.length - 1);
              final date = controller.availableDates[raw];

              // Avoid feedback if it's already selected
              final sel = controller.selectedDate.value;
              if (!_sameDay(sel, date)) {
                controller.selectDate(date, shouldScrollList: true);
              }
            }
            return false;
          },
          child: ListView.builder(
            controller: controller.dateScrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.availableDates.length,
            itemBuilder: (context, index) {
              final date = controller.availableDates[index];
              final isSelected = _sameDay(controller.selectedDate.value, date);
              final taskCount = controller.getTaskCountForDate(date);
              final overdueCount = controller.getOverdueTaskCountForDate(date);
              final isToday = _isToday(date);

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => controller.selectDate(date),
                  child: AnimatedContainer(
                    key: ValueKey<String>(
                      'date-${date.year}-${date.month}-${date.day}',
                    ),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    width: 64,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: AppColors.blueGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected
                          ? null
                          : isToday
                          ? AppColors.primary.withOpacity(0.1)
                          : theme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.primary, width: 1)
                          : Border.all(
                              color: theme.colorScheme.onSurface.withOpacity(
                                0.08,
                              ),
                            ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.3)
                              : Colors.black.withOpacity(0.04),
                          blurRadius: isSelected ? 12 : 6,
                          offset: Offset(0, isSelected ? 6 : 2),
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
                                ? Colors.white.withOpacity(0.9)
                                : isToday
                                ? AppColors.primary
                                : theme.colorScheme.onSurface.withOpacity(0.6),
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Day number
                        Text(
                          date.day.toString(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                ? AppColors.primary
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Task indicator
                        _buildTaskIndicator(
                          taskCount,
                          overdueCount,
                          isSelected,
                          isToday,
                          theme,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildTaskIndicator(
    int taskCount,
    int overdueCount,
    bool isSelected,
    bool isToday,
    ThemeData theme,
  ) {
    if (taskCount == 0) {
      return Container(
        height: 4,
        width: 4,
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.3)
              : Colors.transparent,
          shape: BoxShape.circle,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 6,
          width: taskCount > 4 ? 24 : (taskCount * 6.0).clamp(6.0, 24.0),
          decoration: BoxDecoration(
            color: overdueCount > 0
                ? AppColors.error
                : isSelected
                ? Colors.white.withOpacity(0.8)
                : isToday
                ? AppColors.primary
                : AppColors.success,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        if (taskCount > 4) ...[
          const SizedBox(width: 2),
          Text(
            '+',
            style: TextStyle(
              color: isSelected
                  ? Colors.white.withOpacity(0.8)
                  : isToday
                  ? AppColors.primary
                  : theme.colorScheme.onSurface.withOpacity(0.6),
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  String _getDayName(DateTime date) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return dayNames[date.weekday - 1];
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
