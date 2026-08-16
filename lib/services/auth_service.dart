import '../core/api_client.dart';
import '../core/constants.dart';
import '../core/storage_service.dart';
import '../models/user.dart';

class AuthService {
  final _api = ApiClient.instance;

  /// POST /auth/register -> { message, token, user }
  Future<AppUser> register({
    required String email,
    required String password,
    String? name,
  }) async {
    final res = await _api.post(ApiConstants.register, data: {
      'email': email,
      'password': password,
      if (name != null && name.isNotEmpty) 'name': name,
    });
    return _persistSession(res);
  }

  /// POST /auth/login -> { message, token, user }
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final res = await _api.post(ApiConstants.login, data: {
      'email': email,
      'password': password,
    });
    return _persistSession(res);
  }

  /// GET /auth/me -> { user }
  Future<AppUser> fetchProfile() async {
    final res = await _api.get(ApiConstants.me);
    return AppUser.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<void> logout() => StorageService.clearAll();

  Future<AppUser> _persistSession(Map<String, dynamic> res) async {
    final token = res['token'] as String;
    final userJson = res['user'] as Map<String, dynamic>;
    final user = AppUser.fromJson(userJson);

    await StorageService.saveToken(token);
    await StorageService.saveUser(
      id: user.id,
      email: user.email,
      name: user.name,
    );
    return user;
  }
}
