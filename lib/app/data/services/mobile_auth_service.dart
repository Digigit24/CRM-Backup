import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';

class MobileAuthService extends GetxService {
  final RxString _userToken = ''.obs;

  String get userToken => _userToken.value;
  bool get isAuthenticated => _userToken.value.isNotEmpty;

  Future<void> login({required String email, required String password}) async {
    final uri = LaravelApiConstants.loginUri();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final body = json.encode({
      'emailOrUsername': email, // some APIs accept either
      'email': email,
      'username': email,
      'password': password,
    });

    final res = await http.post(uri, headers: headers, body: body);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Login failed (${res.statusCode}): ${res.body}');
    }

    final dynamic jsonBody = json.decode(res.body);
    // try common token fields
    String? token;
    if (jsonBody is Map<String, dynamic>) {
      token = jsonBody['token'] as String?;
      token ??= jsonBody['access_token'] as String?;
      final data = jsonBody['data'];
      if (token == null && data is Map<String, dynamic>) {
        token = data['token'] as String? ?? data['access_token'] as String?;
      }
    }

    if (token == null || token.isEmpty) {
      throw Exception('Login succeeded but no token found in response');
    }

    _userToken.value = token;
  }

  void logout() {
    _userToken.value = '';
  }
}
