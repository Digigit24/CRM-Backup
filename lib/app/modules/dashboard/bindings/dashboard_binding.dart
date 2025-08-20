import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';
import '../../../services/theme_service.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<ThemeService>(() => ThemeService());
  }
}
