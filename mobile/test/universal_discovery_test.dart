import 'package:backend_client/backend_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import 'package:worldlens/backend/serverpod_gateway.dart';
import 'package:worldlens/backend/serverpod_nearby_places_repository.dart';
import 'package:worldlens/camera/venue_signage_recognizer.dart';
import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/places/composite_venue_repository.dart';
import 'package:worldlens/places/nearby_places_controller.dart';
import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/sensors/location_session_controller.dart';

class _StubRepo implements NearbyPlacesRepository {
  _StubRepo({this.places = const [], this.error, this.attribution = 'OSM'});

  final List<NearbyPlace> places;
  final NearbyPlacesException? error;
  final String attribution;
  final List<String?> categoriesRequested = [];
  final List<int> radiiRequested = [];

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    categoriesRequested.add(category);
    radiiRequested.add(radiusMeters);
    if (error != null) throw error!;
    return NearbyPlacesResult(
      places: places,
      fetchedAt: DateTime(2026, 12, 20),
      radiusMeters: radiusMeters,
      attribution: attribution,
    );
  }

  @override
  void clearCache() {}
}

class _FixedLocBackend implements LocationBackend {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition() async => Position(
        latitude: 17.59713,
        longitude: 78.48622,
        timestamp: DateTime(2026, 12, 20),
        accuracy: 6.0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );

  @override
  Stream<Position> getPositionStream() => const Stream<Position>.empty();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

void main() {
  const catalog = VerifiedVenueCatalog();

  const restaurant = NearbyPlace(
    id: 'google_places:r1',
    osmType: 'google_places',
    provider: 'google_places',
    providerPlaceId: 'r1',
    name: 'Bawarchi Spice House',
    category: NearbyPlaceCategory.restaurant,
    rawCategoryLabel: 'Restaurant',
    latitude: 17.5980,
    longitude: 78.4865,
    distanceMeters: 100,
    bearingDegrees: 10,
    rating: 4.5,
    userRatingCount: 340,
  );

  const cafe = NearbyPlace(
    id: 'osm:node:55',
    osmType: 'node',
    osmId: 55,
    name: 'Campus Roast Cafe',
    category: NearbyPlaceCategory.cafe,
    rawCategoryLabel: 'Cafe',
    latitude: 17.5978,
    longitude: 78.4860,
    distanceMeters: 80,
    bearingDegrees: 350,
  );

  group('Universal nearby discovery merge, cache, category & fallback', () {
    test('merges Google primary, Overpass fallback, and verified campuses',
        () async {
      final composite = CompositeVenueRepository(
        primaryRepository: _StubRepo(
          places: const [restaurant],
          attribution: 'Google Maps',
        ),
        fallbackRepository: _StubRepo(
          places: const [cafe],
          attribution: 'Data © OpenStreetMap contributors',
        ),
        venueCatalog: catalog,
      );

      final result = await composite.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 50000,
      );

      expect(result.places.any((p) => p.name == 'Bawarchi Spice House'), isTrue);
      expect(result.places.any((p) => p.name == 'Campus Roast Cafe'), isTrue);
      expect(result.places.any((p) => p.name == 'CMR Technical Campus'), isTrue);
      expect(result.attribution, contains('Google Maps'));
      expect(result.attribution, contains('OpenStreetMap'));
    });

    test('primary failure preserves fallback results; fallback failure preserves primary',
        () async {
      final whenPrimaryFails = CompositeVenueRepository(
        primaryRepository: _StubRepo(
          error: const NearbyPlacesException(
            type: NearbyPlacesFailureType.timeout,
            message: 'Timeout',
          ),
        ),
        fallbackRepository: _StubRepo(places: const [cafe]),
        venueCatalog: catalog,
      );
      final r1 = await whenPrimaryFails.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 5000,
      );
      expect(r1.places.any((p) => p.name == 'Campus Roast Cafe'), isTrue);

      final whenFallbackFails = CompositeVenueRepository(
        primaryRepository: _StubRepo(places: const [restaurant]),
        fallbackRepository: _StubRepo(
          error: const NearbyPlacesException(
            type: NearbyPlacesFailureType.serverError,
            message: 'Overpass 504',
          ),
        ),
        venueCatalog: catalog,
      );
      final r2 = await whenFallbackFails.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 5000,
      );
      expect(r2.places.any((p) => p.name == 'Bawarchi Spice House'), isTrue);
    });

    test('NearbyPlacesController re-queries repository when category or radius changes',
        () async {
      final repo = _StubRepo(places: const [restaurant]);
      final location = LocationSessionController(backend: _FixedLocBackend());
      addTearDown(location.dispose);
      await location.start();

      final controller = NearbyPlacesController(
        locationController: location,
        repository: repo,
        initialRadiusMeters: 50000,
      );
      addTearDown(controller.dispose);

      await controller.ensureLoaded();
      expect(repo.radiiRequested.last, 50000);
      expect(repo.categoriesRequested.last, 'all');

      controller.setCategory(NearbyPlaceCategory.restaurant);
      await Future<void>.delayed(Duration.zero);
      expect(repo.categoriesRequested.last, 'restaurant');
      expect(controller.filteredPlaces.single.name, 'Bawarchi Spice House');
    });

