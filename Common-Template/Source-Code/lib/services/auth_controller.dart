import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import 'auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController() {
    if (!AppConfig.isSupabaseConfigured) {
      return;
    }

    final auth = Supabase.instance.client.auth;
    _isAuthenticated = auth.currentSession != null;
    _subscription = auth.onAuthStateChange.listen((event) {
      unawaited(_handleSession(event.session));
    });

    if (auth.currentSession != null) {
      unawaited(_handleSession(auth.currentSession));
    }
  }

  final AuthService _authService = AuthService();
  StreamSubscription<AuthState>? _subscription;
  bool _isAuthenticated = false;
  String _role = 'customer';
  bool _isBusy = false;
  String? _error;

  bool get isAuthenticated => _isAuthenticated;
  bool get isBusy => _isBusy;
  String get role => _role;
  String? get error => _error;

  Future<void> signIn(String email, String password) async {
    _setBusy(true);
    try {
      await _authService.signIn(email: email, password: password);
      final session = Supabase.instance.client.auth.currentSession;
      await _handleSession(session);
    } on AuthException catch (error) {
      _error = error.message;
    } catch (error) {
      _error = 'Unable to sign in. Please try again.';
    } finally {
      _setBusy(false);
    }
  }

  void signInForPreview(String role) {
    _role = role;
    _isAuthenticated = true;
    _error = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    _setBusy(true);
    try {
      if (AppConfig.isSupabaseConfigured) {
        await _authService.signOut();
      }
      _isAuthenticated = false;
      _role = 'customer';
      _error = null;
    } catch (_) {
      _error = 'Unable to sign out. Please try again.';
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _handleSession(Session? session) async {
    if (session == null) {
      _isAuthenticated = false;
      _role = 'customer';
      notifyListeners();
      return;
    }

    _role = await _authService.getRole(session.user);
    _isAuthenticated = true;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
