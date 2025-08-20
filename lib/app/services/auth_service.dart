import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends GetxService {
  final _client = Supabase.instance.client;
  final session = Rxn<Session>();

  Future<AuthService> init() async {
    session.value = _client.auth.currentSession;
    _client.auth.onAuthStateChange.listen((data) {
      session.value = data.session;
    });
    return this;
  }

  bool get isLoggedIn => session.value != null;

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get user => _client.auth.currentUser;
}
