import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<String> getRole(User user) async {
    for (final source in [user.appMetadata, user.userMetadata]) {
      final role = source?['role'];
      if (role is String && _validRole(role)) {
        return role;
      }
    }

    try {
      final profile = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      final role = profile?['role'];
      if (role is String && _validRole(role)) {
        return role;
      }
    } catch (_) {
      // A missing profiles table or policy must not block authentication.
    }

    return 'customer';
  }

  bool _validRole(String role) {
    return const {'customer', 'delivery', 'admin'}.contains(role);
  }
}
