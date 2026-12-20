import 'dart:async';

import 'package:backend_server/src/generated/protocol.dart';
import 'package:backend_server/src/venues/campus_event_scraper_service.dart';
import 'package:backend_server/src/venues/worldlens_seed.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

const _cmrtcHtmlWithYugmora = '''
<html>
  <body>
    <main>
      <div class="events">
        <a href="https://cmrtc.ac.in/events/annual-tech-symposium-2026">Annual Technical Symposium Workshop Notice 2026</a>
      </div>
    </main>
  </body>
</html>
''';

const _cbitHtml = '''
<html>
  <body>
    <main>
      <div class="news-events">
        <a href="/events/ai-conference-2026">International AI Conference &amp; Workshop 2026</a>
      </div>
    </main>
  </body>
</html>
''';

void main() {
  withServerpod('Given CampusEventScraperService with PostgreSQL',
      (sessionBuilder, endpoints) {
    setUp(() async {
      CampusEventScraperService.resetSharedStateForTesting();
      final session = sessionBuilder.build();
      await WorldLensSeed.run(session);
    });

    test('idempotent upsert, preserves YUGMORA \'26, and never deletes missing events',
        () async {
      final session = sessionBuilder.build();
      var htmlToServe = _cmrtcHtmlWithYugmora;
      final service = CampusEventScraperService(
        enforceSharedState: false,
        client: MockClient((request) async {
          if (request.url.host.contains('cmrtc.ac.in')) {
            return http.Response(htmlToServe, 200, headers: {
              'content-type': 'text/html',
            });
          }
          return http.Response('<html><body></body></html>', 200);
        }),
      );
      addTearDown(service.dispose);

      final first = await service.syncVenue(session, WorldLensSeed.cmrtcKey);
      expect(first.status, 'ok');
      expect(first.eventsAdded, 1);

      // Repeat sync must create zero duplicates.
      final second = await service.syncVenue(session, WorldLensSeed.cmrtcKey);
      expect(second.eventsAdded, 0);
      expect(second.eventsUpdated, 0);

      // Missing event in a later scrape must NOT be automatically deleted.
      htmlToServe = '<html><body><main></main></body></html>';
      final third = await service.syncVenue(session, WorldLensSeed.cmrtcKey);
      expect(third.status, 'empty');

      final allCmrtcEvents = await VenueEvent.db.find(
        session,
        where: (t) => t.venueKey.equals(WorldLensSeed.cmrtcKey),
      );
      final verifiedEvents =
          allCmrtcEvents.where((e) => e.sourceType == 'verified').toList();
      final scrapedEvents =
          allCmrtcEvents.where((e) => e.sourceType == 'scraped').toList();
      final demoEvents = allCmrtcEvents
          .where((e) => e.sourceType == WorldLensSeed.demoPreviewSourceType)
          .toList();

      expect(verifiedEvents.length, 1);
      expect(scrapedEvents.length, 1);
      expect(demoEvents.length, 2);
      expect(allCmrtcEvents.length, 4);

      final yugmora =
          verifiedEvents.firstWhere((e) => e.title == "YUGMORA '26");
      expect(yugmora.isVerified, isTrue);
      expect(yugmora.sourceType, 'verified');

      for (final demo in demoEvents) {
        expect(demo.isVerified, isFalse);
        expect(demo.sourceType, WorldLensSeed.demoPreviewSourceType);
      }
    });

    test('enforces per-campus cooldown and deduplicates concurrent sync calls',
        () async {
      final session = sessionBuilder.build();
      var now = DateTime.utc(2026, 12, 20, 4, 30);
      var networkCalls = 0;
      final gate = Completer<http.Response>();

      final service = CampusEventScraperService(
        clock: () => now,
        refreshCooldown: const Duration(seconds: 60),
        client: MockClient((request) {
          networkCalls++;
          return gate.future;
        }),
      );
      addTearDown(service.dispose);

      // Concurrent syncs share one single network request.
      final f1 = service.syncVenue(session, WorldLensSeed.cbitKey);
      final f2 = service.syncVenue(session, WorldLensSeed.cbitKey);
      gate.complete(http.Response(_cbitHtml, 200, headers: {
        'content-type': 'text/html',
      }));
      final results = await Future.wait([f1, f2]);
      expect(networkCalls, 1);
      expect(results[0].status, 'ok');
      expect(results[1].status, 'ok');

      // Immediate second call inside cooldown returns status=cooldown.
      now = now.add(const Duration(seconds: 15));
      final cooled = await service.syncVenue(session, WorldLensSeed.cbitKey);
      expect(cooled.status, 'cooldown');
      expect(networkCalls, 1);
    });

    test('timeout and HTTP 500 on one campus do not fail the remaining campuses',
        () async {
      final session = sessionBuilder.build();
      final service = CampusEventScraperService(
        enforceSharedState: false,
        requestTimeout: const Duration(milliseconds: 25),
        client: MockClient((request) async {
          final host = request.url.host;
          if (host.contains('cbit.ac.in')) {
            return http.Response(_cbitHtml, 200, headers: {
              'content-type': 'text/html',
            });
          }
          if (host.contains('jntuh.ac.in')) {
            return http.Response('Server Error', 500);
          }
          if (host.contains('vnrvjiet.ac.in')) {
            await Future<void>.delayed(const Duration(milliseconds: 120));
            return http.Response('<html></html>', 200);
          }
          return http.Response('<html><body></body></html>', 200);
        }),
      );
      addTearDown(service.dispose);

      final summary = await service.syncAll(session);
      expect(summary.venuesAttempted, 4);
      expect(summary.venuesSucceeded, 2);

      final cbit = summary.results
          .firstWhere((r) => r.venueKey == WorldLensSeed.cbitKey);
      final jntuh = summary.results
          .firstWhere((r) => r.venueKey == WorldLensSeed.jntuhKey);
      final vnr = summary.results
          .firstWhere((r) => r.venueKey == WorldLensSeed.vnrVjietKey);

      expect(cbit.status, 'ok');
      expect(jntuh.status, 'error');
      expect(vnr.status, 'timeout');
    });
  });
}
