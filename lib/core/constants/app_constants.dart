/// Core application constants
class AppConstants {
  AppConstants._();

  static const String appName = 'Tourist Guide';
  static const String appVersion = '1.0.0';

  // Hive box names
  static const String favoritesBox = 'favorites_box';
  static const String destinationsCacheBox = 'destinations_cache_box';
  static const String settingsBox = 'settings_box';

  // SharedPreferences keys
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';

  // Pagination
  static const int pageSize = 10;

  // Debounce duration for search
  static const int searchDebounceMs = 400;

  // Cache duration (in hours)
  static const int cacheDurationHours = 24;

  // Animation durations
  static const int shortAnimMs = 200;
  static const int mediumAnimMs = 400;
  static const int longAnimMs = 600;
}
