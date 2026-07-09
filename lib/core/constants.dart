class AppConstants {
  static const String appName = 'PS4 Rental';

  // Base URL for Laravel API
  // Note: 10.0.2.2 is localhost for Android Emulator. Use 127.0.0.1 for iOS simulator / web.
  static const String baseUrl = 'http://192.168.1.78:8000/api';

  // SharedPreferences Keys
  static const String keyToken = 'auth_token';
  static const String keyUserRole = 'user_role';
  static const String keyUserData = 'user_data';
}
