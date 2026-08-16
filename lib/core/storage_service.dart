import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'constants.dart';

/// تخزين آمن مشفّر على الجهاز (Keychain على iOS، Keystore على أندرويد)
/// بنستخدمه لتخزين الـ JWT token بدل ما نحطه بمكان غير آمن
class StorageService {
  static const _storage = FlutterSecureStorage();

  static Future<void> saveToken(String token) =>
      _storage.write(key: StorageKeys.token, value: token);

  static Future<String?> getToken() => _storage.read(key: StorageKeys.token);

  static Future<void> saveUser({
    required String id,
    required String email,
    String? name,
  }) async {
    await _storage.write(key: StorageKeys.userId, value: id);
    await _storage.write(key: StorageKeys.userEmail, value: email);
    if (name != null) {
      await _storage.write(key: StorageKeys.userName, value: name);
    }
  }

  static Future<Map<String, String?>> getUser() async {
    return {
      'id': await _storage.read(key: StorageKeys.userId),
      'email': await _storage.read(key: StorageKeys.userEmail),
      'name': await _storage.read(key: StorageKeys.userName),
    };
  }

  /// تسجيل الخروج - مسح كل شي مخزّن
  static Future<void> clearAll() => _storage.deleteAll();
}
