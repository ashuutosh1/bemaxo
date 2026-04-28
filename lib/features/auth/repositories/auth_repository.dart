import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_core/amplify_core.dart' as amplify_core;
import '../../../models/ModelProvider.dart';
import '../../../models/User.dart';
import '../../../shared/errors/app_exception.dart' hide AuthException;

class AuthRepository {
  // ─────────────────────────────────────────────────────
  // USERNAME UNIQUENESS CHECK
  // ─────────────────────────────────────────────────────
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final request = ModelQueries.list(
        User.classType,
        where: User.USERNAME.eq(username.toLowerCase().trim()),
        limit: 1,
        authorizationMode: APIAuthorizationType.apiKey,
      );
      final response = await Amplify.API.query(request: request).response;
      final items = response.data?.items ?? [];
      return items.isEmpty;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException('Failed to check username: $e');
    }
  }

  // ─────────────────────────────────────────────────────
  // SIGN UP
  // ─────────────────────────────────────────────────────
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    try {
      final available = await isUsernameAvailable(username);
      if (!available) {
        throw AppException(
          'Username @$username is already taken. Please choose another.',
          code: 'USERNAME_TAKEN',
        );
      }

      return await Amplify.Auth.signUp(
        username: email,
        password: password,
        options: SignUpOptions(
          userAttributes: {
            AuthUserAttributeKey.email: email,
            AuthUserAttributeKey.preferredUsername: username
                .toLowerCase()
                .trim(),
            AuthUserAttributeKey.name: fullName,
          },
        ),
      );
    } on AppException {
      rethrow;
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  // ─────────────────────────────────────────────────────
  // CONFIRM SIGN UP (OTP)
  // ─────────────────────────────────────────────────────
  Future<SignUpResult> confirmSignUp({
    required String email,
    required String confirmationCode,
  }) async {
    try {
      return await Amplify.Auth.confirmSignUp(
        username: email,
        confirmationCode: confirmationCode,
      );
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  // ─────────────────────────────────────────────────────
  // CREATE USER PROFILE IN DYNAMODB
  // Called after OTP verification is complete
  // ─────────────────────────────────────────────────────
  Future<void> createUserProfile({
    required String userId,
    required String username,
    required String email,
    required String fullName,
  }) async {
    try {
      final now = amplify_core.TemporalDateTime.now();

      final user = User(
        id: userId,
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
        throw AppException(
          'Failed to create profile: ${response.errors.first.message}',
        );
      }
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException('Failed to create user profile: $e');
    }
  }

  // ─────────────────────────────────────────────────────
  // SIGN IN (Email or Username)
  // ─────────────────────────────────────────────────────
  Future<SignInResult> signIn({
    required String emailOrUsername,
    required String password,
  }) async {
    try {
      String loginId = emailOrUsername.trim();

      if (!loginId.contains('@')) {
        final email = await _getEmailByUsername(loginId);
        if (email == null) {
          throw AppException('No account found with username @$loginId');
        }
        loginId = email;
      }

      return await Amplify.Auth.signIn(username: loginId, password: password);
    } on AppException {
      rethrow;
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  // ─────────────────────────────────────────────────────
  // GET EMAIL BY USERNAME (for username login)
  // ─────────────────────────────────────────────────────
  Future<String?> _getEmailByUsername(String username) async {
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
      return null;
    }
  }

  // ─────────────────────────────────────────────────────
  // SIGN OUT
  // ─────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await Amplify.Auth.signOut();
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  // ─────────────────────────────────────────────────────
  // GET CURRENT USER
  // ─────────────────────────────────────────────────────
  Future<AuthUser?> getCurrentUser() async {
    try {
      return await Amplify.Auth.getCurrentUser();
    } on AuthException {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────
  // FETCH SESSION
  // ─────────────────────────────────────────────────────
  Future<AuthSession> fetchSession() async {
    return await Amplify.Auth.fetchAuthSession();
  }

  // ─────────────────────────────────────────────────────
  // RESEND CODE
  // ─────────────────────────────────────────────────────
  Future<ResendSignUpCodeResult> resendCode(String email) async {
    try {
      return await Amplify.Auth.resendSignUpCode(username: email);
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  // ─────────────────────────────────────────────────────
  // FORGOT PASSWORD
  // ─────────────────────────────────────────────────────
  Future<ResetPasswordResult> forgotPassword(String email) async {
    try {
      return await Amplify.Auth.resetPassword(username: email);
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  // ─────────────────────────────────────────────────────
  // CONFIRM FORGOT PASSWORD
  // ─────────────────────────────────────────────────────
  Future<ResetPasswordResult> confirmForgotPassword({
    required String email,
    required String newPassword,
    required String confirmationCode,
  }) async {
    try {
      return await Amplify.Auth.confirmResetPassword(
        username: email,
        newPassword: newPassword,
        confirmationCode: confirmationCode,
      );
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }
}
