import 'package:backend_server/src/generated/protocol.dart';
import 'package:backend_server/src/venues/universal_venue_resolver.dart';
import 'package:backend_server/src/venues/worldlens_seed.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

class CountingProvider implements PlaceProvider {
  CountingProvider(this.result);
  final PlaceCandidate? result;
  int calls = 0;
  double? lastLatitude;
  @override
  Future<PlaceCandidate?> search(String query, double? lat, double? lng) async {
    calls++;
    lastLatitude = lat;
    return result;
  }
}

void main() {
  withServerpod('Universal venue resolution', (sessionBuilder, endpoints) {
    setUp(() async => WorldLensSeed.run(sessionBuilder.build()));

    test('verified OCR resolves remotely regardless of GPS', () async {
      final google = CountingProvider(null);
      final osm = CountingProvider(null);
      final result = await UniversalVenueResolver(google: google, osm: osm)
          .resolve(
            sessionBuilder.build(),
            'Camera\nIIT Bombay\nScan',
            latitude: 17.4,
            longitude: 78.5,
          );
      expect(result.venue?.venueKey, WorldLensSeed.iitBombayKey);
      expect(result.source, 'backend_verified');
      expect(google.calls + osm.calls, 0);
    });

    test('OSM fallback is persisted and repeat scans use PostgreSQL', () async {
      final google = CountingProvider(null);
      final osm = CountingProvider(
        const PlaceCandidate(
          id: 'way:123',
          name: 'Example Museum',
          lat: 19,
          lng: 73,
          provider: 'osm',
        ),
      );
      final resolver = UniversalVenueResolver(google: google, osm: osm);
      final first = await resolver.resolve(
        sessionBuilder.build(),
        'Example Museum',
        latitude: 17.4,
        longitude: 78.5,
      );
      expect(first.source, 'osm');
      expect(first.venue?.isVerified, isFalse);
      final second = await resolver.resolve(
        sessionBuilder.build(),
        'example museum',
      );
      expect(second.venue?.venueKey, first.venue?.venueKey);
      expect(google.calls, 1);
      expect(osm.calls, 1);
      expect(google.lastLatitude, 17.4);
      expect(await ExternalVenueCache.db.count(sessionBuilder.build()), 1);
    });

    test('community reviews retain their source without keys', () async {
      await endpoints.review.submitReview(
        sessionBuilder,
        venueKey: WorldLensSeed.cbitKey,
        reviewerName: 'Tester',
        rating: 4,
        reviewText: 'Library',
        clientSubmissionId: 'universal-test',
      );
      final info = await endpoints.venue.getIntelligence(
        sessionBuilder,
        WorldLensSeed.cbitKey,
      );
      expect(info.googleRating, isNull);
      expect(info.sourcedReviews!.single.source, 'worldlens_community');
    });
  });
}
