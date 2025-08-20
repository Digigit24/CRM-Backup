import 'package:crm/app/services/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';

class SettingsController extends GetxController {
  final themeService = ThemeService.to;

  // Track original values to detect changes
  final _originalDarkMode = false.obs;
  final _originalFontSize = 2.obs;
  final _originalFontFamily = 'Poppins'.obs;
  final _originalPrimaryColor = const Color(0xFF1976D2).obs;
  final _originalSecondaryColor = const Color(0xFF2196F3).obs;

  // Current values (these may differ from ThemeService while editing)
  final _isDarkMode = false.obs;
  final _fontSizeOption = 2.obs;
  final _fontFamily = 'Poppins'.obs;
  final _primaryColor = const Color(0xFF1976D2).obs;
  final _secondaryColor = const Color(0xFF2196F3).obs;

  // Track if changes have been made
  final _hasChanges = false.obs;

  // Getters
  bool get isDarkMode => _isDarkMode.value;
  int get fontSizeOption => _fontSizeOption.value;
  String get fontFamily => _fontFamily.value;
  Color get primaryColor => _primaryColor.value;
  Color get secondaryColor => _secondaryColor.value;
  bool get hasChanges => _hasChanges.value;

  Rx<Color> get primaryColorRx => _primaryColor;
  Rx<Color> get secondaryColorRx => _secondaryColor;

  // Font size options
  final List<Map<String, dynamic>> fontSizeOptions = [
    {'name': 'Compact', 'value': 1},
    {'name': 'Normal', 'value': 2},
    {'name': 'Large', 'value': 3},
  ];

  @override
  void onInit() {
    super.onInit();
    loadCurrentSettings();
  }

  void loadCurrentSettings() {
    // Load current settings from ThemeService
    _isDarkMode.value = themeService.isDarkMode;
    _fontSizeOption.value = themeService.fontSizeOption;
    _fontFamily.value = themeService.fontFamily;
    _primaryColor.value = themeService.primaryColor;
    _secondaryColor.value = themeService.secondaryColor;

    // Store original values for comparison
    _originalDarkMode.value = _isDarkMode.value;
    _originalFontSize.value = _fontSizeOption.value;
    _originalFontFamily.value = _fontFamily.value;
    _originalPrimaryColor.value = _primaryColor.value;
    _originalSecondaryColor.value = _secondaryColor.value;

    _hasChanges.value = false;
  }

  // Check if there are unsaved changes
  void _checkForChanges() {
    _hasChanges.value =
        _isDarkMode.value != _originalDarkMode.value ||
        _fontSizeOption.value != _originalFontSize.value ||
        _fontFamily.value != _originalFontFamily.value ||
        _primaryColor.value.value != _originalPrimaryColor.value.value ||
        _secondaryColor.value.value != _originalSecondaryColor.value.value;
  }

  // Apply changes immediately but track them for potential reset
  void _applyChanges() {
    // Update the theme immediately
    themeService.changeThemeMode(_isDarkMode.value);
    themeService.changeFontSize(_fontSizeOption.value);
    themeService.changeFontFamily(_fontFamily.value);
    themeService.changePrimaryColor(_primaryColor.value);
    themeService.changeSecondaryColor(_secondaryColor.value);
  }

  // Save changes permanently
  void saveChanges() {
    themeService.saveAllSettings();

    // Update original values to match current
    _originalDarkMode.value = _isDarkMode.value;
    _originalFontSize.value = _fontSizeOption.value;
    _originalFontFamily.value = _fontFamily.value;
    _originalPrimaryColor.value = _primaryColor.value;
    _originalSecondaryColor.value = _secondaryColor.value;

    _hasChanges.value = false;

    Get.snackbar(
      'Settings Saved',
      'Your preferences have been saved successfully',
      backgroundColor: themeService.primaryColor.withOpacity(0.1),
      colorText: themeService.primaryColor,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: Icon(Icons.check_circle_outline, color: themeService.primaryColor),
    );
  }

