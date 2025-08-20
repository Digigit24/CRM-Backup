class AppConstants {
  static const String appName = 'DigitechHMS';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String themeKey = 'app_theme';
  static const String fontSizeKey = 'font_size';
  static const String fontFamilyKey = 'font_family';
  static const String primaryColorKey = 'primary_color';
  static const String secondaryColorKey = 'secondary_color';

  // Font Options
  static const List<String> fontOptions = [
    'Poppins',
    'Roboto',
    'Lato',
    'Open Sans',
    'Montserrat',
  ];

  // Storage Keys
  static const String authToken = 'auth_token';
  static const String userInfo = 'user_info';
  static const String themeMode = 'theme_mode';

  // Pagination
  static const int defaultPageSize = 10;

  // Emergency Contact
  static const String emergencyNumber = '+91-108';

  // Color Options (Material Colors)
  static const List<Map<String, dynamic>> colorOptions = [
    {'name': 'Blue', 'color': 0xFF1976D2},
    {'name': 'Green', 'color': 0xFF388E3C},
    {'name': 'Red', 'color': 0xFFD32F2F},
    {'name': 'Purple', 'color': 0xFF7B1FA2},
    {'name': 'Orange', 'color': 0xFFE64A19},
    {'name': 'Teal', 'color': 0xFF00796B},
    {'name': 'Pink', 'color': 0xFFC2185B},
    {'name': 'Brown', 'color': 0xFF5D4037},
  ];
}

class ApiConstants {
  static const String baseUrl = 'https://hms.dgmeet.com';
  static const String apiVersion = '/api/v1';

  // Endpoints
  static const String specialties = '$apiVersion/specialties';
  static const String doctors = '$apiVersion/doctors';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

/// Laravel API constants used for WhatsApp Contacts module
class LaravelApiConstants {
  // Provided by user
  static const String baseUrl = 'https://hms.thedigitechsolutions.com/api';
  static const String vendorUid = '90d99df2-4fc7-4957-a5ac-c5d95b771ee1';
  // External API vendor token (api.vendor.authenticate)
  static const String bearerToken =
      'vqw8byo6gzn2owouRaNytsLGPQpe2XFUXnyrGGS1rLCZPAXJKvyc8pvBQ6bnDxKZ';

  // Mobile API user token (app_api.vendor.authenticate)
  // TODO: set this from your user login flow; left empty by default
  static const String mobileUserToken = '';

  // Headers for External API (/{vendorUid}/... endpoints)
  static Map<String, String> externalApiHeaders() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      };

  // Headers for Mobile App API (/vendor/... endpoints) - requires user token
  static Map<String, String> mobileApiHeaders(String userToken) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $userToken',
      };

  // ---------- External API endpoints (/{vendorUid}/...) ----------
  static Uri sendMessageUri() =>
      Uri.parse('$baseUrl/$vendorUid/contact/send-message');

  static Uri sendMediaMessageUri() =>
      Uri.parse('$baseUrl/$vendorUid/contact/send-media-message');

  static Uri sendTemplateMessageUri() =>
      Uri.parse('$baseUrl/$vendorUid/contact/send-template-message');

  static Uri createContactUri() =>
      Uri.parse('$baseUrl/$vendorUid/contact/create');

  static Uri updateContactUri(String phoneNumber) =>
      Uri.parse('$baseUrl/$vendorUid/contact/update/$phoneNumber');

  // ---------- Mobile App API endpoints (/vendor/...) ----------
  static Uri contactsDataUri({String? contactUid}) {
    final path = [
      'vendor',
      'contact',
      'contacts-data',
      if (contactUid != null) contactUid,
    ].join('/');
    return Uri.parse('$baseUrl/$path');
  }

  static Uri unreadCountUri() =>
      Uri.parse('$baseUrl/vendor/whatsapp/chat/unread-count');

  static Uri contactChatUri(String contactUid) =>
      Uri.parse('$baseUrl/vendor/whatsapp/contact/chat/$contactUid');

  // Mobile Auth endpoints
  static Uri loginUri() => Uri.parse('$baseUrl/user/login-process');
}
