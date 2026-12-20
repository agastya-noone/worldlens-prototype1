import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:worldlens/data/app_state.dart';
import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/models/venue_event.dart';
import 'package:worldlens/models/venue_offer.dart';
import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/places/venue_action_launcher.dart';
import 'package:worldlens/places/venue_intelligence_repository.dart';
import 'package:worldlens/screens/home_screen.dart';
import 'package:worldlens/screens/saved_screen.dart';
import 'package:worldlens/screens/venue_details_screen.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/theme/worldlens_theme.dart';

class _MockLocationBackend implements LocationBackend {
  _MockLocationBackend({
    this.position,
  });

  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  Position? position;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async => permission;

  @override
  Future<Position> getCurrentPosition() async {
    if (position != null) return position!;
    throw TimeoutException('No fix');
  }

  @override
  Stream<Position> getPositionStream() => const Stream.empty();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

class _MockPlacesRepository implements NearbyPlacesRepository {
  _MockPlacesRepository({this.places = const [], this.error});

  List<NearbyPlace> places;
  NearbyPlacesException? error;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    if (error != null) throw error!;
    return NearbyPlacesResult(
      places: places,
      fetchedAt: DateTime(2026, 12, 19, 22, 20),
      radiusMeters: radiusMeters,
    );
  }

  @override
  void clearCache() {}
}

class _FakeActionLauncher implements VenueActionLauncher {
  NearbyPlace? navigatedTo;
  String? openedWebsite;
  String? calledPhone;

  @override
  Future<bool> openNavigation(NearbyPlace place) async {
    navigatedTo = place;
    return true;
  }

  @override
  Future<bool> openWebsite(String rawUrl) async {
    openedWebsite = rawUrl;
    return true;
  }

  @override
  Future<bool> callPhone(String rawPhone) async {
    calledPhone = rawPhone;
    return true;
  }
}

class _StubIntelligenceRepo implements VenueIntelligenceRepository {
  const _StubIntelligenceRepo(this.snapshot);

  final VenueIntelligenceSnapshot snapshot;

  @override
  Future<VenueIntelligenceSnapshot> fetchForVenue(String venueId) async {
    return snapshot;
  }
}

