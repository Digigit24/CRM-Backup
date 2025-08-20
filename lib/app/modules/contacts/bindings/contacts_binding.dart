import 'package:get/get.dart';

import '../../../data/repositories/contacts_repository.dart';
import '../../../data/services/mobile_auth_service.dart';
import '../controllers/contacts_controller.dart';

class ContactsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MobileAuthService>(MobileAuthService(), permanent: true);
    Get.put<ContactsRepository>(ContactsRepository(), permanent: true);
    Get.lazyPut<ContactsController>(() => ContactsController(
          repository: Get.find<ContactsRepository>(),
          authService: Get.find<MobileAuthService>(),
        ));
  }
}
