import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/core/storage/writing_draft_storage.dart';
import 'package:techhub_app/features/auth/domain/auth_repository.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/domain/auth_user.dart';

part 'auth_controller.g.dart';

/// Centralized Riverpod authentication controller managing guest mode,
/// session restoration, login, registration, logout, account deletion, and expiry.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  Future<void>? _initInFlight;
  bool _initialized = false;

  @override
  AuthState build() {
    _initialized = false;
    _initInFlight = null;
    Future.microtask(initialize);
    return const AuthState(status: AuthStatus.initializing);
  }

  /// Restores and validates an existing session against the backend once.
  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    final existing = _initInFlight;
    if (existing != null) return existing;

    final future = _runInitialize();
    _initInFlight = future;
    return future.whenComplete(() {
      if (identical(_initInFlight, future)) {
        _initInFlight = null;
      }
    });
  }

  Future<void> _runInitialize() async {
    try {
      final repo = ref.read(authRepositoryProvider);
      final result = await repo.restoreSession();
      if (!ref.mounted) return;

      switch (result) {
        case SessionRestored(:final user):
          state = AuthState(status: AuthStatus.authenticated, user: user);
        case SessionGuest():
          state = const AuthState(status: AuthStatus.guest);
        case SessionExpired(:final errorCode, :final message):
          state = AuthState(
            status: AuthStatus.sessionExpired,
            errorCode: errorCode ?? 'SESSION_EXPIRED',
            errorMessage: message,
          );
      }
      _initialized = true;
    } catch (_) {
      if (!ref.mounted) return;
      _initialized = true;
      state = const AuthState(status: AuthStatus.guest);
    }
  }

  /// Authenticates with email and password. Returns `true` on success.
  Future<bool> login({
    required String email,
    required String password,
    String? deviceName,
  }) {
    return _authenticate(
      (repo) =>
          repo.login(email: email, password: password, deviceName: deviceName),
    );
  }

  /// Registers a new account and signs the user in. Returns `true` on success.
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    String? deviceName,
  }) {
    return _authenticate(
      (repo) => repo.register(
        email: email,
        password: password,
        fullName: fullName,
        deviceName: deviceName,
      ),
    );
  }

  Future<bool> _authenticate(
    Future<AuthUser> Function(AuthRepository repo) action,
  ) async {
    if (state.isLoading) return false;

    state = state.copyWith(
      isLoading: true,
      justSignedOut: false,
      errorCode: null,
      errorMessage: null,
    );

    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await action(repo);
      if (!ref.mounted) return false;
      _initialized = true;
      state = AuthState(status: AuthStatus.authenticated, user: user);
      return true;
    } on ApiException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: state.status == AuthStatus.initializing
            ? AuthStatus.guest
            : state.status,
        isLoading: false,
        errorCode: error.errorCode,
        errorMessage: error.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: state.status == AuthStatus.initializing
            ? AuthStatus.guest
            : state.status,
        isLoading: false,
        errorCode: 'UNKNOWN_ERROR',
      );
      return false;
    }
  }

  /// Revokes the active session on the backend (best effort) and clears local tokens.
  Future<void> logout() async {
    if (state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      errorCode: null,
      errorMessage: null,
    );

    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      if (ref.mounted) {
        _initialized = true;
        state = const AuthState(status: AuthStatus.guest, justSignedOut: true);
      }
    }
  }

  /// Permanently deletes the authenticated account and clears local tokens & data.
  Future<bool> deleteAccount() async {
    if (state.isLoading) return false;
    final deletedUserId = state.user?.id;

    state = state.copyWith(
      isLoading: true,
      errorCode: null,
      errorMessage: null,
    );

    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      if (deletedUserId != null && deletedUserId.isNotEmpty) {
        try {
          await ref.read(appDatabaseProvider).purgeOwnerData(deletedUserId);
        } catch (_) {
          // Best-effort cleanup; DB may be absent or disposed in isolated auth unit tests.
        }
        try {
          await Future.wait([
            ContentDraft.purge(deletedUserId),
            ProductivitySlots.purge(deletedUserId),
          ]);
        } catch (_) {
          // Secure storage cleanup must not reverse a successful account deletion.
        }
      }
      if (!ref.mounted) return false;
      _initialized = true;
      state = const AuthState(status: AuthStatus.guest, justSignedOut: true);
      return true;
    } on ApiException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        isLoading: false,
        errorCode: error.errorCode,
        errorMessage: error.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(isLoading: false, errorCode: 'UNKNOWN_ERROR');
      return false;
    }
  }

  /// Called by the Dio AuthInterceptor when refresh fails permanently.
  void handleSessionExpired() {
    if (!ref.mounted) return;
    _initialized = true;
    state = const AuthState(
      status: AuthStatus.sessionExpired,
      user: null,
      isLoading: false,
      justSignedOut: false,
      errorCode: 'SESSION_EXPIRED',
    );
  }

  /// Clears transient error messages before navigating between auth forms.
  void clearError() {
    if (state.errorCode == null && state.errorMessage == null) return;
    state = state.copyWith(errorCode: null, errorMessage: null);
  }
}
