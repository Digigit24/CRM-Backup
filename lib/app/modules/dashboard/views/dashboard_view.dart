import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../data/models/lead_model.dart';
import '../../../global_widgets/custom_app_drawer.dart';
import '../../../global_widgets/custom_header.dart';
import '../../../core/utils/crm_bottom_sheet_utils.dart';
import 'lead_list_item.dart';
import '../controllers/dashboard_controller.dart';
import '../../auth/bindings/auth_binding.dart';
import '../../auth/views/login_view.dart';
import '../../../global_widgets/drag_handle.dart';
import '../../../core/theme/color_theme.dart';
import '../../../global_widgets/global_bottom_sheet_handler.dart';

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
          _buildModernHeader(context, auth),
          Expanded(child: Obx(() => _buildBody(context))),
        ],
      ),
      floatingActionButton: _buildModernFAB(context),
    );
  }

  Widget _buildModernHeader(BuildContext context, AuthService auth) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.darkBackground, AppColors.darkCard]
              : [AppColors.lightBackground, AppColors.gray50],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _scaffoldKey.currentState?.openDrawer(),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.menu_rounded,
                    color: theme.colorScheme.onSurface,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good morning',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      auth.user?.email?.split('@')[0] ?? 'User',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _handleLogout,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withOpacity(0.2)),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernFAB(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.blueGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => _showLeadFormBottomSheet(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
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
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildModernStatistics(context)),
          SliverToBoxAdapter(child: _buildSearchAndFilters(context)),
          _buildLeadsList(context),
        ],
      ),
    );
  }

  Widget _buildModernStatistics(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Overview',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16), // Reduced from 20
          // Reduced spacing and optimized layout
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main featured card (Total Value) - takes 60% width
              Expanded(flex: 3, child: _buildFeaturedEarningsCard(context)),
              const SizedBox(width: 12), // Reduced from 16
              // Two smaller metric cards on the right - takes 40% width
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildMetricCard(
                      context,
                      'Rank',
                      controller.totalLeads > 0
                          ? '${(controller.totalLeads * 2.3).toInt()}'
                          : '0',
                      'In top 30%',
                      AppColors.blueGradient,
                    ),
                    const SizedBox(height: 10), // Gap between cards
                    _buildMetricCard(
                      context,
                      'Projects',
                      controller.highPriorityLeads.toString(),
                      '${controller.totalLeads} total leads',
                      AppColors.purpleGradient,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedEarningsCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 130, // Reduced from 150
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18), // Slightly reduced
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            // Top section - darker shade
            Container(
              height: 42, // Reduced from 50
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ), // Optimized padding
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [AppColors.gray700, AppColors.gray600]
                      : [const Color(0xFFE6B17A), const Color(0xFFD4A574)],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Portfolio Value',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.white70 : Colors.black87,
                      fontWeight: FontWeight.w500,
                      fontSize: 13, // Slightly smaller
                    ),
                  ),
                  Text(
                    '${DateTime.now().month}/${DateTime.now().year.toString().substring(2)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontWeight: FontWeight.w500,
                      fontSize: 11, // Slightly smaller
                    ),
                  ),
                ],
              ),
            ),
            // Bottom section - lighter shade
            Container(
              height: 88, // Reduced from 100
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ), // Optimized padding
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '₹ ${_formatBalanceValue(controller.totalValue)}',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 24, // Reduced from 28
                    ),
                  ),
                  Text(
                    'Total Week Profit +15.32%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                      fontSize: 10, // Slightly smaller
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    String subtitle,
    List<Color> gradientColors,
  ) {
    final theme = Theme.of(context);

    return Container(
      height: 60, // Each card: (130 - 10) / 2 = 60px to match total height
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ), // Optimized padding
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.onSurface.withOpacity(0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween, // Distribute space evenly
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                // Prevent text overflow
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                    fontSize: 12, // Reduced further
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Colored indicator - made smaller
              Container(
                width: 32, // Reduced from 36
                height: 20, // Reduced from 22
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradientColors),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    value,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 9, // Smaller font
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w400,
              fontSize: 10, // Reduced font size
            ),
            maxLines: 1, // Prevent overflow
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: theme.colorScheme.onSurface.withOpacity(0.1),
              ),
            ),
            child: TextField(
              onChanged: controller.searchLeads,
              decoration: InputDecoration(
                hintText: 'Search leads...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
                suffixIcon: controller.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => controller.searchLeads(''),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildModernFilterChip(
                  context,
                  'All',
                  controller.selectedPriority == null,
                  () => controller.filterByPriority(null),
                ),
                const SizedBox(width: 12),
                _buildModernFilterChip(
                  context,
                  'High Priority',
                  controller.selectedPriority == 'high',
                  () => controller.filterByPriority('high'),
                ),
                const SizedBox(width: 12),
                _buildModernFilterChip(
                  context,
                  'Medium Priority',
                  controller.selectedPriority == 'medium',
                  () => controller.filterByPriority('medium'),
                ),
                const SizedBox(width: 12),
                _buildModernFilterChip(
                  context,
                  'Low Priority',
                  controller.selectedPriority == 'low',
                  () => controller.filterByPriority('low'),
                ),
                if (controller.searchQuery.isNotEmpty ||
                    controller.selectedPriority != null ||
                    controller.selectedStatus != null) ...[
                  const SizedBox(width: 16),
                  _buildClearFiltersButton(context),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernFilterChip(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: AppColors.blueGradient)
              : null,
          color: isSelected ? null : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : theme.colorScheme.onSurface.withOpacity(0.2),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildClearFiltersButton(BuildContext context) {
    return GestureDetector(
      onTap: controller.clearFilters,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.error.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.clear_rounded, size: 16, color: AppColors.error),
            const SizedBox(width: 4),
            Text(
              'Clear',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.refreshLeads,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // Updated table format list without gaps
  // Updated _buildLeadsList method for Dashboard - Remove this method and replace with this:

  // In your DashboardView, replace the _buildLeadsList method with this:

  Widget _buildLeadsList(BuildContext context) {
    if (controller.filteredLeads.isEmpty) {
      return SliverFillRemaining(child: _buildEmptyState(context));
    }

    final theme = Theme.of(context);

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverToBoxAdapter(
        child: Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.onSurface.withOpacity(0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles:
                false, // This removes the right-side drag handles
            itemCount: controller.filteredLeads.length,
            onReorder: (oldIndex, newIndex) =>
                controller.reorderFiltered(oldIndex, newIndex),
            itemBuilder: (context, index) {
              final lead = controller.filteredLeads[index];
              final isLast = index == controller.filteredLeads.length - 1;
              final isFirst = index == 0;

              return Container(
                key: ValueKey(lead.id),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: isLast
                        ? BorderSide.none
                        : BorderSide(
                            color: theme.colorScheme.onSurface.withOpacity(
                              0.08,
                            ),
                            width: 1,
                          ),
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: isFirst ? const Radius.circular(16) : Radius.zero,
                    topRight: isFirst ? const Radius.circular(16) : Radius.zero,
                    bottomLeft: isLast
                        ? const Radius.circular(16)
                        : Radius.zero,
                    bottomRight: isLast
                        ? const Radius.circular(16)
                        : Radius.zero,
                  ),
                ),
                child: ReorderableDragStartListener(
                  index: index,
                  child: LeadListItem(
                    key: ValueKey('lead_item_${lead.id}'),
                    lead: lead,
                    onTap: () =>
                        Get.toNamed(Routes.LEAD_DETAIL, arguments: lead),
                    onEdit: () => _showLeadFormBottomSheet(context, lead: lead),
                    priorityColor: _getPriorityColor(lead.priority),
                    statusColor: _getStatusColor(lead.statusId),
                    formatCurrency: _formatCurrency,
                    getRelativeTime: _getRelativeTime,
                    leading: DragHandle(
                      index: index,
                    ), // Keep the left drag handle
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Table header for better visual structure
  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.onSurface.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 40), // Space for drag handle
          Expanded(
            flex: 3,
            child: Text(
              'Lead Details',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Priority',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Value',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 40), // Space for actions
        ],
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
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                hasFilters
                    ? Icons.search_off_rounded
                    : Icons.people_outline_rounded,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              hasFilters ? 'No leads match your filters' : 'Ready to start?',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try adjusting your search criteria'
                  : 'Add your first lead and watch your business grow',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            if (hasFilters)
              TextButton.icon(
                onPressed: controller.clearFilters,
                icon: const Icon(Icons.clear_all_rounded),
                label: const Text('Clear Filters'),
              )
            else
              ElevatedButton.icon(
                onPressed: () => _showLeadFormBottomSheet(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Your First Lead'),
              ),
          ],
        ),
      ),
    );
  }

  // Helper Methods
  void _showLeadFormBottomSheet(BuildContext context, {LeadModel? lead}) {
    // Use the global extension method
    context.showGlobalLeadForm(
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
        break;
      case 1:
        Get.toNamed('/kanban');
        break;
      case 2:
        Get.toNamed('/tasks');
        break;
      case 3:
        Get.snackbar(
          'Finance',
          'Finance feature coming soon',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.warning.withOpacity(0.1),
          colorText: AppColors.warning,
          icon: const Icon(
            Icons.account_balance_wallet_rounded,
            color: AppColors.warning,
          ),
          duration: const Duration(seconds: 2),
        );
        break;
      case 6:
        break;
      default:
        break;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.error;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.success;
      default:
        return AppColors.gray400;
    }
  }

  Color _getStatusColor(int statusId) {
    switch (statusId) {
      case 1:
        return AppColors.info;
      case 2:
        return AppColors.warning;
      case 3:
        return AppColors.secondary;
      case 4:
        return AppColors.success;
      case 5:
        return AppColors.error;
      default:
        return AppColors.gray400;
    }
  }

  String _formatBalanceValue(double amount) {
    // Format with commas like 54,575 in the reference image
    String value = amount.toInt().toString();
    if (value.length > 3) {
      // Add commas for thousands
      return value.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
    }
    return value;
  }

  String _formatEarningsValue(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    } else {
      return amount.toStringAsFixed(0);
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

  String _formatLargeNumber(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(1)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)} L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(0);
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
