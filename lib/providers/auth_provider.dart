import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../core/storage_service.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus status = AuthStatus.unknown;
  AppUser? currentUser;
  String? errorMessage;
  bool isLoading = false;

  /// يتنفّذ عند فتح التطبيق: يتحقق إذا في توكن مخزّن ومازال صالح
  Future<void> tryAutoLogin() async {
    await Future.delayed(const Duration(seconds: 5));
    final token = await StorageService.getToken();
    if (token == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      currentUser = await _authService.fetchProfile();
      status = AuthStatus.authenticated;
    } catch (_) {
      await StorageService.clearAll();
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) => _runAuthAction(
        () => _authService.login(email: email, password: password),
      );

  Future<bool> register(String email, String password, String? name) =>
      _runAuthAction(
        () =>
            _authService.register(email: email, password: password, name: name),
      );

  Future<bool> _runAuthAction(Future<AppUser> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      currentUser = await action();
      status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    currentUser = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
