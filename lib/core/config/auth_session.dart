import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// JWT 로그인 세션.
///
/// 토큰은 가능하면 OS 보안 저장소에 둔다. 플러그인을 쓸 수 없으면
/// 예전 SharedPreferences 값을 읽고, 옮긴 뒤에는 그 복사본을 지운다.
class AuthSession {
  AuthSession._();

  static const String _tokenKey = 'jaso_access_token';
  static const String _userIdKey = 'jaso_auth_user_id';
  static const String _emailKey = 'jaso_auth_email';
  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  static String? accessToken;
  static String? userId;
  static String? email;

  static bool get isLoggedIn => accessToken != null && accessToken!.trim().isNotEmpty;

  static Future<void> load() async {
    try {
      accessToken = await _secure.read(key: _tokenKey);
      userId = await _secure.read(key: _userIdKey);
      email = await _secure.read(key: _emailKey);
      if (!isLoggedIn) {
        await _migrateFromPreferences();
      }
    } catch (_) {
      await _loadPreferences();
    }
  }

  static Future<void> save({
    required String token,
    required String id,
    required String userEmail,
  }) async {
    accessToken = token;
    userId = id;
    email = userEmail;
    try {
      await _secure.write(key: _tokenKey, value: token);
      await _secure.write(key: _userIdKey, value: id);
      await _secure.write(key: _emailKey, value: userEmail);
      await _clearPreferences();
    } catch (_) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userIdKey, id);
      await prefs.setString(_emailKey, userEmail);
    }
  }

  static Future<void> clear() async {
    accessToken = null;
    userId = null;
    email = null;
    try {
      await _secure.delete(key: _tokenKey);
      await _secure.delete(key: _userIdKey);
      await _secure.delete(key: _emailKey);
    } catch (_) {
      // 보안 저장소를 못 열어도 메모리 세션은 비운다.
    }
    await _clearPreferences();
  }

  static Future<void> _migrateFromPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString(_tokenKey);
    if (token == null || token.trim().isEmpty) {
      return;
    }
    accessToken = token;
    userId = prefs.getString(_userIdKey);
    email = prefs.getString(_emailKey);
    await _secure.write(key: _tokenKey, value: token);
    if (userId != null) {
      await _secure.write(key: _userIdKey, value: userId);
    }
    if (email != null) {
      await _secure.write(key: _emailKey, value: email);
    }
    await _clearPreferences();
  }

  static Future<void> _loadPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    accessToken = prefs.getString(_tokenKey);
    userId = prefs.getString(_userIdKey);
    email = prefs.getString(_emailKey);
  }

  static Future<void> _clearPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_emailKey);
  }
}
