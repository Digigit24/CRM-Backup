import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import 'app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.put(AuthService());
    return auth.isLoggedIn ? null : const RouteSettings(name: Routes.LOGIN);
  }
}
