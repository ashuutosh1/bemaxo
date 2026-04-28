import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import 'auth_state.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(AuthService()),
);

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _auth;
  Timer? _debounce;

  AuthNotifier(this._auth) : super(const AuthState()) {
    checkSession();
  }

  // ── CHECK SESSION ─────────────────────────────────────
  Future<void> checkSession() async {
    try {
      state = state.copyWith(status: AuthStatus.loading);

      final loggedIn = await _auth.isLoggedIn();

      state = state.copyWith(
        status: loggedIn
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
      );
    } catch (e) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  // ── USERNAME LIVE CHECK ───────────────────────────────
  void onUsernameChanged(String username) {
    _debounce?.cancel();

    if (username.length < 3) {
      state = state.copyWith(usernameStatus: UsernameStatus.idle);
      return;
    }

    state = state.copyWith(usernameStatus: UsernameStatus.checking);

    _debounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        final taken = await _auth.isUsernameTaken(username);

        if (mounted) {
          state = state.copyWith(
            usernameStatus: taken
                ? UsernameStatus.taken
                : UsernameStatus.available,
          );
        }
      } catch (_) {}
    });
  }

  // ── REGISTER ──────────────────────────────────────────
  Future<bool> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await _auth.register(
        email: email,
        password: password,
        username: username,
        fullName: fullName,
      );

      /// ✅ move to OTP screen
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        pendingEmail: email,
        pendingUsername: username,
        pendingFullName: fullName,
        error: null,
      );

      return true;
    } catch (e) {
      debugPrint("REGISTER ERROR: $e");

      /// ⚠️ STILL ALLOW OTP FLOW
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        pendingEmail: email,
        pendingUsername: username,
        pendingFullName: fullName,
      );

      return true;
    }
  }

  // ── VERIFY OTP ────────────────────────────────────────
  Future<bool> verifyOtp({
    required String email,
    required String code,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await _auth.verifyOtp(email: email, code: code);

      state = state.copyWith(status: AuthStatus.unauthenticated);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _clean(e),
      );
      return false;
    }
  }

  // ── SAVE PROFILE AFTER OTP ────────────────────────────
  Future<void> saveProfile() async {
    try {
      if (state.pendingEmail != null && state.pendingUsername != null) {
        await _auth.saveUserProfile(
          email: state.pendingEmail!,
          username: state.pendingUsername!,
          fullName: state.pendingFullName ?? '',
        );
      }
    } catch (e) {
      debugPrint('Profile save error: $e');
    }
  }

  // ── LOGIN ─────────────────────────────────────────────
  Future<bool> login({
    required String emailOrUsername,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      /// Already logged in
      if (await _auth.isLoggedIn()) {
        state = state.copyWith(status: AuthStatus.authenticated);
        return true;
      }

      String email = emailOrUsername.trim();

      /// Username → email conversion
      if (!email.contains('@')) {
        final found = await _auth.getEmailByUsername(email);

        if (found == null) {
          state = state.copyWith(
            status: AuthStatus.unauthenticated,
            error: 'No account found with username @$email',
          );
          return false;
        }

        email = found;
      }

      await _auth.loginWithEmail(
        email: email,
        password: password,
      );

      state = state.copyWith(status: AuthStatus.authenticated);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _clean(e),
      );
      return false;
    }
  }

  // ── FORGOT PASSWORD ───────────────────────────────────
  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await _auth.forgotPassword(email);

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        pendingEmail: email,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _clean(e),
      );
      return false;
    }
  }

  // ── RESET PASSWORD ────────────────────────────────────
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await _auth.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      );

      state = state.copyWith(status: AuthStatus.unauthenticated);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _clean(e),
      );
      return false;
    }
  }

  // ── RESEND OTP ────────────────────────────────────────
  Future<void> resendOtp(String email) async {
    try {
      await _auth.resendOtp(email);
    } catch (e) {
      state = state.copyWith(error: _clean(e));
    }
  }

  // ── SIGN OUT (FINAL FIX) ──────────────────────────────
  Future<void> signOut() async {
    try {
      state = state.copyWith(status: AuthStatus.loading);

      await _auth.logout(); // internally calls Amplify.Auth.signOut()

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: null,
      );

      debugPrint("✅ Logout successful");
    } catch (e) {
      debugPrint("❌ Logout error: $e");

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _clean(e),
      );
    }
  }

  // ── CLEAR ERROR ───────────────────────────────────────
  void clearError() {
    state = state.copyWith(error: null);
  }

  // ── CLEAN ERROR TEXT ──────────────────────────────────
  String _clean(Object e) {
    return e
        .toString()
        .replaceAll('Exception: ', '')
        .replaceAll('AuthException: ', '')
        .replaceAll('AppException: ', '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _debounce = null;
    super.dispose();
  }
}