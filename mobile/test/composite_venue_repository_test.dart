import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/places/composite_venue_repository.dart';
import 'package:worldlens/places/geoapify_nearby_places_repository.dart';
import 'package:worldlens/places/nearby_places_repository.dart';

class _FakeFallbackRepository implements NearbyPlacesRepository {
  _FakeFallbackRepository({
    this.places = const [],
    this.error,
  });

  final List<NearbyPlace> places;
  final NearbyPlacesException? error;
  int calls = 0;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    calls++;
    if (error != null) throw error!;
    return NearbyPlacesResult(
      places: places,
      fetchedAt: DateTime(2026, 12, 20, 1, 0),
      radiusMeters: radiusMeters,
    );
  }

  @override
  void clearCache() {}
}

String _geoapifySampleResponse() => jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [78.48622, 17.59713],
          },
          'properties': {
            'name': 'CMR College Technical Campus',
            'categories': ['education.college', 'education'],
            'lat': 17.59713,
            'lon': 78.48622,
            'formatted': 'Kandlakoya, Hyderabad, Telangana',
            'datasource': {
              'raw': {'osm_id': 738246507, 'osm_type': 'way'},
            },
          },
        },
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [78.48622, 17.60703], // ~1.10 km away
          },
          'properties': {
            'name': 'Outside Radius Cafe',
            'categories': ['catering.cafe'],
            'lat': 17.60703,
            'lon': 78.48622,
          },
        },
      ],
    });

