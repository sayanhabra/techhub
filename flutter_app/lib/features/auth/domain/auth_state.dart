import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:techhub_app/features/auth/domain/auth_user.dart';

part 'auth_state.freezed.dart';

/// Authentication lifecycle state for TechHub+.
enum AuthStatus { initializing, guest, authenticated, sessionExpired }

/// Immutable Riverpod authentication state exposed to UI and router guards.
@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    required AuthStatus status,
    AuthUser? user,
    @Default(false) bool isLoading,
    @Default(false) bool justSignedOut,
    String? errorCode,
    String? errorMessage,
  }) = _AuthState;

  bool get isInitializing => status == AuthStatus.initializing;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  bool get isGuest =>
      status == AuthStatus.guest || status == AuthStatus.sessionExpired;
}
