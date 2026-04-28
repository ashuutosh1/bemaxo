import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_api/amplify_api.dart';
import '../../../models/ModelProvider.dart';
import '../../../models/User.dart';
import 'package:amplify_core/amplify_core.dart' as amplify_core;


class AuthService {
  // ── CHECK SESSION ─────────────────────────
  Future<bool> isLoggedIn() async {
    try {
      final session = await Amplify.Auth.fetchAuthSession();
      return session.isSignedIn;
    } catch (_) {
      return false;
    }
  }

  // ── USERNAME CHECK — uses ModelQueries (type-safe, works with apiKey) ──
  Future<bool> isUsernameTaken(String username) async {
    try {
      final request = ModelQueries.list(
        User.classType,
        where: User.USERNAME.eq(username.toLowerCase().trim()),
        limit: 1,
        authorizationMode: APIAuthorizationType.apiKey,
      );
      final response = await Amplify.API.query(request: request).response;
      final items = response.data?.items ?? [];
      return items.isNotEmpty; // true = taken
    } catch (e) {
      safePrint('Username check error: $e');
      return false;
    }
  }

  // ── REGISTER ──────────────────────────────
  Future<void> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    await Amplify.Auth.signUp(
      username: email,
      password: password,
      options: SignUpOptions(
        userAttributes: {
          AuthUserAttributeKey.email: email,
          AuthUserAttributeKey.preferredUsername: username.toLowerCase().trim(),
          AuthUserAttributeKey.name: fullName,
        },
      ),
    );
  }

  // ── VERIFY OTP ────────────────────────────
  Future<void> verifyOtp({
    required String email,
    required String code,
  }) async {
    await Amplify.Auth.confirmSignUp(
      username: email,
      confirmationCode: code,
    );
  }

  // ── SAVE USER PROFILE ─────────────────────
  Future<void> saveUserProfile({
    required String email,
    required String username,
    required String fullName,
  }) async {
    final authUser = await Amplify.Auth.getCurrentUser();
    final now = amplify_core.TemporalDateTime.now();

    final user = User(
      id: authUser.userId,
      username: username.toLowerCase().trim(),
      email: email,
      fullName: fullName,
      followersCount: 0,
      followingCount: 0,
      postsCount: 0,
      isVerified: false,
      createdAt: now,
      updatedAt: now,
    );

    final request = ModelMutations.create(user);
    final response = await Amplify.API.mutate(request: request).response;

    if (response.errors.isNotEmpty) {
      throw Exception(response.errors.first.message);
    }
  }

  // ── LOGIN ─────────────────────────────────
  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await Amplify.Auth.signIn(username: email, password: password);
  }

  // ── GET EMAIL FROM USERNAME — uses ModelQueries (fixes username login) ──
  Future<String?> getEmailByUsername(String username) async {
    try {
      final request = ModelQueries.list(
        User.classType,
        where: User.USERNAME.eq(username.toLowerCase().trim()),
        limit: 1,
        authorizationMode: APIAuthorizationType.apiKey,
      );
      final response = await Amplify.API.query(request: request).response;
      final items = response.data?.items ?? [];
      if (items.isEmpty) return null;
      return items.first?.email;
    } catch (e) {
      safePrint('getEmailByUsername error: $e');
      return null;
    }
  }

  // ── RESEND OTP ────────────────────────────
  Future<void> resendOtp(String email) async {
    await Amplify.Auth.resendSignUpCode(username: email);
  }

  // ── FORGOT PASSWORD ───────────────────────
  Future<void> forgotPassword(String email) async {
    await Amplify.Auth.resetPassword(username: email);
  }

  // ── RESET PASSWORD ────────────────────────
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await Amplify.Auth.confirmResetPassword(
      username: email,
      newPassword: newPassword,
      confirmationCode: code,
    );
  }

  // ── LOGOUT ────────────────────────────────
  Future<void> logout() async {
    await Amplify.Auth.signOut();
  }
}