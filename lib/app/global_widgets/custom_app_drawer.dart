import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/services/theme_service.dart';
import 'package:crm/app/routes/app_routes.dart';
import 'package:crm/app/data/models/lead_model.dart';

class CustomAppDrawer extends StatelessWidget {
  final String userName;
  final String userRole;
  final String? userAvatar;
  final int selectedIndex;
  final Function(int) onItemSelected;

  const CustomAppDrawer({
    super.key,
    required this.userName,
    required this.userRole,
    this.userAvatar,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeService = ThemeService.to;
    final isDark = theme.brightness == Brightness.dark;

    return Drawer(
      backgroundColor: isDark
          ? theme.scaffoldBackgroundColor
          : theme.colorScheme.surfaceContainerLowest,
      elevation: 0,
      child: SafeArea(
        child: Column(
          children: [
            _buildDrawerHeader(theme, themeService, isDark),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          _buildSectionLabel('Main', theme, isDark),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildListDelegate([
                        _buildDrawerItem(
                          icon: Icons.dashboard_rounded,
                          title: 'Dashboard',
                          index: 0,
                          theme: theme,
                          isDark: isDark,
                        ),
                        _buildDrawerItem(
                          icon: Icons.view_kanban_rounded,
                          title: 'Kanban Board',
                          index: 1,
                          theme: theme,
                          isDark: isDark,
                        ),
                        _buildDrawerItem(
                          icon: Icons.task_alt_rounded,
                          title: 'Tasks',
                          index: 2,
                          theme: theme,
                          isDark: isDark,
                        ),
                        _buildDrawerItem(
                          icon: Icons.account_balance_wallet_rounded,
                          title: 'Finance',
                          index: 3,
                          theme: theme,
                          isDark: isDark,
                        ),
                      ]),
                    ),
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildSectionLabel('Tools', theme, isDark),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildListDelegate([
                        _buildDrawerItem(
                          icon: Icons.bar_chart_rounded,
                          title: 'Reports',
                          index: 4,
                          theme: theme,
                          isDark: isDark,
                          isComingSoon: true,
                        ),
                        _buildDrawerItem(
                          icon: Icons.people_rounded,
                          title: 'Team',
                          index: 5,
                          theme: theme,
                          isDark: isDark,
                          isComingSoon: true,
                        ),
                        _buildDrawerItem(
                          icon: Icons.contacts_rounded,
                          title: 'Contacts',
                          index: 8,
                          theme: theme,
                          isDark: isDark,
                        ),
                        _buildDrawerItem(
                          icon: Icons.settings_rounded,
                          title: 'Settings',
                          index: 6,
                          theme: theme,
                          isDark: isDark,
                        ),
                        _buildDrawerItem(
                          icon: Icons.person_search_rounded,
                          title: 'Lead Detail (Test)',
                          index: 7,
                          theme: theme,
                          isDark: isDark,
                          isTestItem: true,
                        ),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
            _buildDrawerFooter(theme, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(
    ThemeData theme,
    ThemeService themeService,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeService.primaryColor,
            themeService.primaryColor.withOpacity(0.8),
            themeService.secondaryColor,
          ],
          stops: const [0.0, 0.5, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: themeService.primaryColor.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 1,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Enhanced Avatar with status indicator
              Stack(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                      image: userAvatar != null
                          ? DecorationImage(
                              image: NetworkImage(userAvatar!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: userAvatar == null
                        ? Center(
                            child: Text(
                              userName.substring(0, 1).toUpperCase(),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : null,
                  ),
                  // Online status indicator
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.green.shade400,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Theme toggle button
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: () => themeService.themeMode,
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: Colors.white.withOpacity(0.9),
                    size: 20,
                  ),
                  iconSize: 20,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            userName,
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              userRole,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.95),
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title, ThemeData theme, bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          title.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.outline,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required int index,
    required ThemeData theme,
    required bool isDark,
    bool isComingSoon = false,
    bool isTestItem = false,
  }) {
    final isSelected = selectedIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleNavigation(index, isComingSoon),
          borderRadius: BorderRadius.circular(16),
          splashColor: theme.colorScheme.primary.withOpacity(0.1),
          highlightColor: theme.colorScheme.primary.withOpacity(0.05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primaryContainer.withOpacity(0.6)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: isSelected
                  ? Border.all(
                      color: theme.colorScheme.primary.withOpacity(0.2),
                      width: 1,
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary.withOpacity(0.15)
                        : theme.colorScheme.surfaceContainerHighest.withOpacity(
                            0.5,
                          ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                if (isComingSoon) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Soon',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ] else if (isTestItem) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Test',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ] else if (isSelected) ...[
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerFooter(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh.withOpacity(0.3),
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Get.back();
                      Get.snackbar(
                        'Help',
                        'Help & Support feature coming soon',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: theme.colorScheme.primaryContainer
                            .withOpacity(0.8),
                        colorText: theme.colorScheme.onPrimaryContainer,
                        icon: Icon(
                          Icons.help_outline_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        borderRadius: 12,
                        margin: const EdgeInsets.all(16),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outline.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.help_outline_rounded,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Help',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Get.back();
                      _showLogoutDialog();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer.withOpacity(
                          0.1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.error.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Logout',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Keep the shell scaffold. Do not route away.
  void _handleNavigation(int index, bool isComingSoon) {
    Get.back(); // close drawer

    if (isComingSoon) {
      _showComingSoonMessage(index);
      return;
    }

    if (index == 6) {
      // Settings opens its own route
      Get.toNamed(Routes.SETTINGS);
      return;
    }

    if (index == 7) {
      // Lead Detail Test
      final mockLead = LeadModel(
        id: 123,
        name: 'Test Lead',
        email: 'test@example.com',
        phone: '+1 555-TEST',
        company: 'Mock Industries',
        title: 'Tester',
        statusId: 1,
        valueAmount: 10000,
        valueCurrency: 'USD',
        source: 'Test',
        ownerUserId: 'test-user',
        priority: 'high',
        notes: 'This is a test lead generated from the drawer for UI testing.',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      Get.toNamed(Routes.LEAD_DETAIL, arguments: mockLead);
      return;
    }

    if (index == 8) {
      // Open Contacts module route
      Get.toNamed(Routes.CONTACTS);
      return;
    }

    onItemSelected(index); // switch tab in the wrapper for main tabs
  }

  void _showComingSoonMessage(int index) {
    String feature;
    Color color;

    switch (index) {
      case 4:
        feature = 'Reports';
        color = Colors.purple;
        break;
      case 5:
        feature = 'Team';
        color = Colors.orange;
        break;
      default:
        feature = 'This feature';
        color = Colors.blue;
    }

    Get.snackbar(
      feature,
      '$feature feature coming soon',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: color.withOpacity(0.15),
      colorText: color,
      icon: Icon(Icons.info_outline_rounded, color: color),
      duration: const Duration(seconds: 2),
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Logout',
                'Logout functionality will be implemented',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red.withOpacity(0.15),
                colorText: Colors.red,
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                duration: const Duration(seconds: 2),
                borderRadius: 12,
                margin: const EdgeInsets.all(16),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
