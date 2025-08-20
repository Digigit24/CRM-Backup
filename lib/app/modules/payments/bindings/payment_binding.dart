// lib/app/modules/payments/bindings/payment_binding.dart

import 'package:get/get.dart';
import '../controllers/payment_controller.dart';

class PaymentBinding extends Bindings {
  @override
  void dependencies() {
    // Use Get.put with permanent flag to ensure controller persists
    // across navigation and bottom sheet operations
    Get.put<PaymentController>(
      PaymentController(),
      permanent: true, // Keep controller alive to prevent blank screen issues
    );
  }
}
