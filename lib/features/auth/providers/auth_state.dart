enum AuthStatus { loading, authenticated, unauthenticated }

enum UsernameStatus { idle, checking, available, taken }

class AuthState {
  final AuthStatus     status;
  final UsernameStatus usernameStatus;
  final String?        error;
  final String?        pendingEmail;
  final String?        pendingUsername;
  final String?        pendingFullName;

  const AuthState({
    this.status         = AuthStatus.loading,
    this.usernameStatus = UsernameStatus.idle,
    this.error,
    this.pendingEmail,
    this.pendingUsername,
    this.pendingFullName,
  });

  AuthState copyWith({
    AuthStatus?     status,
    UsernameStatus? usernameStatus,
    String?         error,
    String?         pendingEmail,
    String?         pendingUsername,
    String?         pendingFullName,
  }) {
    return AuthState(
      status:          status          ?? this.status,
      usernameStatus:  usernameStatus  ?? this.usernameStatus,
      error:           error,
      pendingEmail:    pendingEmail    ?? this.pendingEmail,
      pendingUsername: pendingUsername ?? this.pendingUsername,
      pendingFullName: pendingFullName ?? this.pendingFullName,
    );
  }
}