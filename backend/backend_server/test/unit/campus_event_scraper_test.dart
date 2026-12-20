import 'dart:async';
import 'dart:convert';

import 'package:backend_server/src/venues/campus_event_scraper_service.dart';
import 'package:backend_server/src/venues/worldlens_seed.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _cbitSampleHtml = '''
<html>
  <body>
    <header>
      <nav>
        <a href="/">Home</a>
        <a href="/about">About Us</a>
        <a href="/contact">Contact</a>
      </nav>
    </header>
    <main>
      <div class="news-events">
        <a href="/events/sdp-xr-2026">One Week SDP on Extended Reality for Next Generation Teaching — December 21, 2026</a>
        <a href="https://www.cbit.ac.in/events/cse-alumni-meet-2026">CSE Alumni Meet &amp; Connect 2026 at CBIT Campus (19-12-2026)</a>
        <a href="/notices/undated-workshop">Faculty Development Workshop Notice (No Year)</a>
        <a href="http://www.cbit.ac.in/events/insecure-http">Insecure HTTP Event Workshop 2026</a>
        <a href="https://evil.example.com/events/phishing-workshop">Off-Domain Workshop Notice 2026</a>
        <a href="javascript:void(0)">Workshop Dummy JS Link</a>
        <a href="/more">Read more</a>
        <a href="/events/sdp-xr-2026">One Week SDP on Extended Reality for Next Generation Teaching — December 21, 2026</a>
      </div>
    </main>
    <footer>
      <a href="/privacy">Privacy Policy</a>
    </footer>
  </body>
