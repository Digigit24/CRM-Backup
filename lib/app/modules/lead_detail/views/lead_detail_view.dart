// lib/app/modules/lead_detail/views/lead_detail_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:crm/app/data/models/lead_model.dart';
import 'package:crm/app/data/models/lead_activity_model.dart';
import 'package:crm/app/data/models/task_model.dart';
import 'package:crm/app/data/repositories/lead_repository.dart';
import 'package:crm/app/data/repositories/lead_activity_repository.dart';
import 'package:crm/app/data/repositories/task_repository.dart';

class LeadDetailController extends GetxController
    with GetTickerProviderStateMixin {
  final LeadRepository _leadRepository = LeadRepository();
  final LeadActivityRepository _activityRepository = LeadActivityRepository();
  final TaskRepository _taskRepository = TaskRepository();

  late TabController tabController;

  // Reactive variables
  final Rx<LeadModel?> lead = Rx<LeadModel?>(null);
  final RxList<LeadActivityModel> activities = <LeadActivityModel>[].obs;
  final RxList<TaskModel> tasks = <TaskModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingActivities = false.obs;
  final RxBool isLoadingTasks = false.obs;
  final RxString selectedTab = 'overview'.obs;

  // Summary data
  final Rx<ActivitySummary?> activitySummary = Rx<ActivitySummary?>(null);
  final Rx<TaskSummary?> taskSummary = Rx<TaskSummary?>(null);

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(() {
      final tabNames = ['overview', 'activities', 'tasks', 'info'];
      selectedTab.value = tabNames[tabController.index];
    });

    // Get lead ID from arguments
    final leadId = Get.arguments as int?;
    if (leadId != null) {
      loadLeadData(leadId);
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  Future<void> loadLeadData(int leadId) async {
    try {
      isLoading.value = true;

      // Load lead details
      final leadData = await _leadRepository.getLeadById(leadId);
      if (leadData != null) {
        lead.value = leadData;

        // Load additional data in parallel
        await Future.wait([loadActivities(leadId), loadTasks(leadId)]);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load lead data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadActivities(int leadId) async {
    try {
      isLoadingActivities.value = true;
      final activitiesData = await _activityRepository.getActivitiesByLeadId(
        leadId,
      );
      activities.assignAll(activitiesData);

      // Load activity summary
      final summary = await _activityRepository.getActivitySummaryByLeadId(
        leadId,
      );
      activitySummary.value = summary;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load activities: $e');
    } finally {
      isLoadingActivities.value = false;
    }
  }

  Future<void> loadTasks(int leadId) async {
    try {
      isLoadingTasks.value = true;
      final tasksData = await _taskRepository.getTasksByLeadId(leadId);
      tasks.assignAll(tasksData);

      // Load task summary
      final summary = await _taskRepository.getTaskSummaryByLeadId(leadId);
      taskSummary.value = summary as TaskSummary?;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load tasks: $e');
    } finally {
      isLoadingTasks.value = false;
    }
  }

  Future<void> refreshData() async {
    if (lead.value != null) {
      await loadLeadData(lead.value!.id);
    }
  }

  String formatCurrency(double? amount, String currency) {
    if (amount == null) return 'Not set';
    return NumberFormat.currency(
      symbol: currency == 'INR' ? '₹' : currency,
    ).format(amount);
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Not set';
    return DateFormat('MMM dd, yyyy').format(date);
  }

  String formatDateTime(DateTime? date) {
    if (date == null) return 'Not set';
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }

  Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'todo':
        return Colors.grey;
      case 'in_progress':
        return Colors.blue;
      case 'done':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getActivityIcon(String activityType) {
    switch (activityType) {
      case LeadActivityModel.typeCall:
        return Icons.phone;
      case LeadActivityModel.typeEmail:
        return Icons.email;
      case LeadActivityModel.typeMeeting:
        return Icons.groups;
      case LeadActivityModel.typeNote:
        return Icons.note;
      case LeadActivityModel.typeTask:
        return Icons.task;
      case LeadActivityModel.typeSms:
        return Icons.sms;
      case LeadActivityModel.typeWhatsapp:
        return Icons.chat;
      default:
        return Icons.access_time;
    }
  }
}

class LeadDetailView extends GetView<LeadDetailController> {
  const LeadDetailView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF6C5CE7)),
          );
        }

        if (controller.lead.value == null) {
          return const Center(
            child: Text(
              'Lead not found',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          );
        }

        final lead = controller.lead.value!;

        return CustomScrollView(
          slivers: [
            // Custom App Bar with Lead Info
            SliverAppBar(
              expandedHeight: 280,
              floating: false,
              pinned: true,
              backgroundColor: const Color(0xFF0A0E1A),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6C5CE7), Color(0xFF00CEC9)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 60),
                          // Lead Avatar and Name
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                child: Text(
                                  (lead.name?.isNotEmpty == true
                                      ? lead.name![0].toUpperCase()
                                      : lead.phone.isNotEmpty
                                      ? lead.phone[0]
                                      : '?'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lead.name ?? 'Unnamed Lead',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (lead.company?.isNotEmpty == true)
                                      Text(
                                        lead.company!,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 16,
                                        ),
                                      ),
                                    if (lead.title?.isNotEmpty == true)
                                      Text(
                                        lead.title!,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 14,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Priority and Value
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: controller
                                      .getPriorityColor(lead.priority)
                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: controller.getPriorityColor(
                                      lead.priority,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  '${lead.priority.toUpperCase()} PRIORITY',
                                  style: TextStyle(
                                    color: controller.getPriorityColor(
                                      lead.priority,
                                    ),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (lead.valueAmount != null &&
                                  lead.valueAmount! > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.green),
                                  ),
                                  child: Text(
                                    controller.formatCurrency(
                                      lead.valueAmount,
                                      lead.valueCurrency,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Contact Actions
                          Row(
                            children: [
                              if (lead.phone.isNotEmpty)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      // TODO: Implement call functionality
                                    },
                                    icon: const Icon(Icons.phone, size: 18),
                                    label: const Text('Call'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white.withOpacity(
                                        0.2,
                                      ),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                  ),
                                ),
                              if (lead.phone.isNotEmpty &&
                                  lead.email?.isNotEmpty == true)
                                const SizedBox(width: 12),
                              if (lead.email?.isNotEmpty == true)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      // TODO: Implement email functionality
                                    },
                                    icon: const Icon(Icons.email, size: 18),
                                    label: const Text('Email'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white.withOpacity(
                                        0.2,
                                      ),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              bottom: TabBar(
                controller: controller.tabController,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Activities'),
                  Tab(text: 'Tasks'),
                  Tab(text: 'Info'),
                ],
                indicatorColor: const Color(0xFF6C5CE7),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
              ),
            ),
            // Tab Content
            SliverFillRemaining(
              child: TabBarView(
                controller: controller.tabController,
                children: [
                  _buildOverviewTab(),
                  _buildActivitiesTab(),
                  _buildTasksTab(),
                  _buildInfoTab(),
                ],
              ),
            ),
          ],
        );
      }),
      floatingActionButton: Obx(() {
        switch (controller.selectedTab.value) {
          case 'activities':
            return FloatingActionButton(
              onPressed: () {
                // TODO: Add activity
              },
              backgroundColor: const Color(0xFF6C5CE7),
              child: const Icon(Icons.add),
            );
          case 'tasks':
            return FloatingActionButton(
              onPressed: () {
                // TODO: Add task
              },
              backgroundColor: const Color(0xFF6C5CE7),
              child: const Icon(Icons.add_task),
            );
          default:
            return const SizedBox.shrink();
        }
      }),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Stats
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Activities',
                  value:
                      '${controller.activitySummary.value?.totalActivities ?? 0}',
                  icon: Icons.access_time,
                  color: const Color(0xFF6C5CE7),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Tasks',
                  value: '${controller.taskSummary.value?.totalTasks ?? 0}',
                  icon: Icons.task_alt,
                  color: const Color(0xFF00CEC9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Recent Activities
          _buildSectionCard(
            title: 'Recent Activities',
            child: Obx(() {
              if (controller.isLoadingActivities.value) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6C5CE7)),
                );
              }

              final recentActivities = controller.activities.take(3).toList();
              if (recentActivities.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No activities yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return Column(
                children: recentActivities.map((activity) {
                  return _buildActivityItem(activity, isCompact: true);
                }).toList(),
              );
            }),
          ),

          const SizedBox(height: 20),

          // Upcoming Tasks
          _buildSectionCard(
            title: 'Upcoming Tasks',
            child: Obx(() {
              if (controller.isLoadingTasks.value) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6C5CE7)),
                );
              }

              final upcomingTasks = controller.tasks
                  .where((task) => task.status != TaskModel.statusDone)
                  .take(3)
                  .toList();

              if (upcomingTasks.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No pending tasks',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return Column(
                children: upcomingTasks.map((task) {
                  return _buildTaskItem(task, isCompact: true);
                }).toList(),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesTab() {
    return RefreshIndicator(
      onRefresh: controller.refreshData,
      color: const Color(0xFF6C5CE7),
      backgroundColor: const Color(0xFF1E1E2E),
      child: Obx(() {
        if (controller.isLoadingActivities.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF6C5CE7)),
          );
        }

        if (controller.activities.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timeline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No activities yet',
                  style: TextStyle(color: Colors.grey, fontSize: 18),
                ),
                Text(
                  'Start engaging with this lead',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: controller.activities.length,
          itemBuilder: (context, index) {
            return _buildActivityItem(controller.activities[index]);
          },
        );
      }),
    );
  }

  Widget _buildTasksTab() {
    return RefreshIndicator(
      onRefresh: controller.refreshData,
      color: const Color(0xFF6C5CE7),
      backgroundColor: const Color(0xFF1E1E2E),
      child: Obx(() {
        if (controller.isLoadingTasks.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF6C5CE7)),
          );
        }

        if (controller.tasks.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.task_alt, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No tasks yet',
                  style: TextStyle(color: Colors.grey, fontSize: 18),
                ),
                Text(
                  'Create tasks to track progress',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          );
        }

        // Group tasks by status
        final todoTasks = controller.tasks
            .where((t) => t.status == TaskModel.statusTodo)
            .toList();
        final inProgressTasks = controller.tasks
            .where((t) => t.status == TaskModel.statusInProgress)
            .toList();
        final doneTasks = controller.tasks
            .where((t) => t.status == TaskModel.statusDone)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              if (todoTasks.isNotEmpty) ...[
                _buildTaskSection('To Do', todoTasks, Colors.grey),
                const SizedBox(height: 20),
              ],
              if (inProgressTasks.isNotEmpty) ...[
                _buildTaskSection('In Progress', inProgressTasks, Colors.blue),
                const SizedBox(height: 20),
              ],
              if (doneTasks.isNotEmpty) ...[
                _buildTaskSection('Completed', doneTasks, Colors.green),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final lead = controller.lead.value!;
        return Column(
          children: [
            // Contact Information
            _buildSectionCard(
              title: 'Contact Information',
              child: Column(
                children: [
                  _buildInfoRow('Phone', lead.phone, Icons.phone),
                  if (lead.email?.isNotEmpty == true)
                    _buildInfoRow('Email', lead.email!, Icons.email),
                  if (lead.company?.isNotEmpty == true)
                    _buildInfoRow('Company', lead.company!, Icons.business),
                  if (lead.title?.isNotEmpty == true)
                    _buildInfoRow('Title', lead.title!, Icons.work),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Location Information
            if (lead.city?.isNotEmpty == true ||
                lead.state?.isNotEmpty == true ||
                lead.country?.isNotEmpty == true)
              _buildSectionCard(
                title: 'Location',
                child: Column(
                  children: [
                    if (lead.city?.isNotEmpty == true)
                      _buildInfoRow('City', lead.city!, Icons.location_city),
                    if (lead.state?.isNotEmpty == true)
                      _buildInfoRow('State', lead.state!, Icons.map),
                    if (lead.country?.isNotEmpty == true)
                      _buildInfoRow('Country', lead.country!, Icons.public),
                    if (lead.postalCode?.isNotEmpty == true)
                      _buildInfoRow(
                        'Postal Code',
                        lead.postalCode!,
                        Icons.markunread_mailbox,
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Lead Details
            _buildSectionCard(
              title: 'Lead Details',
              child: Column(
                children: [
                  _buildInfoRow(
                    'Priority',
                    lead.priority.toUpperCase(),
                    Icons.priority_high,
                    valueColor: controller.getPriorityColor(lead.priority),
                  ),
                  _buildInfoRow(
                    'Value',
                    controller.formatCurrency(
                      lead.valueAmount,
                      lead.valueCurrency,
                    ),
                    Icons.attach_money,
                  ),
                  if (lead.source?.isNotEmpty == true)
                    _buildInfoRow('Source', lead.source!, Icons.source),
                  if (lead.ownerUserId?.isNotEmpty == true)
                    _buildInfoRow('Owner', lead.ownerUserId!, Icons.person),
                  if (lead.lastContactedAt != null)
                    _buildInfoRow(
                      'Last Contacted',
                      controller.formatDateTime(lead.lastContactedAt),
                      Icons.schedule,
                    ),
                  if (lead.nextFollowUpAt != null)
                    _buildInfoRow(
                      'Next Follow-up',
                      controller.formatDateTime(lead.nextFollowUpAt),
                      Icons.event,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Notes
            if (lead.notes?.isNotEmpty == true)
              _buildSectionCard(
                title: 'Notes',
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    lead.notes!,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Timestamps
            _buildSectionCard(
              title: 'Timeline',
              child: Column(
                children: [
                  _buildInfoRow(
                    'Created',
                    controller.formatDateTime(lead.createdAt),
                    Icons.add_circle,
                  ),
                  _buildInfoRow(
                    'Updated',
                    controller.formatDateTime(lead.updatedAt),
                    Icons.update,
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    LeadActivityModel activity, {
    bool isCompact = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: isCompact ? 8 : 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF6C5CE7).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              controller.getActivityIcon(activity.activityType),
              color: const Color(0xFF6C5CE7),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.activityType.replaceAll('_', ' ').toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF6C5CE7),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.content,
                  style: const TextStyle(color: Colors.white),
                  maxLines: isCompact ? 1 : 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  controller.formatDateTime(activity.createdAt),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          if (activity.hasFollowUp)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: activity.isFollowUpOverdue ? Colors.red : Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                activity.isFollowUpOverdue ? 'OVERDUE' : 'FOLLOW UP',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(TaskModel task, {bool isCompact = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: isCompact ? 8 : 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: controller.getStatusColor(task.status),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          color: task.status == TaskModel.statusDone
                              ? Colors.grey
                              : Colors.white,
                          decoration: task.status == TaskModel.statusDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: isCompact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: controller
                            .getPriorityColor(task.priority)
                            .withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: controller.getPriorityColor(task.priority),
                        ),
                      ),
                      child: Text(
                        task.priority.toUpperCase(),
                        style: TextStyle(
                          color: controller.getPriorityColor(task.priority),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isCompact && task.description?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    task.description!,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      task.status.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        color: controller.getStatusColor(task.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (task.dueDate != null) ...[
                      const SizedBox(width: 12),
                      Icon(
                        Icons.schedule,
                        color: task.isOverdue ? Colors.red : Colors.grey,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        controller.formatDate(task.dueDate),
                        style: TextStyle(
                          color: task.isOverdue ? Colors.red : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskSection(String title, List<TaskModel> tasks, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$title (${tasks.length})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            child: Column(
              children: tasks.map((task) => _buildTaskItem(task)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF6C5CE7).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: const Color(0xFF6C5CE7), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor ?? Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Additional helper classes for TaskModel if not already defined
class TaskSummary {
  final int totalTasks;
  final int todoTasks;
  final int inProgressTasks;
  final int doneTasks;
  final int overdueTasks;
  final int dueSoonTasks;
  final Map<String, int> tasksByPriority;
  final Map<String, int> tasksByStatus;
  final TaskModel? lastUpdatedTask;
  final double completionPercentage;

  TaskSummary({
    required this.totalTasks,
    required this.todoTasks,
    required this.inProgressTasks,
    required this.doneTasks,
    required this.overdueTasks,
    required this.dueSoonTasks,
    required this.tasksByPriority,
    required this.tasksByStatus,
    this.lastUpdatedTask,
    required this.completionPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'total_tasks': totalTasks,
      'todo_tasks': todoTasks,
      'in_progress_tasks': inProgressTasks,
      'done_tasks': doneTasks,
      'overdue_tasks': overdueTasks,
      'due_soon_tasks': dueSoonTasks,
      'tasks_by_priority': tasksByPriority,
      'tasks_by_status': tasksByStatus,
      'last_updated_task': lastUpdatedTask?.toJson(),
      'completion_percentage': completionPercentage,
    };
  }
}

// TaskModel constants and helper methods if not already defined in your model
extension TaskModelExtension on TaskModel {
  static const String statusTodo = 'todo';
  static const String statusInProgress = 'in_progress';
  static const String statusDone = 'done';

  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';

  bool get isOverdue {
    return dueDate != null &&
        status != statusDone &&
        dueDate!.isBefore(DateTime.now());
  }

  bool get isDueSoon {
    if (dueDate == null || status == statusDone) return false;
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    return dueDate!.isAfter(now) && dueDate!.isBefore(tomorrow);
  }
}

// ChecklistItem class if not already defined in your TaskModel
class ChecklistItem {
  final String text;
  final bool done;

  ChecklistItem({required this.text, this.done = false});

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      text: json['text'] as String,
      done: json['done'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'done': done};
  }
}

// Controller binding class
class LeadDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeadDetailController>(() => LeadDetailController());
  }
}
