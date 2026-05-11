// lib/controllers/auth_controller.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../enums/app_enums.dart';

/// Controller layer — separates authentication business logic from UI.
class AuthController extends ChangeNotifier {
  AuthState _authState = AuthState.idle;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _rememberMe = false;

  // In-memory user "database" (simulates a real backend)
  final Map<String, UserModel> _registeredUsers = {};

  // ─── Getters ────────────────────────────────────────────────────────────────

  AuthState get authState => _authState;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  bool get isLoading => _authState == AuthState.loading;

  // ─── Register ───────────────────────────────────────────────────────────────

  /// Registers a new user. Returns true on success, false on failure.
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required Gender gender,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Check if email already registered
    if (_registeredUsers.containsKey(email.toLowerCase())) {
      _setError('This email is already registered. Please login instead.');
      _setState(AuthState.error);
      return false;
    }

    final user = UserModel(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      gender: gender,
    );

    _registeredUsers[email.toLowerCase()] = user;
    _setState(AuthState.idle);
    return true;
  }

  // ─── Login ──────────────────────────────────────────────────────────────────

  /// Validates credentials and logs the user in.
  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    await Future.delayed(const Duration(milliseconds: 800));

    final user = _registeredUsers[email.trim().toLowerCase()];

    if (user == null) {
      _setError('No account found with this email. Please register first.');
      _setState(AuthState.error);
      return false;
    }

    if (user.password != password) {
      _setError('Incorrect password. Please try again.');
      _setState(AuthState.error);
      return false;
    }

    _currentUser = user;
    _rememberMe = rememberMe;

    if (rememberMe) {
      await _persistSession(user);
    }

    _setState(AuthState.authenticated);
    return true;
  }

  // ─── Logout ─────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _currentUser = null;
    _rememberMe = false;
    await _clearSession();
    _setState(AuthState.unauthenticated);
  }

  // ─── Session Persistence ────────────────────────────────────────────────────

  Future<void> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('session_email');
      if (email != null && _registeredUsers.containsKey(email)) {
        _currentUser = _registeredUsers[email];
        _setState(AuthState.authenticated);
      }
    } catch (_) {
      // Session load failed silently
    }
  }

  Future<void> _persistSession(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('session_email', user.email);
    } catch (_) {}
  }

  Future<void> _clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_email');
    } catch (_) {}
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void _setState(AuthState state) {
    _authState = state;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