</html>
''';

void main() {
  group('CampusEventScraperService Sprint 6 safety & parsing', () {
    test('extracts valid HTTPS allowlisted events, filters off-domain/HTTP/boilerplate, and tracks hasVerifiedDate', () {
      final target = CampusEventScraperService.findTarget(WorldLensSeed.cbitKey)!;
      final parsed = CampusEventScraperService.parseHtml(
        _cbitSampleHtml,
        baseUri: Uri.parse(target.pageUrl),
        target: target,
        referenceNow: DateTime.utc(2026, 12, 20),
      );

      expect(parsed.length, 3);
      expect(parsed.every((e) => e.sourceUrl.startsWith('https://www.cbit.ac.in/')), isTrue);
      expect(parsed.any((e) => e.sourceUrl.contains('evil.example.com')), isFalse);
      expect(parsed.any((e) => e.sourceUrl.startsWith('http://')), isFalse);

      final sdp = parsed.firstWhere((e) => e.sourceUrl.endsWith('sdp-xr-2026'));
      expect(sdp.hasVerifiedDate, isTrue);
      expect(sdp.startAt, DateTime.utc(2026, 12, 21));

      final undated = parsed.firstWhere((e) => e.sourceUrl.endsWith('undated-workshop'));
      expect(undated.hasVerifiedDate, isFalse);
      expect(undated.description, contains('date on official site'));
    });

    test('detects JavaScript-only SPA pages honestly instead of returning empty', () {
      final target = CampusEventScraperService.findTarget(WorldLensSeed.vnrVjietKey)!;
      const spaHtml = '''
      <html>
        <body>
          <div id="root"></div>
          <noscript>Please enable JavaScript to view this site.</noscript>
          <script src="/static/bundle.js"></script>
        </body>
      </html>
      ''';

      final outcome = CampusEventScraperService.parseHtmlOutcome(
        spaHtml,
        baseUri: Uri.parse(target.pageUrl),
        target: target,
        referenceNow: DateTime.utc(2026, 12, 20),
      );
      expect(outcome.status, 'jsOnly');
      expect(outcome.candidates, isEmpty);
    });

    test('handles malformed HTML safely without throwing', () {
      final target = CampusEventScraperService.findTarget(WorldLensSeed.cmrtcKey)!;
      final outcome = CampusEventScraperService.parseHtmlOutcome(
        '<html><body><div class="events"><a href="/events/broken">Broken Workshop 2026',
        baseUri: Uri.parse(target.pageUrl),
        target: target,
        referenceNow: DateTime.utc(2026, 12, 20),
      );
      expect(outcome.status, anyOf('ok', 'empty'));
    });

    test('blocks redirects to disallowed domains, HTTP downgrades, and >3 redirects', () async {
      final target = CampusEventScraperService.findTarget(WorldLensSeed.jntuhKey)!;

      final offDomain = CampusEventScraperService(
        client: MockClient((_) async => http.Response('', 302, headers: {
              'location': 'https://evil.example.com/notifications',
            })),
      );
      addTearDown(offDomain.dispose);
      expect((await offDomain.fetchAndParseOutcome(target)).status, 'redirectBlocked');

      final httpDowngrade = CampusEventScraperService(
        client: MockClient((_) async => http.Response('', 301, headers: {
              'location': 'http://jntuh.ac.in/notifications',
            })),
      );
      addTearDown(httpDowngrade.dispose);
      expect((await httpDowngrade.fetchAndParseOutcome(target)).status, 'redirectBlocked');

      var hops = 0;
      final loop = CampusEventScraperService(
        maxRedirects: 3,
        client: MockClient((_) async {
          hops++;
          return http.Response('', 302, headers: {
            'location': 'https://jntuh.ac.in/hop-$hops',
          });
        }),
      );
      addTearDown(loop.dispose);
      expect((await loop.fetchAndParseOutcome(target)).status, 'redirectBlocked');
    });

    test('rejects non-HTML content-type and oversized response bodies', () async {
      final target = CampusEventScraperService.findTarget(WorldLensSeed.cbitKey)!;

      final jsonResp = CampusEventScraperService(
        client: MockClient((_) async => http.Response('{"events":[]}', 200, headers: {
              'content-type': 'application/json',
            })),
      );
      addTearDown(jsonResp.dispose);
      expect((await jsonResp.fetchAndParseOutcome(target)).status, 'invalidContentType');

      final oversized = CampusEventScraperService(
        maxResponseBytes: 64,
        client: MockClient((_) async => http.Response('a' * 200, 200, headers: {
              'content-type': 'text/html',
            })),
      );
      addTearDown(oversized.dispose);
      expect((await oversized.fetchAndParseOutcome(target)).status, 'bodyTooLarge');
    });

    test('enforces total timeout across streamed response body', () async {
      final target = CampusEventScraperService.findTarget(WorldLensSeed.cbitKey)!;
      final slowBodyClient = MockClient.streaming((request, bodyStream) async {
        final controller = StreamController<List<int>>();
        Timer(const Duration(milliseconds: 120), () {
          if (!controller.isClosed) {
            controller.add(utf8.encode(_cbitSampleHtml));
            controller.close();
          }
        });
        return http.StreamedResponse(
          controller.stream,
          200,
          headers: {'content-type': 'text/html'},
        );
      });
      final service = CampusEventScraperService(
        requestTimeout: const Duration(milliseconds: 30),
        client: slowBodyClient,
      );
      addTearDown(service.dispose);

      final outcome = await service.fetchAndParseOutcome(target);
      expect(outcome.status, 'timeout');
    });

    test('caps extracted items at 8 per campus', () {
      final links = List.generate(
        15,
        (i) => '<a href="/events/workshop-$i">National Technical Workshop Series Event $i 2026</a>',
      ).join('\n');
      final html = '<html><body><main><div class="events">$links</div></main></body></html>';
      final target = CampusEventScraperService.findTarget(WorldLensSeed.vnrVjietKey)!;

      final parsed = CampusEventScraperService.parseHtml(
        html,
        baseUri: Uri.parse(target.pageUrl),
        target: target,
        referenceNow: DateTime.utc(2026, 12, 20),
        maxItems: 8,
      );
      expect(parsed.length, 8);
    });
  });
}
