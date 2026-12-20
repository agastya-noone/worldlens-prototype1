import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:worldlens/data/app_state.dart';
import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/models/user_preferences.dart';
import 'package:worldlens/models/venue_event.dart';
import 'package:worldlens/models/venue_offer.dart';
import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/places/venue_intelligence_repository.dart';
import 'package:worldlens/repositories/event_repository.dart';
import 'package:worldlens/repositories/offer_repository.dart';
import 'package:worldlens/repositories/user_preferences_repository.dart';
import 'package:worldlens/screens/profile_screen.dart';
import 'package:worldlens/screens/venue_details_screen.dart';
import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/theme/worldlens_theme.dart';

class _IdleLocationBackend implements LocationBackend {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition() async => throw TimeoutException('None');

  @override
  Stream<Position> getPositionStream() => const Stream.empty();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

class _EmptyPlacesRepo implements NearbyPlacesRepository {
  var clearCalls = 0;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    return NearbyPlacesResult(
      places: const [],
      fetchedAt: DateTime(2026, 12, 19, 22, 20),
      radiusMeters: radiusMeters,
    );
  }

  @override
  void clearCache() => clearCalls++;
}

class _TestEventRepo implements EventRepository {
  const _TestEventRepo(this.events);
  final List<VenueEvent> events;

  @override
  Future<EventQueryResult> fetchEventsForVenue(String venueId) async {
    return EventQueryResult(events: events, providerConnected: true);
  }

  @override
  Future<EventQueryResult> fetchNearbyEvents({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  }) async {
    return EventQueryResult(events: events, providerConnected: true);
  }
}

class _TestOfferRepo implements OfferRepository {
  const _TestOfferRepo(this.offers);
  final List<VenueOffer> offers;

  @override
  Future<OfferQueryResult> fetchOffersForVenue(String venueId) async {
    return OfferQueryResult(offers: offers, providerConnected: true);
  }

  @override
  Future<OfferQueryResult> fetchNearbyOffers({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  }) async {
    return OfferQueryResult(offers: offers, providerConnected: true);
  }
}

class _StreamCompassBackend implements CompassBackend {
  _StreamCompassBackend(this.stream);
  final Stream<double?> stream;

  @override
  Stream<double?>? get headingStream => stream;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('UserPreferences & UserPreferencesRepository', () {
    test('persists and clamps preferences across restarts', () async {
      const repo = LocalUserPreferencesRepository();
      final initial = await repo.loadPreferences();
      expect(initial.displayName, UserPreferences.defaultDisplayName);
      expect(initial.initials, 'WE');
      expect(initial.defaultRadiusMeters, 50000);
      expect(initial.directionalFovDegrees, 64.0);

      await repo.savePreferences(
        const UserPreferences(
          displayName: 'Agastya Rao',
          defaultRadiusMeters: 2000,
          directionalFovDegrees: 80.0,
        ),
      );

      final reloaded = await repo.loadPreferences();
      expect(reloaded.displayName, 'Agastya Rao');
      expect(reloaded.initials, 'AR');
      expect(reloaded.defaultRadiusMeters, 2000);
      expect(reloaded.directionalFovDegrees, 80.0);

      // Clamps out-of-bounds values safely
      final clamped = UserPreferences.fromJson(const {
        'displayName': '',
        'defaultRadiusMeters': 10,
        'directionalFovDegrees': 500,
      });
      expect(clamped.displayName, UserPreferences.defaultDisplayName);
      expect(clamped.defaultRadiusMeters, 250);
      expect(clamped.directionalFovDegrees, 110.0);
    });
  });

  group('CompositeVenueIntelligenceRepository & VenueDetailsScreen', () {
    testWidgets('composes EventRepository and OfferRepository cleanly', (
      WidgetTester tester,
    ) async {
      final now = DateTime(2026, 12, 19, 18, 0);
      final composite = CompositeVenueIntelligenceRepository(
        eventRepository: _TestEventRepo([
          VenueEvent(
            id: 'ev1',
            title: 'Indie Film Screening',
            description: 'Evening screening.',
            venueId: 'osm:node:55',
            startTime: now,
            endTime: now.add(const Duration(hours: 2)),
            category: 'Cinema',
            dataSource: 'serverpod_prod',
          ),
        ]),
        offerRepository: _TestOfferRepo([
          VenueOffer(
            id: 'of1',
            title: 'Student Matinee Pass',
            description: '20% off afternoon showings.',
            venueId: 'osm:node:55',
            validFrom: now,
            validUntil: now.add(const Duration(days: 7)),
            dataSource: 'serverpod_prod',
          ),
        ]),
      );

      const place = NearbyPlace(
        id: 'osm:node:55',
        osmType: 'node',
        osmId: 55,
        name: 'Monolith Cinema',
        category: NearbyPlaceCategory.cinema,
        rawCategoryLabel: 'Cinema',
        latitude: 12.97,
        longitude: 77.59,
        distanceMeters: 240,
        bearingDegrees: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: VenueDetailsScreen(
            place: place,
            intelligenceRepository: composite,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Indie Film Screening'), findsOneWidget);
      expect(find.text('Student Matinee Pass'), findsOneWidget);
    });
  });

  group('CompassSessionController jitter throttling', () {
    test(
      'throttles tiny sensor noise inside 45ms while passing large turns',
      () async {
        var now = DateTime(2026, 12, 19, 22, 30, 0, 0);
        final stream = StreamController<double?>.broadcast();
        addTearDown(stream.close);

        final compass = CompassSessionController(
          backend: _StreamCompassBackend(stream.stream),
          smoothingAlpha: 1.0,
          minNotificationInterval: const Duration(milliseconds: 45),
          clock: () => now,
        );
        addTearDown(compass.dispose);

        var notifications = 0;
        compass.addListener(() => notifications++);
        compass.start();
        notifications = 0; // Reset after initial listening state

        // Initial heading notifies immediately
        stream.add(100.0);
        await Future<void>.delayed(Duration.zero);
        expect(notifications, 1);
        expect(compass.headingDegrees, 100);

        // Small 1.5° jitter 10ms later -> throttled
        now = now.add(const Duration(milliseconds: 10));
        stream.add(101.5);
        await Future<void>.delayed(Duration.zero);
        expect(notifications, 1);

        // Large 30° rotation 5ms later -> notifies immediately
        now = now.add(const Duration(milliseconds: 5));
        stream.add(130.0);
        await Future<void>.delayed(Duration.zero);
        expect(notifications, 2);
        expect(compass.headingDegrees, 130);
      },
    );
  });

  group('ProfileScreen interactive preferences & cache clear', () {
    testWidgets('updates user preferences, clears cache, and updates stats', (
      WidgetTester tester,
    ) async {
      final placesRepo = _EmptyPlacesRepo();
      final state = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _IdleLocationBackend(),
        ),
        nearbyPlacesRepository: placesRepo,
      );
      addTearDown(state.dispose);
      await state.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: ProfileScreen(
              appStateOverride: state,
              onOpenCamera: () {},
              onOpenExplore: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WorldLens Explorer'), findsOneWidget);
      expect(find.text('50 km'), findsOneWidget);

      await tester.tap(find.text('Discovery Preferences'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Maya Dev');
      await tester.tap(find.text('2 km'));
      await tester.tap(find.text('80°'));
      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();

      expect(find.text('Maya Dev'), findsOneWidget);
      expect(find.text('MD'), findsOneWidget);
      expect(find.text('2 km'), findsOneWidget);

      await tester.tap(find.text('Clear Discovery Cache'));
      await tester.pump();
      expect(placesRepo.clearCalls, 1);
    });
  });
}
