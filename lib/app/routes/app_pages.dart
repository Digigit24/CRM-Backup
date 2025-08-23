// app/routes/app_pages.dart

import 'package:get/get.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/main_shell/views/main_shell_view.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/lead_detail/views/lead_detail_view.dart';
import '../modules/lead_detail/binding/lead_detail_binding.dart'
    as lead_detail_binding;
import '../modules/payments/views/payment_view.dart';
import '../modules/payments/bindings/payment_binding.dart';
import '../modules/contacts/views/contacts_view.dart';
import '../modules/contacts/bindings/contacts_binding.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

class AppPages {
  static const initial = Routes.DASHBOARD;

  static final routes = <GetPage>[
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.DASHBOARD,
      page: () => const MainShellView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.KANBAN,
      page: () => const MainShellView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.TASKS,
      page: () => const MainShellView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.PAYMENTS,
      page: () => const PaymentView(),
      middlewares: [AuthMiddleware()],
      binding: PaymentBinding(),
    ),
    GetPage(
      name: Routes.CONTACTS,
      page: () => const ContactsView(),
      binding: ContactsBinding(),
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => SettingsView(),
      middlewares: [AuthMiddleware()],
      binding: SettingsBinding(),
    ),
    GetPage(
      name: Routes.LEAD_DETAIL,
      page: () => const LeadDetailView(),
      middlewares: [AuthMiddleware()],
      binding: lead_detail_binding.LeadDetailBinding(),
    ),
  ];
}
