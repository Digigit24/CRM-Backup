import 'package:get/get.dart';

import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contacts_repository.dart';
import '../../../data/services/mobile_auth_service.dart';

class ContactsController extends GetxController {
  final ContactsRepository repository;
  final MobileAuthService authService;
  ContactsController({required this.repository, required this.authService});

  final contacts = <ContactModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    _ensureLoginAndFetch();
  }

  Future<void> _ensureLoginAndFetch() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      if (!authService.isAuthenticated) {
        // Login with provided credentials to obtain mobile API token
        await authService.login(
          email: 'admin@gmail.com',
          password: 'Admin@123',
        );
      }
      await fetchContacts();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchContacts({String? contactUid}) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final token = authService.userToken;
      final data = await repository.fetchContacts(
        contactUid: contactUid,
        userToken: token,
      );
      contacts.assignAll(data);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
