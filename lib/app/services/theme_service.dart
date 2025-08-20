import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

class ThemeService extends GetxService {
  late SharedPreferences _prefs;

  static ThemeService get to => Get.find();

  // Theme mode
  final _isDarkMode = false.obs;

  // Font size (1 = compact, 2 = normal, 3 = large)
  final _fontSizeOption = 2.obs;

  // Font family (default: 'Poppins')
  final _fontFamily = 'Poppins'.obs;

  // Colors
  final _primaryColor = const Color(0xFF1976D2).obs;
  final _secondaryColor = const Color(0xFF2196F3).obs;

  // Getters
  bool get isDarkMode => _isDarkMode.value;
  ThemeMode get themeMode =>
      _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
  int get fontSizeOption => _fontSizeOption.value;
  String get fontFamily => _fontFamily.value;
  Color get primaryColor => _primaryColor.value;
  Color get secondaryColor => _secondaryColor.value;

  // Font scale factors
  double get fontSizeFactor {
    switch (_fontSizeOption.value) {
      case 1:
        return 0.85; // Compact
      case 2:
        return 1.0; // Normal
      case 3:
        return 1.15; // Large
      default:
        return 1.0;
    }
  }

  // Initialize service
  Future<ThemeService> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Load all settings from preferences
    _loadSettingsFromPrefs();
    return this;
  }

  void _loadSettingsFromPrefs() {
    _isDarkMode.value = _prefs.getBool(AppConstants.themeKey) ?? false;
    _fontSizeOption.value = _prefs.getInt(AppConstants.fontSizeKey) ?? 2;
    _fontFamily.value =
        _prefs.getString(AppConstants.fontFamilyKey) ?? 'Poppins';

    // Load colors (converting from int to Color)
    _primaryColor.value = Color(
      _prefs.getInt(AppConstants.primaryColorKey) ?? 0xFF1976D2,
    );
    _secondaryColor.value = Color(
      _prefs.getInt(AppConstants.secondaryColorKey) ?? 0xFF2196F3,
    );
  }

  // Theme mode - modified to accept a parameter
  void changeThemeMode([bool? isDark]) {
    if (isDark != null) {
      _isDarkMode.value = isDark;
    } else {
      _isDarkMode.value = !_isDarkMode.value;
    }
    Get.changeThemeMode(_isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    _updateTheme();
  }

  void _saveThemeToPrefs() async {
    await _prefs.setBool(AppConstants.themeKey, _isDarkMode.value);
  }

  // Font size
  void changeFontSize(int option) {
    if (option >= 1 && option <= 3) {
      _fontSizeOption.value = option;
      _updateTheme();
    }
  }

  void _saveFontSizeToPrefs() async {
    await _prefs.setInt(AppConstants.fontSizeKey, _fontSizeOption.value);
  }

  // Font family
  void changeFontFamily(String fontFamily) {
    _fontFamily.value = fontFamily;
    _updateTheme();
  }

  void _saveFontFamilyToPrefs() async {
    await _prefs.setString(AppConstants.fontFamilyKey, _fontFamily.value);
  }

  // Colors
  void changePrimaryColor(Color color) {
    _primaryColor.value = color;
    _updateTheme();
  }

  void _savePrimaryColorToPrefs() async {
    await _prefs.setInt(
      AppConstants.primaryColorKey,
      _primaryColor.value.value,
    );
  }

  void changeSecondaryColor(Color color) {
    _secondaryColor.value = color;
    _updateTheme();
  }

  void _saveSecondaryColorToPrefs() async {
    await _prefs.setInt(
      AppConstants.secondaryColorKey,
      _secondaryColor.value.value,
    );
  }

  // Update theme
  void _updateTheme() {
    Get.changeTheme(
      isDarkMode
          ? ThemeData.dark().copyWith(
              primaryColor: primaryColor,
              colorScheme: ColorScheme.dark(
                primary: primaryColor,
                secondary: secondaryColor,
              ),
            )
          : ThemeData.light().copyWith(
              primaryColor: primaryColor,
              colorScheme: ColorScheme.light(
                primary: primaryColor,
                secondary: secondaryColor,
              ),
            ),
    );
  }

  // Add this method to ThemeService to ensure all settings are saved
  void saveAllSettings() {
    _saveThemeToPrefs();
    _saveFontSizeToPrefs();
    _saveFontFamilyToPrefs();
    _savePrimaryColorToPrefs();
    _saveSecondaryColorToPrefs();
  }
}
