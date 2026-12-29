import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStore {
  const SecureTokenStore();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'claim_fight_access_token';
  static const _userKey = 'claim_fight_user_id';

  Future<void> saveSession({
    required String token,
    required String userId,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: userId);
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<String?> getUserId() => _storage.read(key: _userKey);

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}
