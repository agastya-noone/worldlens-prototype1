import 'package:flutter_test/flutter_test.dart';

import 'package:worldlens/camera/venue_signage_recognizer.dart';
import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/models/user_preferences.dart';
import 'package:worldlens/places/composite_venue_repository.dart';
import 'package:worldlens/places/nearby_places_controller.dart';
import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/places/overpass_nearby_places_repository.dart';
import 'package:worldlens/sensors/location_session_controller.dart';

class _ManyPlacesFallback implements NearbyPlacesRepository {
  _ManyPlacesFallback(this.places);

  final List<NearbyPlace> places;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    return NearbyPlacesResult(
      places: places,
      fetchedAt: DateTime(2026, 12, 20),
      radiusMeters: radiusMeters,
    );
  }

  @override
  void clearCache() {}
}

void main() {
  const catalog = VerifiedVenueCatalog();
  const matcher = VenueSignageMatcher(venueCatalog: catalog);

  group('IIT Bombay verified catalog & GPS-independent OCR', () {
    test('matches IITB, IIT Bombay, and full name regardless of GPS location',
        () {
      final farHyderabadFix = LocationSnapshot(
        latitude: 17.59713,
        longitude: 78.48622,
        accuracyMeters: 8.0,
        timestamp: DateTime(2026, 12, 20),
      );

      for (final text in [
        'IITB',
        'IIT Bombay',
        'Welcome to Indian Institute of Technology Bombay, Powai',
        'I1TB',
      ]) {
        final match = matcher.match(text: text, location: farHyderabadFix);
        expect(match, isNotNull, reason: 'Failed for: $text');
        expect(match!.venue.id, VerifiedVenueCatalog.iitBombayCanonicalId);
        expect(
          match.venue.officialName,
          'Indian Institute of Technology Bombay',
        );
        expect(match.distanceMeters, isNotNull);
        expect(match.distanceMeters!, greaterThan(500000));
      }

      // Ambiguous test still rejected.
      expect(matcher.match(text: 'IITB vs CBIT', location: null), isNull);
    });
  });

  group('50 km nearby discovery radius & result cap', () {
    test('availableRadiiMeters exposes all 7 choices up to 50 km', () {
      expect(NearbyPlacesController.availableRadiiMeters, [
        500,
        1000,
        2000,
        5000,
        10000,
        25000,
        50000,
      ]);
    });

    test('UserPreferences persists 50 km radius and clamps larger values', () {
      final saved = const UserPreferences(defaultRadiusMeters: 50000).toJson();
      final restored = UserPreferences.fromJson(saved);
      expect(restored.defaultRadiusMeters, 50000);

      final clamped = UserPreferences.fromJson({'defaultRadiusMeters': 90000});
      expect(clamped.defaultRadiusMeters, 50000);
    });

    test('Overpass query accepts 50 km radius', () {
      final query = OverpassNearbyPlacesRepository.buildOverpassQuery(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 50000,
      );
      expect(query, contains('around:50000,'));
    });

    test('CompositeVenueRepository caps 50 km results cleanly at maxResults',
        () async {
      final many = List.generate(
        180,
        (i) => NearbyPlace(
          id: 'osm:node:$i',
          osmType: 'node',
          osmId: i,
          name: 'Place $i',
          category: NearbyPlaceCategory.cafe,
          rawCategoryLabel: 'Cafe',
          latitude: 17.59713 + (i * 0.0005),
          longitude: 78.48622,
          distanceMeters: i * 50.0,
          bearingDegrees: 0,
        ),
      );
      final repo = CompositeVenueRepository(
        fallbackRepository: _ManyPlacesFallback(many),
        venueCatalog: catalog,
        maxResults: 120,
      );

      final result = await repo.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 50000,
      );
      expect(result.places.length, 120);
      expect(
        result.places.every((p) => p.distanceMeters <= 50000),
        isTrue,
      );
    });
  });
}