void main() {
  const catalog = VerifiedVenueCatalog();

  group('GeoapifyNearbyPlacesRepository', () {
    test('isConfigured is false when API key is empty', () {
      final repo = GeoapifyNearbyPlacesRepository(apiKey: '');
      addTearDown(repo.dispose);

      expect(repo.isConfigured, isFalse);
    });

    test('parses GeoJSON features, preserves OSM ID, and enforces strict radius',
        () {
      final parsed = GeoapifyNearbyPlacesRepository.parseGeoapifyResponse(
        _geoapifySampleResponse(),
        userLatitude: 17.59713,
        userLongitude: 78.48622,
        maxRadiusMeters: 1000,
      );

      expect(parsed.length, 1);
      final college = parsed.single;
      expect(college.id, 'osm:way:738246507');
      expect(college.category, NearbyPlaceCategory.education);
      expect(college.distanceMeters, lessThanOrEqualTo(1000));
    });

    test('maps Geoapify categories to WorldLens categories', () {
      expect(
        GeoapifyNearbyPlacesRepository.classifyGeoapifyCategories(
          ['education.college'],
        ).$1,
        NearbyPlaceCategory.education,
      );
      expect(
        GeoapifyNearbyPlacesRepository.classifyGeoapifyCategories(
          ['catering.cafe'],
        ).$1,
        NearbyPlaceCategory.cafe,
      );
      expect(
        GeoapifyNearbyPlacesRepository.classifyGeoapifyCategories(
          ['leisure.park'],
        ).$1,
        NearbyPlaceCategory.park,
      );
      expect(
        GeoapifyNearbyPlacesRepository.classifyGeoapifyCategories(
          ['commercial.shopping_mall'],
        ).$1,
        NearbyPlaceCategory.mall,
      );
    });
  });

  group('CompositeVenueRepository', () {
    test('uses fallback directly when Geoapify has no API key', () async {
      final geoapify = GeoapifyNearbyPlacesRepository(apiKey: '');
      addTearDown(geoapify.dispose);

      final fallback = _FakeFallbackRepository(
        places: [
          const NearbyPlace(
            id: 'osm:node:99',
            osmType: 'node',
            osmId: 99,
            name: 'Kandlakoya Oxygen Park',
            category: NearbyPlaceCategory.park,
            rawCategoryLabel: 'Park',
            latitude: 17.5980,
            longitude: 78.4860,
            distanceMeters: 100,
            bearingDegrees: 350,
          ),
        ],
      );

      final composite = CompositeVenueRepository(
        geoapifyRepository: geoapify,
        fallbackRepository: fallback,
        venueCatalog: catalog,
      );

      final result = await composite.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 1000,
      );

      expect(fallback.calls, 1);
      expect(result.places.any((p) => p.name == 'Kandlakoya Oxygen Park'), isTrue);
      expect(result.places.any((p) => p.name == 'CMR Technical Campus'), isTrue);
      expect(result.attribution, contains('OpenStreetMap'));
    });

    test('uses Geoapify when configured and includes Geoapify + OSM attribution',
        () async {
      final geoapify = GeoapifyNearbyPlacesRepository(
        apiKey: 'test-key-not-a-secret',
        client: MockClient(
          (_) async => http.Response(_geoapifySampleResponse(), 200),
        ),
      );
      addTearDown(geoapify.dispose);

      final fallback = _FakeFallbackRepository();
      final composite = CompositeVenueRepository(
        geoapifyRepository: geoapify,
        fallbackRepository: fallback,
        venueCatalog: catalog,
      );

      final result = await composite.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 1000,
      );

      // Overpass fallback is also queried to merge coverage across providers,
      // and both Geoapify and OpenStreetMap attributions are preserved.
      expect(fallback.calls, 1);
      expect(result.places.single.name, 'CMR Technical Campus');
      expect(result.places.single.isVerified, isTrue);
      expect(result.attribution, contains('Geoapify'));
      expect(result.attribution, contains('OpenStreetMap'));
    });

    test('falls back to Overpass when Geoapify returns rate limit 429', () async {
      final geoapify = GeoapifyNearbyPlacesRepository(
        apiKey: 'test-key',
        client: MockClient((_) async => http.Response('rate limited', 429)),
      );
      addTearDown(geoapify.dispose);

      final fallback = _FakeFallbackRepository(
        places: [
          const NearbyPlace(
            id: 'osm:node:42',
            osmType: 'node',
            osmId: 42,
            name: 'Fallback Cafe',
            category: NearbyPlaceCategory.cafe,
            rawCategoryLabel: 'Cafe',
            latitude: 17.5975,
            longitude: 78.4865,
            distanceMeters: 50,
            bearingDegrees: 40,
          ),
        ],
      );

      final composite = CompositeVenueRepository(
        geoapifyRepository: geoapify,
        fallbackRepository: fallback,
        venueCatalog: catalog,
      );

      final result = await composite.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 1000,
      );

      expect(fallback.calls, 1);
      expect(result.places.any((p) => p.name == 'Fallback Cafe'), isTrue);
      expect(result.attribution, contains('OpenStreetMap'));
    });

    test('deduplicates co-located entries preferring richer verified metadata',
        () {
      const osmStub = NearbyPlace(
        id: 'geoapify:abc',
        osmType: 'geoapify',
        osmId: 1,
        name: 'CMR Technical Campus',
        category: NearbyPlaceCategory.education,
        rawCategoryLabel: 'College',
        latitude: 17.59713,
        longitude: 78.48622,
        distanceMeters: 10,
        bearingDegrees: 0,
      );
      const verified = NearbyPlace(
        id: 'osm:way:738246507',
        osmType: 'way',
        osmId: 738246507,
        name: 'CMR Technical Campus',
        category: NearbyPlaceCategory.education,
        rawCategoryLabel: 'College',
        latitude: 17.59713,
        longitude: 78.48622,
        distanceMeters: 10,
        bearingDegrees: 0,
        website: 'https://cmrtc.ac.in/',
        isVerified: true,
      );

      final deduped = CompositeVenueRepository.deduplicatePlaces([
        osmStub,
        verified,
      ]);

      expect(deduped.length, 1);
      expect(deduped.single.id, 'osm:way:738246507');
      expect(deduped.single.isVerified, isTrue);
    });

    test('returns verified venues honestly when all external providers fail',
        () async {
      final fallback = _FakeFallbackRepository(
        error: const NearbyPlacesException(
          type: NearbyPlacesFailureType.networkUnavailable,
          message: 'Offline',
        ),
      );
      final composite = CompositeVenueRepository(
        fallbackRepository: fallback,
        venueCatalog: catalog,
      );

      final result = await composite.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 1000,
      );

      expect(result.places.any((p) => p.name == 'CMR Technical Campus'), isTrue);
      expect(result.attribution, contains('Verified'));
    });

    test('throws when external providers fail and no verified venue is in range',
        () async {
      final fallback = _FakeFallbackRepository(
        error: const NearbyPlacesException(
          type: NearbyPlacesFailureType.networkUnavailable,
          message: 'Offline',
        ),
      );
      final composite = CompositeVenueRepository(
        fallbackRepository: fallback,
        venueCatalog: catalog,
      );

      await expectLater(
        composite.fetchNearby(
          latitude: 12.9716,
          longitude: 77.5946,
          radiusMeters: 1000,
        ),
        throwsA(isA<NearbyPlacesException>()),
      );
    });
  });
}
