import 'package:techhub_app/features/auth/domain/auth_user.dart';

/// Result of attempting to restore a persisted session against the backend.
sealed class SessionRestoreResult {
  const SessionRestoreResult();
}

final class SessionRestored extends SessionRestoreResult {
  const SessionRestored(this.user);

  final AuthUser user;
}

final class SessionGuest extends SessionRestoreResult {
  const SessionGuest();
}

final class SessionExpired extends SessionRestoreResult {
  const SessionExpired({this.errorCode, this.message});

  final String? errorCode;
  final String? message;
}

/// Contract for authentication operations backed by FastAPI + secure storage.
abstract interface class AuthRepository {
  Future<SessionRestoreResult> restoreSession();

  Future<AuthUser> login({
    required String email,
    required String password,
    String? deviceName,
  });

  Future<AuthUser> register({
    required String email,
    required String password,
    required String fullName,
    String? deviceName,
  });

  Future<void> logout();

  Future<void> deleteAccount();

  Future<void> clearLocalSession();
}
