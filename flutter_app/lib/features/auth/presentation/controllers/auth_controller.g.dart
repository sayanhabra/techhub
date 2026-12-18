// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Centralized Riverpod authentication controller managing guest mode,
/// session restoration, login, registration, logout, account deletion, and expiry.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Centralized Riverpod authentication controller managing guest mode,
/// session restoration, login, registration, logout, account deletion, and expiry.
final class AuthControllerProvider
    extends $NotifierProvider<AuthController, AuthState> {
  /// Centralized Riverpod authentication controller managing guest mode,
  /// session restoration, login, registration, logout, account deletion, and expiry.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthState>(value),
    );
  }
}

String _$authControllerHash() => r'a53514dc38029eaef5a58fb8f36018eacf2b7f7c';

/// Centralized Riverpod authentication controller managing guest mode,
/// session restoration, login, registration, logout, account deletion, and expiry.

abstract class _$AuthController extends $Notifier<AuthState> {
  AuthState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthState, AuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthState, AuthState>,
              AuthState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
