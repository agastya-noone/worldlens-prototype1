import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/nearby_place.dart';

/// Persistence boundary for user-bookmarked venues (local now, syncable later).
abstract class SavedItemsRepository {
  Future<List<NearbyPlace>> loadSavedVenues();
  Future<void> saveAllVenues(List<NearbyPlace> venues);
  Future<void> clearAll();
}

/// Local `SharedPreferences`-backed [SavedItemsRepository].
class LocalSavedItemsRepository implements SavedItemsRepository {
  const LocalSavedItemsRepository({
    this.storageKey = defaultStorageKey,
  });

  static const String defaultStorageKey = 'worldlens_saved_venues_v1';
  final String storageKey;

  @override
  Future<List<NearbyPlace>> loadSavedVenues() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final parsed = <NearbyPlace>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final place = NearbyPlace.fromJson(item);
          if (place != null) parsed.add(place);
        } else if (item is Map) {
          final place = NearbyPlace.fromJson(
            item.map((k, v) => MapEntry(k.toString(), v)),
          );
          if (place != null) parsed.add(place);
        }
      }
      return parsed;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveAllVenues(List<NearbyPlace> venues) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(venues.map((v) => v.toJson()).toList());
      await prefs.setString(storageKey, encoded);
    } catch (_) {
      // Ignore storage write errors cleanly.
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(storageKey);
    } catch (_) {
      // Ignore storage removal errors cleanly.
    }
  }
}
