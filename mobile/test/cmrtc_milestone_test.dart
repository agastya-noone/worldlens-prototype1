import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:worldlens/camera/venue_signage_recognizer.dart';
import 'package:worldlens/data/verified_events.dart';
import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/models/venue_event.dart';
import 'package:worldlens/places/current_venue_resolver.dart';
import 'package:worldlens/places/overpass_nearby_places_repository.dart';
import 'package:worldlens/sensors/location_session_controller.dart';

class _FakeOcrBackend implements TextRecognitionBackend {
  _FakeOcrBackend(this._response);

  final String? _response;
  int calls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> recognizeTextFromFile(String filePath) async {
    calls++;
    return _response;
  }

  @override
  void dispose() {}
}

LocationSnapshot _fix({
  required double lat,
  required double lng,
  double accuracy = 8.0,
}) {
  return LocationSnapshot(
    latitude: lat,
    longitude: lng,
    accuracyMeters: accuracy,
    timestamp: DateTime(2026, 12, 20, 10, 0),
  );
}

void main() {
  const catalog = VerifiedVenueCatalog();
  const resolver = CurrentVenueResolver(venueCatalog: catalog);
  const matcher = VenueSignageMatcher(venueCatalog: catalog);

  group('Education discovery & Overpass strict radius filtering', () {
    test('Overpass query includes college, university, and school', () {
      final query = OverpassNearbyPlacesRepository.buildOverpassQuery(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 1000,
      );

      expect(query, contains('college'));
      expect(query, contains('university'));
      expect(query, contains('school'));
    });

    test('parses CMRTC campus and auditorium as Education category', () {
      final body = jsonEncode({
        'elements': [
          {
            'type': 'way',
            'id': 738246507,
            'center': {'lat': 17.59713, 'lon': 78.48622},
            'tags': {
              'name': 'CMR College Techinical campus',
              'amenity': 'college',
            },
          },
          {
            'type': 'way',
            'id': 738247041,
            'center': {'lat': 17.59588, 'lon': 78.48742},
            'tags': {
              'name': 'CMR Technical Campus Auditorium',
              'amenity': 'college',
            },
          },
        ],
      });

      final parsed = OverpassNearbyPlacesRepository.parseOverpassResponse(
        body,
        userLatitude: 17.5970,
        userLongitude: 78.4865,
        maxRadiusMeters: 1000,
      );

      expect(parsed.length, 2);
      expect(
        parsed.every((p) => p.category == NearbyPlaceCategory.education),
        isTrue,
      );
      expect(parsed.map((p) => p.id), contains('osm:way:738246507'));
      expect(parsed.map((p) => p.id), contains('osm:way:738247041'));
    });

    test('strictly enforces 500 m, 1 km, and 2 km radius limits for ways', () {
      // At lat 17.59713, ~0.0099 deg north is ~1.10 km away.
      final body = jsonEncode({
        'elements': [
          {
            'type': 'way',
            'id': 100,
            'center': {'lat': 17.60000, 'lon': 78.48622}, // ~320 m
            'tags': {'name': 'Near College', 'amenity': 'college'},
          },
          {
            'type': 'way',
            'id': 200,
            'center': {'lat': 17.60400, 'lon': 78.48622}, // ~765 m
            'tags': {'name': 'Mid Campus', 'amenity': 'college'},
          },
          {
            'type': 'way',
            'id': 300,
            'center': {'lat': 17.60703, 'lon': 78.48622}, // ~1.10 km
            'tags': {'name': 'Too Far Way 1.1km', 'amenity': 'college'},
          },
        ],
      });

      final within500 = OverpassNearbyPlacesRepository.parseOverpassResponse(
        body,
        userLatitude: 17.59713,
        userLongitude: 78.48622,
        maxRadiusMeters: 500,
      );
      expect(within500.map((p) => p.name).toList(), ['Near College']);

      final within1000 = OverpassNearbyPlacesRepository.parseOverpassResponse(
        body,
        userLatitude: 17.59713,
        userLongitude: 78.48622,
        maxRadiusMeters: 1000,
      );
      expect(within1000.map((p) => p.name).toList(), [
        'Near College',
        'Mid Campus',
      ]);
      expect(
        within1000.every((p) => p.distanceMeters <= 1000),
        isTrue,
      );

      final within2000 = OverpassNearbyPlacesRepository.parseOverpassResponse(
        body,
        userLatitude: 17.59713,
        userLongitude: 78.48622,
        maxRadiusMeters: 2000,
      );
      expect(within2000.length, 3);
      expect(
        within2000.every((p) => p.distanceMeters <= 2000),
        isTrue,
      );
    });

    test('CMRTC remains discoverable even if Overpass returns empty elements',
        () async {
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [Uri.parse('https://example.test/api/interpreter')],
        client: MockClient(
          (_) async => http.Response(jsonEncode({'elements': []}), 200),
        ),
        venueCatalog: catalog,
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 1000,
      );

      expect(result.places.any((p) => p.name == 'CMR Technical Campus'), isTrue);
      final cmrtc =
          result.places.firstWhere((p) => p.id == 'osm:way:738246507');
      expect(cmrtc.website, 'https://cmrtc.ac.in/');
      expect(cmrtc.isVerified, isTrue);
      expect(cmrtc.category, NearbyPlaceCategory.education);
    });
  });

  group('Verified aliases & geofence current-venue resolution', () {
    test('all CMRTC aliases resolve to canonical venue identity', () {
      const aliases = [
        'CMR Technical Campus',
        'CMRTC',
        'CMR College Technical Campus',
        'CMR College Techinical campus',
        'CMR Technical Campus Auditorium',
      ];

      for (final alias in aliases) {
        final match = catalog.findByExactNameOrAlias(alias);
        expect(match, isNotNull, reason: 'Failed for alias: $alias');
        expect(match!.id, VerifiedVenueCatalog.cmrtcCanonicalId);
      }

      expect(
        catalog.resolveCanonicalVenueId(VerifiedVenueCatalog.cmrtcAuditoriumId),
        VerifiedVenueCatalog.cmrtcCanonicalId,
      );
    });

    test('user inside CMRTC geofence resolves to CMR Technical Campus', () {
      final match = resolver.resolve(
        _fix(lat: 17.59710, lng: 78.48630, accuracy: 8.0),
      );

      expect(match, isNotNull);
      expect(match!.displayName, 'CMR Technical Campus');
      expect(match.method, VenueMatchMethod.geofence);
      expect(match.confidence, greaterThanOrEqualTo(0.8));
    });

    test('user outside geofence is not falsely identified as CMRTC', () {
      // ~1.5 km away in surrounding Medchal locality.
      final match = resolver.resolve(
        _fix(lat: 17.61050, lng: 78.48622, accuracy: 10.0),
      );

      expect(match, isNull);
    });

    test('poor GPS accuracy reduces confidence and rejects coarse fixes', () {
      final accurate = resolver.resolve(
        _fix(lat: 17.59713, lng: 78.48622, accuracy: 6.0),
      );
      final moderate = resolver.resolve(
        _fix(lat: 17.59713, lng: 78.48622, accuracy: 65.0),
      );
      final coarse = resolver.resolve(
        _fix(lat: 17.59713, lng: 78.48622, accuracy: 180.0),
      );

      expect(accurate, isNotNull);
      expect(moderate, isNotNull);
      expect(accurate!.confidence, greaterThan(moderate!.confidence));
      expect(coarse, isNull);
    });
  });

  group('Verified events (YUGMORA \'26)', () {
    test('YUGMORA \'26 resolves for both campus and auditorium venue IDs',
        () async {
      final repo = VerifiedCuratedEventRepository(venueCatalog: catalog);

      final campusResult =
          await repo.fetchEventsForVenue(VerifiedVenueCatalog.cmrtcCanonicalId);
      final auditoriumResult = await repo
          .fetchEventsForVenue(VerifiedVenueCatalog.cmrtcAuditoriumId);

      expect(campusResult.providerConnected, isTrue);
      final campusYugmora = campusResult.events.singleWhere(
        (e) => e.id == VerifiedEventsData.yugmora26.id,
      );
      final auditoriumYugmora = auditoriumResult.events.singleWhere(
        (e) => e.id == VerifiedEventsData.yugmora26.id,
      );
      expect(campusYugmora.title, "YUGMORA '26");
      expect(campusYugmora.isVerified, isTrue);
      expect(campusYugmora.sourceUrl, 'https://www.yugmora.in/');
      expect(auditoriumYugmora.title, "YUGMORA '26");
      expect(auditoriumYugmora.isVerified, isTrue);
      expect(
        campusResult.events
            .where((e) => e.isDemoPreview)
            .map((e) => e.title)
            .toSet(),
        {'TECHNOVA 2027', 'CAMPUS CARNIVAL 2027'},
      );
      expect(
        auditoriumResult.events
            .where((e) => e.isDemoPreview)
            .map((e) => e.title)
            .toSet(),
        {'TECHNOVA 2027', 'CAMPUS CARNIVAL 2027'},
      );
    });

    test('preserves official source URL and verification status across JSON',
        () {
      final original = VerifiedEventsData.yugmora26;
      expect(original.isVerified, isTrue);
      expect(original.isSampleData, isFalse);
      expect(original.sourceUrl, 'https://www.yugmora.in/');
      expect(original.dataSource, contains('yugmora.in'));

      final roundTrip = VenueEvent.fromJson(original.toJson());
      expect(roundTrip, isNotNull);
      expect(roundTrip!.isVerified, isTrue);
      expect(roundTrip.sourceUrl, 'https://www.yugmora.in/');
      expect(roundTrip.dataSource, original.dataSource);
    });

    test('correctly evaluates upcoming, active, and ended status', () {
      final event = VerifiedEventsData.yugmora26;

      expect(
        event.statusAt(DateTime(2026, 12, 18, 23, 59)),
        EventStatus.upcoming,
      );
      expect(
        event.statusAt(DateTime(2026, 12, 19, 10, 0)),
        EventStatus.active,
      );
      expect(
        event.statusAt(DateTime(2026, 12, 20, 18, 0)),
        EventStatus.active,
      );
      expect(
        event.statusAt(DateTime(2026, 12, 21, 0, 1)),
        EventStatus.ended,
      );
      expect(event.isHappeningAt(DateTime(2026, 12, 21, 0, 1)), isFalse);
    });
  });

  group('Camera signage recognition matcher & throttling', () {
    test('matches CMRTC signage alias when GPS is near campus', () {
      final result = matcher.match(
        text: 'WELCOME TO CMR TECHNICAL CAMPUS\nKANDLAKOYA',
        location: _fix(lat: 17.59700, lng: 78.48640, accuracy: 10.0),
      );

      expect(result, isNotNull);
      expect(result!.venue.id, VerifiedVenueCatalog.cmrtcCanonicalId);
      expect(result.confidence, greaterThanOrEqualTo(0.72));
    });

    test('rejects unrelated signage text (no false positives)', () {
      final loc = _fix(lat: 17.59700, lng: 78.48640, accuracy: 10.0);

      expect(matcher.match(text: 'EXIT ONLY', location: loc), isNull);
      expect(matcher.match(text: 'MAIN GATE PARKING', location: loc), isNull);
      expect(matcher.match(text: 'FRESH COFFEE HOUSE', location: loc), isNull);
      expect(matcher.match(text: 'COLLEGE ROAD HYDERABAD', location: loc), isNull);
    });

    test('matches valid signage text even when GPS is far from campus', () {
      final farLoc = _fix(lat: 17.65000, lng: 78.52000, accuracy: 10.0);

      final result = matcher.match(
        text: 'CMR Technical Campus',
        location: farLoc,
      );
      expect(result, isNotNull);
      expect(result!.venue.id, VerifiedVenueCatalog.cmrtcCanonicalId);
      expect(result.distanceMeters, isNotNull);
      expect(result.distanceMeters!, greaterThan(5000));
    });

    test('throttled scanner skips scans inside throttle window', () async {
      var now = DateTime(2026, 12, 20, 10, 0, 0);
      final backend = _FakeOcrBackend('CMRTC Auditorium');
      final scanner = ThrottledSignageScanner(
        backend: backend,
        matcher: matcher,
        minInterval: const Duration(milliseconds: 2500),
        clock: () => now,
      );
      addTearDown(scanner.dispose);

      final loc = _fix(lat: 17.59710, lng: 78.48630, accuracy: 8.0);
      final first = await scanner.scanFile(filePath: 'a.jpg', location: loc);
      expect(first, isNotNull);
      expect(backend.calls, 1);

      now = now.add(const Duration(milliseconds: 500));
      final skipped = await scanner.scanFile(filePath: 'b.jpg', location: loc);
      expect(skipped, isNull);
      expect(backend.calls, 1);

      now = now.add(const Duration(milliseconds: 2500));
      final second = await scanner.scanFile(filePath: 'c.jpg', location: loc);
      expect(second, isNotNull);
      expect(backend.calls, 2);
    });
  });
}
