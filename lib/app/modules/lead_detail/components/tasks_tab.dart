// lib/app/modules/lead_detail/components/tasks_tab.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';
import 'package:crm/app/data/models/task_model.dart';
import 'package:intl/intl.dart';

class TasksTab extends GetView<LeadDetailController> {
  const TasksTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tasks = controller.tasks;

      if (tasks.isEmpty) {
        return _buildEmptyState();
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Summary Stats
            _buildTaskStats(),

            const SizedBox(height: 20),

            // Tasks List
            ...tasks.map((task) => _buildTaskCard(task, context)).toList(),
          ],
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first task to get started',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskStats() {
    final todoCount = controller.getTaskCountByStatus(TaskModel.statusTodo);
    final inProgressCount = controller.getTaskCountByStatus(
      TaskModel.statusInProgress,
    );
    final doneCount = controller.getTaskCountByStatus(TaskModel.statusDone);
    final overdueCount = controller.overdueTasksCount;

    return Row(
      children: [
        Expanded(
          child: _buildStatChip(
            label: 'To Do',
            count: todoCount,
            color: Colors.grey,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(
            label: 'In Progress',
            count: inProgressCount,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(
            label: 'Done',
            count: doneCount,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(
            label: 'Overdue',
            count: overdueCount,
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildStatChip({
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task, BuildContext context) {
    final isOverdue =
        task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now()) &&
        task.status != TaskModel.statusDone;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isOverdue
            ? Border.all(color: Colors.red[300]!, width: 1)
            : Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Task Header
          Row(
            children: [
              // Status Indicator
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getStatusColor(task.status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              // Task Title
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    decoration: task.status == TaskModel.statusDone
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              // Priority Badge
              _buildPriorityBadge(task.priority),
            ],
          ),

          if (task.description != null && task.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              task.description!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Task Info Row
          Row(
            children: [
              // Due Date
              if (task.dueDate != null) ...[
                Icon(
                  Icons.schedule,
                  size: 14,
                  color: isOverdue ? Colors.red[600] : Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, hh:mm a').format(task.dueDate!),
                  style: TextStyle(
                    fontSize: 12,
                    color: isOverdue ? Colors.red[600] : Colors.grey[600],
                    fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const SizedBox(width: 16),
              ],

              // Attachments
              if (task.attachmentsCount > 0) ...[
                Icon(Icons.attach_file, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  '${task.attachmentsCount}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(width: 16),
              ],

              const Spacer(),

              // Status Dropdown
              _buildStatusDropdown(task),
            ],
          ),

          // Checklist
          if (task.checklist != null && task.checklist!.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...task.checklist!.map((item) => _buildChecklistItem(task, item)),
          ],
        ],
      ),
    );
  }

  Widget _buildPriorityBadge(String priority) {
    Color color;
    switch (priority) {
      case TaskModel.priorityHigh:
        color = Colors.red;
        break;
      case TaskModel.priorityMedium:
        color = Colors.orange;
        break;
      case TaskModel.priorityLow:
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        _getPriorityDisplayName(priority),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(TaskModel task) {
    final currentStatus = task.status;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: _getStatusColor(currentStatus).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: _getStatusColor(currentStatus).withOpacity(0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentStatus,
          isDense: true,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _getStatusColor(currentStatus),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: _getStatusColor(currentStatus),
          ),
          items:
              [
                TaskModel.statusTodo,
                TaskModel.statusInProgress,
                TaskModel.statusDone,
              ].map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_getStatusDisplayName(status)),
                );
              }).toList(),
          onChanged: (newStatus) {
            if (newStatus != null && newStatus != task.status) {
              controller.updateTaskStatus(task.id, newStatus);
            }
          },
        ),
      ),
    );
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case TaskModel.statusTodo:
        return 'To Do';
      case TaskModel.statusInProgress:
        return 'In Progress';
      case TaskModel.statusDone:
        return 'Done';
      default:
        return status;
    }
  }

  String _getPriorityDisplayName(String priority) {
    switch (priority) {
      case TaskModel.priorityLow:
        return 'Low';
      case TaskModel.priorityMedium:
        return 'Medium';
      case TaskModel.priorityHigh:
        return 'High';
      default:
        return priority;
    }
  }

  Widget _buildChecklistItem(TaskModel task, ChecklistItem item) {
    final itemIndex = task.checklist?.indexOf(item) ?? -1;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: item.done,
              onChanged: (value) {
                if (value != null && itemIndex >= 0) {
                  controller.toggleChecklistItem(task.id, itemIndex, value);
                }
              },
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                decoration: item.done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case TaskModel.statusTodo:
        return Colors.grey;
      case TaskModel.statusInProgress:
        return Colors.blue;
      case TaskModel.statusDone:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
