// lib/app/modules/lead_detail/bindings/lead_detail_binding.dart

import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';
import 'package:crm/app/data/repositories/lead_repository.dart';
import 'package:crm/app/data/repositories/task_repository.dart';
import 'package:crm/app/data/repositories/payment_repository.dart';
import 'package:crm/app/data/repositories/lead_activity_repository.dart';

class LeadDetailBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure repositories are available
    if (!Get.isRegistered<LeadRepository>()) {
      Get.lazyPut<LeadRepository>(() => LeadRepository());
    }

    if (!Get.isRegistered<TaskRepository>()) {
      Get.lazyPut<TaskRepository>(() => TaskRepository());
    }

    if (!Get.isRegistered<PaymentRepository>()) {
      Get.lazyPut<PaymentRepository>(() => PaymentRepository());
    }

    if (!Get.isRegistered<LeadActivityRepository>()) {
      Get.lazyPut<LeadActivityRepository>(() => LeadActivityRepository());
    }

    // Register the controller
    Get.lazyPut<LeadDetailController>(() => LeadDetailController());
  }
}
