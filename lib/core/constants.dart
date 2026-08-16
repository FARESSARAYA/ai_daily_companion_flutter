class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Tasks
  static const String tasks = '/tasks';
  static const String taskFromText = '/tasks/from-text';

  // Chat
  static const String chatMessage = '/chat/message';
  static const String chatHistory = '/chat/history';

  // Analytics
  static const String weeklyAnalytics = '/analytics/weekly';
}

class StorageKeys {
  static const String token = 'auth_token';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String userName = 'user_name';
}
