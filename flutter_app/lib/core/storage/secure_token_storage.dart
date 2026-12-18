import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over encrypted token persistence for testability.
abstract interface class TokenStorage {
  Future<void> saveAccessToken(String token);

  Future<void> saveRefreshToken(String token);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future<void> clearTokens();

  Future<bool> hasTokens();
}

/// Encrypted credential storage backed by [FlutterSecureStorage].
///
/// Never stores tokens in [SharedPreferences] and never logs token values.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  static const String accessTokenKey = 'techhub_access_token';
  static const String refreshTokenKey = 'techhub_refresh_token';

  final FlutterSecureStorage _storage;

  @override
  Future<void> saveAccessToken(String token) {
    return _storage.write(key: accessTokenKey, value: token);
  }

  @override
  Future<void> saveRefreshToken(String token) {
    return _storage.write(key: refreshTokenKey, value: token);
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      saveAccessToken(accessToken),
      saveRefreshToken(refreshToken),
    ]);
  }

  @override
  Future<String?> getAccessToken() {
    return _storage.read(key: accessTokenKey);
  }

  @override
  Future<String?> getRefreshToken() {
    return _storage.read(key: refreshTokenKey);
  }

  @override
  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: accessTokenKey),
      _storage.delete(key: refreshTokenKey),
    ]);
  }

  @override
  Future<bool> hasTokens() async {
    final results = await Future.wait([getAccessToken(), getRefreshToken()]);
    final access = results[0];
    final refresh = results[1];
    return access != null &&
        access.isNotEmpty &&
        refresh != null &&
        refresh.isNotEmpty;
  }
}
