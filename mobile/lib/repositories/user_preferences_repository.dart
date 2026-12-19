import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_preferences.dart';

/// Persistence boundary for user settings & discovery preferences.
abstract class UserPreferencesRepository {
  Future<UserPreferences> loadPreferences();
  Future<void> savePreferences(UserPreferences preferences);
}

/// Local `SharedPreferences`-backed [UserPreferencesRepository].
class LocalUserPreferencesRepository implements UserPreferencesRepository {
  const LocalUserPreferencesRepository({
    this.storageKey = defaultStorageKey,
  });

  static const String defaultStorageKey = 'worldlens_user_preferences_v1';
  final String storageKey;

  @override
  Future<UserPreferences> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.trim().isEmpty) {
        return const UserPreferences();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserPreferences.fromJson(decoded);
      }
      if (decoded is Map) {
        return UserPreferences.fromJson(
          decoded.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
      return const UserPreferences();
    } catch (_) {
      return const UserPreferences();
    }
  }

  @override
  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(preferences.toJson()));
    } catch (_) {
      // Ignore storage write errors cleanly.
    }
  }
}
