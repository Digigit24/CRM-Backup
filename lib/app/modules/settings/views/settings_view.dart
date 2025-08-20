// lib/app/modules/settings/views/settings_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/global_widgets/color_picker.dart';
import 'package:crm/app/global_widgets/custom_header.dart';
import 'package:crm/app/global_widgets/custom_app_drawer.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  SettingsView({super.key});

  // Add a GlobalKey for the Scaffold
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      // Fixed Custom Drawer
      drawer: CustomAppDrawer(
        userName: 'John Doe', // You can get this from a user service
        userRole: 'Administrator',
        userAvatar: null, // Add profile image URL if available
        selectedIndex: 8, // Settings index based on your constants
        onItemSelected: (index) {
          // Handle navigation based on the selected index
          Navigator.of(context).pop(); // Close drawer
          _handleDrawerNavigation(index);
        },
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            CustomHeader(
              name: 'Settings',
              subtitle: 'Customize your app experience',
              onMenuTap: () {
                _scaffoldKey.currentState?.openDrawer();
              },
              onLogoutTap: () {
                // Show logout confirmation dialog
                Get.dialog(
                  AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Get.back();
                          // Add logout logic here
                          Get.offAllNamed('/login');
                        },
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Settings Content
            Expanded(
              child: Obx(() {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Appearance Section
                      _buildSectionHeader(
                        context,
                        'Appearance',
                        Icons.palette_outlined,
                      ),
                      const SizedBox(height: 16),
                      _buildEnhancedThemeCard(context),
                      const SizedBox(height: 16),
                      _buildEnhancedColorCard(
                        context,
                        'Primary Color',
                        controller.primaryColorRx,
                        controller.changePrimaryColor,
                      ),
                      const SizedBox(height: 16),
                      _buildEnhancedColorCard(
                        context,
                        'Secondary Color',
                        controller.secondaryColorRx,
                        controller.changeSecondaryColor,
                      ),

                      const SizedBox(height: 32),

                      // Typography Section
                      _buildSectionHeader(
                        context,
                        'Typography',
                        Icons.text_fields_outlined,
                      ),
                      const SizedBox(height: 16),
                      _buildEnhancedFontSizeCard(context),
                      const SizedBox(height: 16),
                      _buildEnhancedFontFamilyCard(context),

                      const SizedBox(height: 32),

                      // About Section
                      _buildSectionHeader(context, 'About', Icons.info_outline),
                      const SizedBox(height: 16),
                      _buildEnhancedVersionCard(context),

                      const SizedBox(height: 32),

                      // Reset Section (if changes exist)
                      if (controller.hasChanges) ...[
                        _buildSectionHeader(
                          context,
                          'Reset',
                          Icons.restore_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildResetCard(context),
                        const SizedBox(height: 32),
                      ],

                      // Bottom spacing for FAB
                      const SizedBox(height: 100),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),

      // Floating Action Button for Save (when changes exist)
      floatingActionButton: Obx(
        () => controller.hasChanges
            ? _buildSaveButton(context)
            : const SizedBox.shrink(),
      ),
    );
  }

  // Handle drawer navigation
  void _handleDrawerNavigation(int index) {
    switch (index) {
      case 0:
        Get.offAllNamed('/dashboard');
        break;
      case 1:
        // Navigate to contacts
        Get.snackbar('Contacts', 'Contacts module coming soon!');
        break;
      case 2:
        // Navigate to leads
        Get.snackbar('Leads', 'Leads module coming soon!');
        break;
      case 3:
        // Navigate to deals
        Get.snackbar('Deals', 'Deals module coming soon!');
        break;
      case 4:
        // Navigate to tasks
        Get.snackbar('Tasks', 'Tasks module coming soon!');
        break;
      case 5:
        // Navigate to calendar
        Get.snackbar('Calendar', 'Calendar module coming soon!');
        break;
      case 6:
        // Navigate to reports
        Get.snackbar('Reports', 'Reports module coming soon!');
        break;
      case 7:
        // Navigate to campaigns
        Get.snackbar('Campaigns', 'Campaigns module coming soon!');
        break;
      case 8:
        // Already on settings
        break;
    }
  }

  // Section Header Widget
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  // Enhanced Theme Card
  Widget _buildEnhancedThemeCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text(
                'Theme Mode',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Obx(
                    () => _buildThemeOption(
                      context,
                      'Light',
                      Icons.light_mode,
                      !controller.isDarkMode,
                      () => controller.toggleTheme(false),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Obx(
                    () => _buildThemeOption(
                      context,
                      'Dark',
                      Icons.dark_mode,
                      controller.isDarkMode,
                      () => controller.toggleTheme(true),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Theme Option Widget
  Widget _buildThemeOption(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected ? Colors.white : theme.colorScheme.primary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Enhanced Font Size Card
  Widget _buildEnhancedFontSizeCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.format_size, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                'Font Size',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => Column(
              children: controller.fontSizeOptions.map((option) {
                final isSelected = controller.fontSizeOption == option['value'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () => controller.changeFontSize(option['value']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            option['name'],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Enhanced Font Family Card
  Widget _buildEnhancedFontFamilyCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.font_download_outlined,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text(
                'Font Family',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                value: controller.fontFamily,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: theme.colorScheme.primary,
                ),
                items: controller.getFontOptions().map((String font) {
                  return DropdownMenuItem<String>(
                    value: font,
                    child: Text(font, style: theme.textTheme.bodyMedium),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    controller.changeFontFamily(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Enhanced Color Card
  Widget _buildEnhancedColorCard(
    BuildContext context,
    String title,
    Rx<Color> selectedColor,
    Function(Color) onColorChanged,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: selectedColor.value,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => ColorPickerWidget(
              colors: controller.getColorOptions(),
              selectedColor: selectedColor.value,
              onColorSelected: onColorChanged,
            ),
          ),
        ],
      ),
    );
  }

  // Enhanced Version Card
  Widget _buildEnhancedVersionCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.info_outline,
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'App Version',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '1.0.0',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Latest',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reset Card
  Widget _buildResetCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.restore, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reset to Default',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Restore all settings to their default values',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => controller.resetToDefaults(),
            icon: const Icon(Icons.keyboard_arrow_right, color: Colors.orange),
          ),
        ],
      ),
    );
  }

  // Save Button FAB
  Widget _buildSaveButton(BuildContext context) {
    final theme = Theme.of(context);

    return FloatingActionButton.extended(
      onPressed: controller.saveChanges,
      backgroundColor: theme.colorScheme.primary,
      icon: const Icon(Icons.check, color: Colors.white),
      label: Text(
        'Save Changes',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
