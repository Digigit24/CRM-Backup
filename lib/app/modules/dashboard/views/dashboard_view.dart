// lib/app/modules/dashboard/views/dashboard_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../data/models/lead_model.dart';
import '../../../global_widgets/custom_app_drawer.dart';
import '../../../global_widgets/custom_header.dart';
import '../../../core/utils/crm_bottom_sheet_utils.dart'; // Updated import
import 'lead_list_item.dart';
import '../controllers/dashboard_controller.dart';
import '../../auth/bindings/auth_binding.dart';
import '../../auth/views/login_view.dart';
import '../../../global_widgets/drag_handle.dart';

class DashboardView extends GetView<DashboardController> {
  DashboardView({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthService>();
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: CustomAppDrawer(
        userName: auth.user?.email?.split('@')[0] ?? 'User',
        userRole: 'Sales Manager',
        selectedIndex: 0,
        onItemSelected: _handleDrawerNavigation,
      ),
      body: Column(
        children: [
          CustomHeader(
            name: auth.user?.email?.split('@')[0] ?? 'User',
            subtitle: 'Welcome to your dashboard',
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            onLogoutTap: _handleLogout,
          ),
          Expanded(child: Obx(() => _buildBody(context))),
        ],
      ),
      // Add floating action button for adding new leads
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showLeadFormBottomSheet(context),
        child: const Icon(Icons.add),
        tooltip: 'Add New Lead',
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading && controller.leads.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error != null && controller.leads.isEmpty) {
      return _buildErrorState(context);
    }

    return RefreshIndicator(
      onRefresh: controller.refreshLeads,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildStatisticsSection(context)),
          SliverToBoxAdapter(child: _buildSearchAndFilters(context)),
          _buildLeadsList(context),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red.withOpacity(0.6),
          ),
          const SizedBox(height: 16),
          Text('Error loading leads', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            controller.error!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: controller.refreshLeads,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Total Leads',
                            controller.totalLeads.toString(),
                            Icons.people_outline,
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'High Priority',
                            controller.highPriorityLeads.toString(),
                            Icons.priority_high,
                            Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Total Value',
                            '₹${controller.totalValue.toStringAsFixed(0)}',
                            Icons.attach_money,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'This Month',
                            controller.leadsThisMonth.toString(),
                            Icons.calendar_today,
                            Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Total Leads',
                        controller.totalLeads.toString(),
                        Icons.people_outline,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'High Priority',
                        controller.highPriorityLeads.toString(),
                        Icons.priority_high,
                        Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'Total Value',
                        '₹${controller.totalValue.toStringAsFixed(0)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        'This Month',
                        controller.leadsThisMonth.toString(),
                        Icons.calendar_today,
                        Colors.orange,
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 12),
          TextField(
            onChanged: controller.searchLeads,
            decoration: InputDecoration(
              hintText: 'Search leads...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => controller.searchLeads(''),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  _buildFilterChip(
                    context,
                    'All',
                    controller.selectedPriority == null,
                    () => controller.filterByPriority(null),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    context,
                    'High Priority',
                    controller.selectedPriority == 'high',
                    () => controller.filterByPriority('high'),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    context,
                    'Medium Priority',
                    controller.selectedPriority == 'medium',
                    () => controller.filterByPriority('medium'),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    context,
                    'Low Priority',
                    controller.selectedPriority == 'low',
                    () => controller.filterByPriority('low'),
                  ),
                  const SizedBox(width: 8),
                  if (controller.searchQuery.isNotEmpty ||
                      controller.selectedPriority != null ||
                      controller.selectedStatus != null)
                    TextButton.icon(
                      onPressed: controller.clearFilters,
                      icon: const Icon(Icons.clear_all, size: 16),
                      label: const Text('Clear'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                    ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withOpacity(0.2),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildLeadsList(BuildContext context) {
    if (controller.filteredLeads.isEmpty) {
      return SliverFillRemaining(child: _buildEmptyState(context));
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverReorderableList(
        itemCount: controller.filteredLeads.length,
        onReorder: (oldIndex, newIndex) =>
            controller.reorderFiltered(oldIndex, newIndex),
        itemBuilder: (context, index) {
          final lead = controller.filteredLeads[index];
          return KeyedSubtree(
            key: ValueKey(lead.id),
            child: LeadListItem(
              key: ValueKey('lead_item_${lead.id}'),
              lead: lead,
              onTap: () => Get.toNamed(Routes.LEAD_DETAIL, arguments: lead),
              onEdit: () => _showLeadFormBottomSheet(context, lead: lead),
              priorityColor: _getPriorityColor(lead.priority),
              statusColor: _getStatusColor(lead.statusId),
              formatCurrency: _formatCurrency,
              getRelativeTime: _getRelativeTime,
              leading: DragHandle(index: index),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final hasFilters =
        controller.searchQuery.isNotEmpty ||
        controller.selectedPriority != null ||
        controller.selectedStatus != null;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.people_outline,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No leads match your filters' : 'No leads yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try adjusting your search or filters'
                : 'Add your first lead to get started',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 24),
          if (hasFilters)
            TextButton(
              onPressed: controller.clearFilters,
              child: const Text('Clear Filters'),
            )
          else
            ElevatedButton.icon(
              onPressed: () => _showLeadFormBottomSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Lead'),
            ),
        ],
      ),
    );
  }

  // Helper Methods - SIMPLIFIED WITH EXTENSION METHODS
  void _showLeadFormBottomSheet(BuildContext context, {LeadModel? lead}) {
    // Super simple - just use the extension method!
    context.showLeadForm(
      existingLead: lead,
      onLeadSaved: () => controller.refreshLeads(),
    );
  }

  Future<void> _handleLogout() async {
    final auth = Get.find<AuthService>();
    await auth.signOut();
    Get.offAll(() => const LoginView(), binding: AuthBinding());
  }

  void _handleDrawerNavigation(int index) {
    switch (index) {
      case 0:
        // Dashboard - already here
        break;
      case 1:
        // Kanban Board
        Get.toNamed('/kanban');
        break;
      case 2:
        // Tasks
        Get.toNamed('/tasks');
        break;
      case 3:
        // Finance
        Get.snackbar(
          'Finance',
          'Finance feature coming soon',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.1),
          colorText: Colors.orange,
          icon: const Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.orange,
          ),
          duration: const Duration(seconds: 2),
        );
        break;
      case 6:
        // Settings - handled by drawer itself
        break;
      default:
        // Other items handled by drawer
        break;
    }
  }

  Color _getPriorityColor(String priority) {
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

  Color _getStatusColor(int statusId) {
    switch (statusId) {
      case 1:
        return Colors.blue; // New
      case 2:
        return Colors.orange; // Contacted
      case 3:
        return Colors.purple; // Qualified
      case 4:
        return Colors.green; // Closed Won
      case 5:
        return Colors.red; // Closed Lost
      default:
        return Colors.grey;
    }
  }

  String _formatCurrency(double amount) {
    if (amount >= 1000000) {
      return '₹${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return '₹${amount.toStringAsFixed(0)}';
    }
  }

  String _getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
