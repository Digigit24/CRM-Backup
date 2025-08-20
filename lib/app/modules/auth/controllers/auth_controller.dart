import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final ProfileRepository _profileRepo = Get.find<ProfileRepository>();

  final emailC = TextEditingController();
  final passC = TextEditingController();
  final loading = false.obs;
  final obscure = true.obs;

  Future<void> login() async {
    if (emailC.text.trim().isEmpty || passC.text.isEmpty) {
      Get.snackbar('Missing info', 'Enter email and password');
      return;
    }
    loading.value = true;
    try {
      await _authRepo.signIn(emailC.text.trim(), passC.text);
      // optional: warm up profile
      await _profileRepo.getMe();
      Get.offAllNamed(Routes.DASHBOARD);
    } on AuthException catch (e) {
      Get.snackbar(
        'Login failed',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  Future<void> register() async {
    if (emailC.text.trim().isEmpty || passC.text.length < 6) {
      Get.snackbar('Invalid input', 'Use a valid email and 6+ char password');
      return;
    }
    loading.value = true;
    try {
      await _authRepo.signUp(
        emailC.text.trim(),
        passC.text,
        fullName: 'New User',
      );
      Get.snackbar(
        'Check inbox',
        'We’ve sent a confirmation link (if required).',
      );
    } on AuthException catch (e) {
      Get.snackbar('Sign up failed', e.message);
    } finally {
      loading.value = false;
    }
  }

  Future<void> forgotPassword() async {
    if (emailC.text.trim().isEmpty) {
      Get.snackbar('Email required', 'Enter your account email');
      return;
    }
    try {
      await _authRepo.resetPasswordEmail(emailC.text.trim());
      Get.snackbar('Email sent', 'Check your inbox to reset password');
    } on AuthException catch (e) {
      Get.snackbar('Failed', e.message);
    }
  }

  @override
  void onClose() {
    emailC.dispose();
    passC.dispose();
    super.onClose();
  }
}