Position _gpsFix() => Position(
      latitude: 12.9716,
      longitude: 77.5946,
      timestamp: DateTime(2026, 12, 19, 22, 20),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

NearbyPlace _samplePlace({
  String id = 'osm:node:10',
  String name = 'Araku Coffee',
  NearbyPlaceCategory category = NearbyPlaceCategory.cafe,
  String rawCategoryLabel = 'Cafe',
  double distance = 120,
  String? description,
  String? address,
  String? openingHours,
  String? website,
  String? phone,
}) {
  return NearbyPlace(
    id: id,
    osmType: 'node',
    osmId: id.hashCode,
    name: name,
    category: category,
    rawCategoryLabel: rawCategoryLabel,
    latitude: 12.972,
    longitude: 77.595,
    distanceMeters: distance,
    bearingDegrees: 45,
    description: description,
    address: address,
    openingHours: openingHours,
    website: website,
    phone: phone,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('VenueEvent & VenueOffer models', () {
    test('serializes, deserializes, and checks active windows cleanly', () {
      final start = DateTime(2026, 12, 19, 18, 0);
      final end = DateTime(2026, 12, 19, 21, 0);

      final event = VenueEvent(
        id: 'ev-1',
        title: 'Acoustic Set',
        description: 'Live local guitar performance.',
        venueId: 'osm:node:10',
        startTime: start,
        endTime: end,
        category: 'Music',
        registrationUrl: 'https://example.org/rsvp',
        imageUrl: 'https://example.org/cover.jpg',
        dataSource: 'worldlens_backend',
      );

      expect(event.isHappeningAt(DateTime(2026, 12, 19, 19, 0)), isTrue);
      expect(event.isUpcomingAt(DateTime(2026, 12, 19, 17, 0)), isTrue);
      expect(event.isSampleData, isFalse);

      final decodedEvent = VenueEvent.fromJson(event.toJson());
      expect(decodedEvent, isNotNull);
      expect(decodedEvent!.id, 'ev-1');
      expect(decodedEvent.registrationUrl, 'https://example.org/rsvp');
      expect(decodedEvent.dataSource, 'worldlens_backend');

      final offer = VenueOffer(
        id: 'of-1',
        title: 'Roaster Tasting',
        description: 'Complimentary espresso flight sample.',
        venueId: 'osm:node:10',
        validFrom: start,
        validUntil: end,
        terms: 'One per guest',
        redemptionUrl: 'https://example.org/redeem',
        dataSource: 'sample_prototype',
        isSampleData: true,
      );

      expect(offer.isActiveAt(DateTime(2026, 12, 19, 19, 0)), isTrue);
      final decodedOffer = VenueOffer.fromJson(offer.toJson());
      expect(decodedOffer, isNotNull);
      expect(decodedOffer!.terms, 'One per guest');
      expect(decodedOffer.isSampleData, isTrue);

      // Invalid payloads return null safely
      expect(VenueEvent.fromJson(const {'id': 'bad'}), isNull);
      expect(VenueOffer.fromJson(const {'id': 'bad'}), isNull);
    });
  });

  group('Saved Venues persistence across restarts', () {
    test('persists bookmarked venues to SharedPreferences and restores them',
        () async {
      final place = _samplePlace(
        id: 'osm:node:777',
        name: 'Blossom Bookshop',
        category: NearbyPlaceCategory.shopping,
        rawCategoryLabel: 'Books',
        address: 'Church Street',
      );

      final state1 = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _MockLocationBackend(position: _gpsFix()),
        ),
        nearbyPlacesRepository: _MockPlacesRepository(),
      );
      addTearDown(state1.dispose);

      await state1.load();
      expect(state1.savedVenues, isEmpty);

      await state1.toggleSaveVenue(place);
      expect(state1.isVenueSaved('osm:node:777'), isTrue);
      expect(state1.savedCount, 1);

      // Simulate cold app restart with a fresh WorldLensAppState instance
      final state2 = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _MockLocationBackend(position: _gpsFix()),
        ),
        nearbyPlacesRepository: _MockPlacesRepository(),
      );
      addTearDown(state2.dispose);

      await state2.load();
      expect(state2.isVenueSaved('osm:node:777'), isTrue);
      expect(state2.savedVenues.first.name, 'Blossom Bookshop');
      expect(state2.savedVenues.first.address, 'Church Street');

      await state2.removeSavedVenue('osm:node:777');
      expect(state2.savedCount, 0);
    });
  });

  group('VenueDetailsScreen', () {
    testWidgets(
        'renders verified fields, triggers navigation & bookmark, and never fabricates missing data',
        (WidgetTester tester) async {
      final state = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _MockLocationBackend(position: _gpsFix()),
        ),
        nearbyPlacesRepository: _MockPlacesRepository(),
      );
      addTearDown(state.dispose);
      await state.load();

      final launcher = _FakeActionLauncher();
      final place = _samplePlace(
        name: 'Kissa Roastery',
        description: 'Specialty pour-over counter.',
        address: '12 MG Road',
        openingHours: '08:00-21:00',
        website: 'https://kissa.example.com',
        phone: '+91 80 1234 5678',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: VenueDetailsScreen(
            place: place,
            appState: state,
            actionLauncher: launcher,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kissa Roastery'), findsOneWidget);
      expect(find.text('Specialty pour-over counter.'), findsOneWidget);
      expect(find.text('12 MG Road'), findsOneWidget);
      expect(find.text('08:00-21:00'), findsOneWidget);
      expect(find.text('https://kissa.example.com'), findsOneWidget);
      expect(find.text('+91 80 1234 5678'), findsOneWidget);
      expect(find.text('No verified events or offers yet'), findsOneWidget);

      await tester.tap(find.text('Navigate'));
      await tester.pump();
      expect(launcher.navigatedTo?.name, 'Kissa Roastery');

      await tester.tap(find.byTooltip('Save venue'));
      await tester.pump();
      expect(state.isVenueSaved(place.id), isTrue);
    });

    testWidgets(
        'explicitly indicates unavailable fields and displays provider events when connected',
        (WidgetTester tester) async {
      final barePlace = _samplePlace(name: 'Quiet Corner Park');
      final now = DateTime(2026, 12, 19, 18, 0);

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: VenueDetailsScreen(
            place: barePlace,
            intelligenceRepository: _StubIntelligenceRepo(
              VenueIntelligenceSnapshot(
                providerConnected: true,
                events: [
                  VenueEvent(
                    id: 'e1',
                    title: 'Morning Walk Club',
                    description: 'Community park meetup.',
                    venueId: barePlace.id,
                    startTime: now,
                    endTime: now.add(const Duration(hours: 2)),
                    category: 'Community',
                    dataSource: 'verified_partner',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Address not available in OpenStreetMap'),
        findsOneWidget,
      );
      expect(
        find.text('Opening hours not available in OpenStreetMap'),
        findsOneWidget,
      );
      expect(
        find.text('Website not provided in OpenStreetMap'),
        findsOneWidget,
      );
      expect(
        find.text('Phone not provided in OpenStreetMap'),
        findsOneWidget,
      );
      expect(find.text('Morning Walk Club'), findsOneWidget);
    });
  });

  group('HomeScreen & SavedScreen real-venue experience', () {
    testWidgets(
        'Home shows real venues, filters categories/search, and never fabricates Tokyo/active counts',
        (WidgetTester tester) async {
      // Use a phone-sized viewport tall enough for the lazy SliverList to
      // render both sample nearby venues in view.
      tester.view.physicalSize = const Size(412, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _MockPlacesRepository(
        places: [
          _samplePlace(
            id: '1',
            name: 'Third Wave Cafe',
            category: NearbyPlaceCategory.cafe,
            rawCategoryLabel: 'Cafe',
            distance: 90,
          ),
          _samplePlace(
            id: '2',
            name: 'Cubbon Park',
            category: NearbyPlaceCategory.park,
            rawCategoryLabel: 'Park',
            distance: 310,
          ),
        ],
      );

      final state = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _MockLocationBackend(position: _gpsFix()),
        ),
        nearbyPlacesRepository: repo,
      );
      addTearDown(state.dispose);
      await state.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: HomeScreen(
              appStateOverride: state,
              onOpenCamera: () {},
              onOpenExplore: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Third Wave Cafe'), findsOneWidget);
      expect(find.text('Cubbon Park'), findsOneWidget);
      expect(find.textContaining('Tokyo'), findsNothing);
      expect(find.textContaining('active nearby'), findsNothing);

      // Category filtering (Cafes chip is visible in initial viewport)
      await tester.tap(find.text('Cafes'));
      await tester.pump();
      expect(find.text('Third Wave Cafe'), findsOneWidget);
      expect(find.text('Cubbon Park'), findsNothing);

      // Search yielding empty state -> Reset Filters restores all
      await tester.enterText(find.byType(TextField), 'Nonexistent');
      await tester.pump();
      expect(find.text('No matching nearby venues'), findsOneWidget);
      await tester.tap(find.text('Reset Filters'));
      await tester.pump();
      expect(find.text('Third Wave Cafe'), findsOneWidget);
      expect(find.text('Cubbon Park'), findsOneWidget);
    });

    testWidgets('Home shows offline/error state cleanly',
        (WidgetTester tester) async {
      final repo = _MockPlacesRepository(
        error: const NearbyPlacesException(
          type: NearbyPlacesFailureType.networkUnavailable,
          message: 'No internet connection.',
        ),
      );

      final state = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _MockLocationBackend(position: _gpsFix()),
        ),
        nearbyPlacesRepository: repo,
      );
      addTearDown(state.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: HomeScreen(
              appStateOverride: state,
              onOpenCamera: () {},
              onOpenExplore: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Could not load nearby venues'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('SavedScreen renders saved venues and empty state cleanly',
        (WidgetTester tester) async {
      final state = WorldLensAppState(
        locationController: LocationSessionController(
          backend: _MockLocationBackend(position: _gpsFix()),
        ),
        nearbyPlacesRepository: _MockPlacesRepository(),
      );
      addTearDown(state.dispose);
      await state.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: SavedScreen(
              appStateOverride: state,
              onBrowseHome: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('No saved venues yet'), findsOneWidget);

      await state.toggleSaveVenue(_samplePlace(name: 'Starlight Cinema'));
      await tester.pump();

      expect(find.text('Starlight Cinema'), findsOneWidget);
    });
  });
}