    test('ServerpodNearbyPlacesRepository invalidates cache per category and never caches errors',
        () async {
      var calls = 0;
      var failFirst = true;
      final repo = ServerpodNearbyPlacesRepository(
        searchCall: ({
          required double latitude,
          required double longitude,
          required int radiusMeters,
          String? category,
        }) async {
          calls++;
          if (failFirst) {
            failFirst = false;
            throw Exception('Offline');
          }
          return category == 'restaurant' ? const [restaurant] : const [cafe];
        },
      );

      await expectLater(
        repo.fetchNearby(
          latitude: 17.59713,
          longitude: 78.48622,
          radiusMeters: 50000,
          category: 'restaurant',
        ),
        throwsA(isA<NearbyPlacesException>()),
      );

      final rest = await repo.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 50000,
        category: 'restaurant',
      );
      expect(rest.places.single.name, 'Bawarchi Spice House');

      // Different category must miss cache and query again.
      final cafes = await repo.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 50000,
        category: 'cafe',
      );
      expect(cafes.places.single.name, 'Campus Roast Cafe');
      expect(calls, 3);
    });

    test('IIT Bombay OCR recognition remains independent of Hyderabad 50 km radius',
        () {
      const matcher = VenueSignageMatcher(venueCatalog: catalog);
      final match = matcher.match(
        text: 'IIT Bombay',
        location: LocationSnapshot(
          latitude: 17.59713,
          longitude: 78.48622,
          accuracyMeters: 6.0,
          timestamp: DateTime(2026, 12, 20),
        ),
      );
      expect(match, isNotNull);
      expect(match!.venue.id, VerifiedVenueCatalog.iitBombayCanonicalId);
    });

    test('ServerpodGateway.mapDiscoveredPlace preserves Google and OSM identity without fake osmId: 0',
        () {
      final googleDto = api.DiscoveredPlace(
        id: 'google_places:ChIJ_real_place_123',
        name: 'Paradise Biryani',
        category: 'restaurant',
        rawCategoryLabel: 'Restaurant',
        latitude: 17.5990,
        longitude: 78.4870,
        address: 'Medchal Road, Hyderabad',
        website: 'https://paradise.example.com',
        googleMapsUri: 'https://maps.google.com/?cid=123',
        rating: 4.3,
        userRatingCount: 520,
        source: 'google_places',
        isVerified: false,
      );

      final googlePlace = ServerpodGateway.mapDiscoveredPlace(
        googleDto,
        userLatitude: 17.59713,
        userLongitude: 78.48622,
      );

      expect(googlePlace.id, 'google_places:ChIJ_real_place_123');
      expect(googlePlace.provider, 'google_places');
      expect(googlePlace.providerPlaceId, 'ChIJ_real_place_123');
      expect(googlePlace.osmId, isNull);
      expect(googlePlace.rating, 4.3);
      expect(googlePlace.userRatingCount, 520);
      expect(googlePlace.googleMapsUri, 'https://maps.google.com/?cid=123');

      final osmDto = api.DiscoveredPlace(
        id: 'osm:way:738246507',
        name: 'CMR Technical Campus',
        category: 'education',
        rawCategoryLabel: 'College',
        latitude: 17.59713,
        longitude: 78.48622,
        source: 'worldlens_verified',
        isVerified: true,
      );

      final osmPlace = ServerpodGateway.mapDiscoveredPlace(
        osmDto,
        userLatitude: 17.59713,
        userLongitude: 78.48622,
      );
      expect(osmPlace.provider, 'osm');
      expect(osmPlace.osmType, 'way');
      expect(osmPlace.osmId, 738246507);
      expect(osmPlace.isVerified, isTrue);

      // Deduplication must keep distinct Google and OSM records with null osmId.
      const otherGooglePlace = NearbyPlace(
        id: 'google_places:ChIJ_other_456',
        osmType: 'google_places',
        provider: 'google_places',
        providerPlaceId: 'ChIJ_other_456',
        name: 'Another Restaurant',
        category: NearbyPlaceCategory.restaurant,
        rawCategoryLabel: 'Restaurant',
        latitude: 17.5990,
        longitude: 78.4870,
        distanceMeters: 220,
        bearingDegrees: 25,
      );
      final deduped = CompositeVenueRepository.deduplicatePlaces([
        googlePlace,
        otherGooglePlace,
      ]);
      expect(deduped.length, 2);

      // Provider identity survives copyWith and JSON serialization.
      final copied = googlePlace.copyWith(distanceMeters: 250);
      expect(copied.provider, 'google_places');
      expect(copied.providerPlaceId, 'ChIJ_real_place_123');
      expect(copied.osmId, isNull);

      final roundTrip = NearbyPlace.fromJson(copied.toJson());
      expect(roundTrip, isNotNull);
      expect(roundTrip!.provider, 'google_places');
      expect(roundTrip.providerPlaceId, 'ChIJ_real_place_123');
      expect(roundTrip.osmId, isNull);
      expect(roundTrip.rating, 4.3);
      expect(roundTrip.userRatingCount, 520);
      expect(roundTrip.googleMapsUri, 'https://maps.google.com/?cid=123');
    });
  });
}