  // Reset to original values
  void resetChanges() {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their original values?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              _performReset();
            },
            child: Text('Reset', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }

  void _performReset() {
    // Revert to original values
    _isDarkMode.value = _originalDarkMode.value;
    _fontSizeOption.value = _originalFontSize.value;
    _fontFamily.value = _originalFontFamily.value;
    _primaryColor.value = _originalPrimaryColor.value;
    _secondaryColor.value = _originalSecondaryColor.value;

    // Apply original values
    _applyChanges();

    _hasChanges.value = false;

    Get.snackbar(
      'Settings Reset',
      'All settings have been reset to original values',
      backgroundColor: Colors.orange.withOpacity(0.1),
      colorText: Colors.orange,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.restore, color: Colors.orange),
    );
  }

  // Toggle theme mode - Enhanced version for UI compatibility
  void toggleTheme([bool? forceDark]) {
    if (forceDark != null) {
      _isDarkMode.value = forceDark;
    } else {
      _isDarkMode.value = !_isDarkMode.value;
    }
    _applyChanges();
    _checkForChanges();
  }

  // Change font size
  void changeFontSize(int option) {
    if (option >= 1 && option <= 3) {
      _fontSizeOption.value = option;
      _applyChanges();
      _checkForChanges();
    }
  }

  // Change font family
  void changeFontFamily(String fontFamily) {
    _fontFamily.value = fontFamily;
    _applyChanges();
    _checkForChanges();
  }

  // Change primary color
  void changePrimaryColor(Color color) {
    _primaryColor.value = color;
    _applyChanges();
    _checkForChanges();
  }

  // Change secondary color
  void changeSecondaryColor(Color color) {
    _secondaryColor.value = color;
    _applyChanges();
    _checkForChanges();
  }

  // Get color options from constants
  List<Color> getColorOptions() {
    return AppConstants.colorOptions
        .map((option) => Color(option['color'] as int))
        .toList();
  }

  // Get font options from constants
  List<String> getFontOptions() {
    return AppConstants.fontOptions;
  }

  // Navigation helper for the enhanced UI
  void navigateBack() {
    if (hasChanges) {
      Get.dialog(
        AlertDialog(
          title: const Text('Unsaved Changes'),
          content: const Text(
            'You have unsaved changes. What would you like to do?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back(); // Close dialog
                _performReset(); // Reset changes
                Get.back(); // Go back to previous screen
              },
              child: const Text('Discard'),
            ),
            TextButton(
              onPressed: () {
                Get.back(); // Close dialog
                saveChanges();
                Get.back(); // Go back to previous screen
              },
              child: const Text('Save & Exit'),
            ),
          ],
        ),
      );
    } else {
      Get.back();
    }
  }

  // Reset to system defaults (different from reset changes)
  void resetToDefaults() {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset to Defaults'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              _performDefaultReset();
            },
            child: Text(
              'Reset to Defaults',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _performDefaultReset() {
    // Reset to default values
    _isDarkMode.value = false;
    _fontSizeOption.value = 2;
    _fontFamily.value = 'Poppins';
    _primaryColor.value = const Color(0xFF1976D2);
    _secondaryColor.value = const Color(0xFF2196F3);

    // Apply the defaults
    _applyChanges();

    // Update original values to match defaults
    _originalDarkMode.value = _isDarkMode.value;
    _originalFontSize.value = _fontSizeOption.value;
    _originalFontFamily.value = _fontFamily.value;
    _originalPrimaryColor.value = _primaryColor.value;
    _originalSecondaryColor.value = _secondaryColor.value;

    _hasChanges.value = false;

    // Save the default settings
    themeService.saveAllSettings();

    Get.snackbar(
      'Reset Complete',
      'All settings have been reset to default values',
      backgroundColor: Colors.red.withOpacity(0.1),
      colorText: Colors.red,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.refresh, color: Colors.red),
    );
  }
}
