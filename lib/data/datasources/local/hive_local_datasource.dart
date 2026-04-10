import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../models/destination_model.dart';

/// Local persisted data source using Hive for caching destinations
/// and SharedPreferences for simple key-value settings.
class HiveLocalDataSource {
  final Box _destinationsBox;
  final Box _favoritesBox;

  HiveLocalDataSource({
    required Box destinationsBox,
    required Box favoritesBox,
  })  : _destinationsBox = destinationsBox,
        _favoritesBox = favoritesBox;

  // ===================== Destinations Cache =====================

  /// Caches a list of destinations to the Hive box as JSON strings.
  Future<void> cacheDestinations(List<DestinationModel> destinations) async {
    final jsonList = destinations.map((d) => jsonEncode(d.toJson())).toList();
    await _destinationsBox.put('all', jsonList);
    await _destinationsBox.put(
        'cached_at', DateTime.now().toIso8601String());
  }

  /// Returns cached destinations, or throws [CacheException] if not found/expired.
  List<DestinationModel> getCachedDestinations() {
    final cachedAt = _destinationsBox.get('cached_at') as String?;
    if (cachedAt == null) throw const CacheException();
    final cacheTime = DateTime.parse(cachedAt);
    if (DateTime.now().difference(cacheTime).inHours >
        AppConstants.cacheDurationHours) {
      throw const CacheException(message: 'Cache expired');
    }
    final jsonList = _destinationsBox.get('all') as List<dynamic>?;
    if (jsonList == null) throw const CacheException();
    return jsonList
        .map((j) => DestinationModel.fromJson(
            jsonDecode(j as String) as Map<String, dynamic>))
        .toList();
  }

  // ===================== Favorites =====================

  /// Returns all favorite destinations stored in Hive.
  List<DestinationModel> getFavorites() {
    final keys = _favoritesBox.keys.toList();
    return keys.map((k) {
      final json =
          jsonDecode(_favoritesBox.get(k) as String) as Map<String, dynamic>;
      return DestinationModel.fromJson(json);
    }).toList();
  }

  /// Saves a destination as a favorite.
  Future<void> saveFavorite(DestinationModel destination) async {
    await _favoritesBox.put(destination.id, jsonEncode(destination.toJson()));
  }

  /// Removes a destination from favorites by ID.
  Future<void> removeFavorite(String destinationId) async {
    await _favoritesBox.delete(destinationId);
  }

  /// Returns true if the destination is bookmarked.
  bool isFavorite(String destinationId) {
    return _favoritesBox.containsKey(destinationId);
  }

  /// Clears all favorites (used in testing).
  Future<void> clearFavorites() async {
    await _favoritesBox.clear();
  }
}

/// Manages auth token persistence via SharedPreferences.
class AuthLocalDataSource {
  final SharedPreferences _prefs;

  AuthLocalDataSource(this._prefs);

  String? getToken() => _prefs.getString(AppConstants.authTokenKey);

  Future<void> saveAuthData({
    required String token,
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    await _prefs.setString(AppConstants.authTokenKey, token);
    await _prefs.setString(AppConstants.userIdKey, userId);
    await _prefs.setString(AppConstants.userNameKey, userName);
    await _prefs.setString(AppConstants.userEmailKey, userEmail);
  }

  Future<void> clearAuthData() async {
    await _prefs.remove(AppConstants.authTokenKey);
    await _prefs.remove(AppConstants.userIdKey);
    await _prefs.remove(AppConstants.userNameKey);
    await _prefs.remove(AppConstants.userEmailKey);
  }

  bool isAuthenticated() {
    final token = _prefs.getString(AppConstants.authTokenKey);
    return token != null && token.isNotEmpty;
  }

  Map<String, String?> getUserData() {
    return {
      'id': _prefs.getString(AppConstants.userIdKey),
      'name': _prefs.getString(AppConstants.userNameKey),
      'email': _prefs.getString(AppConstants.userEmailKey),
    };
  }
}
