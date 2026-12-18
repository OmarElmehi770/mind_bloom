import 'package:shared_preferences/shared_preferences.dart';

/// Persists the session token on the device.
abstract interface class AuthLocalDataSource {
  Future<String?> readToken();
  Future<void> saveToken(String token);
  Future<void> clear();
}

class SharedPrefsAuthLocalDataSource implements AuthLocalDataSource {
  const SharedPrefsAuthLocalDataSource(this._prefs);

  final SharedPreferences _prefs;
  static const _tokenKey = 'auth_token';

  @override
  Future<String?> readToken() async => _prefs.getString(_tokenKey);

  @override
  Future<void> saveToken(String token) => _prefs.setString(_tokenKey, token);

  @override
  Future<void> clear() => _prefs.remove(_tokenKey);
}
