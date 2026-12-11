import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the auth token in secure storage and the lightweight
/// preferences (active mode) in shared preferences.
class TokenStorage {
  TokenStorage._();

  static const _tokenKey = 'auth_token';
  static const _modeKey = 'active_mode';

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<String?> readToken() => _secure.read(key: _tokenKey);

  static Future<void> saveToken(String token) =>
      _secure.write(key: _tokenKey, value: token);

  static Future<void> clearToken() => _secure.delete(key: _tokenKey);

  static Future<String?> readActiveMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_modeKey);
  }

  static Future<void> saveActiveMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode);
  }

  static Future<void> clearSession() async {
    await _secure.delete(key: _tokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_modeKey);
  }
}
