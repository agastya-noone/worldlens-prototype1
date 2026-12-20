import 'dart:async';
import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'worldlens_seed.dart';

/// Parsed notice/event candidate extracted from an official campus webpage.
class ScrapedEventCandidate {
  const ScrapedEventCandidate({
    required this.title,
    required this.description,
    required this.sourceUrl,
    required this.startAt,
    required this.endAt,
    required this.hasVerifiedDate,
    required this.relevanceScore,
  });

  final String title;
  final String description;
  final String sourceUrl;
  final DateTime startAt;
  final DateTime endAt;

  /// `true` only when a real date with explicit year was parsed from the page.
  final bool hasVerifiedDate;
  final int relevanceScore;
}

/// Hardcoded configuration for an official college website scraper target.
class CampusScrapeTarget {
  const CampusScrapeTarget({
    required this.venueKey,
    required this.displayName,
    required this.pageUrl,
    required this.domainLabel,
    required this.allowedHosts,
    this.preferredSelectors = const [],
  });

  final String venueKey;
  final String displayName;
  final String pageUrl;
  final String domainLabel;
  final Set<String> allowedHosts;
  final List<String> preferredSelectors;

  bool isHostAllowed(String host) {
    final lower = host.toLowerCase();
    for (final allowed in allowedHosts) {
      if (lower == allowed || lower.endsWith('.$allowed')) {
        return true;
      }
    }
    return false;
  }
}

/// Outcome of fetching + analyzing a single campus webpage before DB upsert.
class CampusParseOutcome {
  const CampusParseOutcome({
    required this.status,
    this.candidates = const [],
    this.errorMessage,
  });

  /// One of: `'ok'`, `'empty'`, `'jsOnly'`, `'invalidContentType'`,
  /// `'redirectBlocked'`, `'bodyTooLarge'`, `'timeout'`, `'error'`.
  final String status;
  final List<ScrapedEventCandidate> candidates;
  final String? errorMessage;
}

/// Hardened, safe HTML scraper pulling real notices/events from the four
/// official campus websites into PostgreSQL `VenueEvent`.
///
/// Safety guarantees:
/// - Never called inside `VenueEndpoint.getIntelligence()`.
/// - HTTPS-only with hardcoded per-campus official domain allowlist.
/// - Strict 5-second total timeout covering redirects, headers, AND body stream.
/// - Bounded redirects (`<= 3`) and response body size (`<= 2 MB`).
/// - Validates HTTP status and `Content-Type` (`text/html` / `xhtml+xml`).
/// - Detects JavaScript-only SPA shells honestly (`status: 'jsOnly'`).
/// - Global concurrency limit + per-campus in-flight dedupe & refresh cooldown.
/// - Database-enforced idempotency via unique `identityKey` (no deletes of
///   missing events; never updates or deletes `isVerified == true` records).
class CampusEventScraperService {
  CampusEventScraperService({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 5),
    this.maxEventsPerCampus = 8,
    this.maxRedirects = 3,
    this.maxResponseBytes = 2 * 1024 * 1024,
    this.refreshCooldown = const Duration(seconds: 60),
    this.maxConcurrentScrapes = 2,
    this.enforceSharedState = true,
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _clock = clock ?? DateTime.now;

  static const String browserUserAgent =
      'Mozilla/5.0 (compatible; WorldLensBot/1.0; +https://worldlens-backend.serverpod.space/)';

  // Shared cross-request concurrency & cooldown guards.
  static int _activeScrapes = 0;
  static final Map<String, DateTime> _lastSyncedAtByVenue = {};
  static final Map<String, Future<VenueEventSyncResult>> _inFlightByVenue = {};

  /// Clears shared cooldown/in-flight state (intended for deterministic tests).
  static void resetSharedStateForTesting() {
    _activeScrapes = 0;
    _lastSyncedAtByVenue.clear();
    _inFlightByVenue.clear();
  }

  static const List<CampusScrapeTarget> targets = [
    CampusScrapeTarget(
      venueKey: WorldLensSeed.cbitKey,
      displayName: 'CBIT',
      pageUrl: 'https://www.cbit.ac.in/',
      domainLabel: 'cbit.ac.in',
      allowedHosts: {'cbit.ac.in'},
      preferredSelectors: [
        '.news-events a',
        '.event-list a',
        '.events a',
        '.marquee a',
        '.notices a',
        '.notifications a',
        'article a',
        'main a',
      ],
    ),
    CampusScrapeTarget(
      venueKey: WorldLensSeed.cmrtcKey,
      displayName: 'CMR Technical Campus',
      pageUrl: 'https://cmrtc.ac.in/',
      domainLabel: 'cmrtc.ac.in',
      allowedHosts: {'cmrtc.ac.in'},
      preferredSelectors: [
        '.news-events a',
        '.events a',
        '.marquee a',
        '.circulars a',
        '.notifications a',
        'article a',
        'main a',
      ],
    ),
    CampusScrapeTarget(
      venueKey: WorldLensSeed.jntuhKey,
      displayName: 'JNTUH',
      pageUrl: 'https://jntuh.ac.in/',
      domainLabel: 'jntuh.ac.in',
      allowedHosts: {'jntuh.ac.in'},
      preferredSelectors: [
        '.notifications a',
        '.bulletin a',
        '.bulletins a',
        '.news a',
        '.events a',
        'marquee a',
        'main a',
      ],
    ),
    CampusScrapeTarget(
      venueKey: WorldLensSeed.vnrVjietKey,
      displayName: 'VNR VJIET',
      pageUrl: 'https://vnrvjiet.ac.in/',
      domainLabel: 'vnrvjiet.ac.in',
      allowedHosts: {'vnrvjiet.ac.in'},
      preferredSelectors: [
        '.announcements a',
        '.news a',
        '.events a',
        '.notices a',
        '.marquee a',
        'article a',
        'main a',
      ],
    ),
  ];

  static final Set<String> _boilerplateTitles = {
    'home',
    'about',
    'about us',
    'contact',
    'contact us',
    'login',
    'sign in',
    'register',
    'read more',
    'view all',
    'see all',
    'learn more',
    'click here',
    'more details',
    'download',
    'menu',
    'search',
    'academics',
    'admissions',
    'departments',
    'placements',
    'research',
    'alumni',
    'gallery',
    'faculty',
    'students',
    'library',
    'careers',
    'privacy policy',
    'terms',
    'disclaimer',
    'sitemap',
    'skip to content',
    'previous',
    'next',
    'close',
  };

  static const Map<String, int> _keywordWeights = {
    'hackathon': 5,
    'symposium': 4,
    'conference': 4,
    'workshop': 4,
    'fdp': 4,
    'sdp': 4,
    'fest': 4,
    'alumni meet': 4,
    'homecoming': 4,
    'webinar': 3,
    'seminar': 3,
    'summit': 3,
    'event': 3,
    'programme': 2,
    'program': 2,
    'notification': 3,
    'circular': 3,
    'announcement': 3,
    'notice': 2,
    'schedule': 2,
    'exam': 2,
    'admission': 2,
    'holiday': 2,
    '2026': 2,
    '2027': 2,
    '2k26': 2,
  };

  final http.Client _client;
  final bool _ownsClient;
  final Duration requestTimeout;
  final int maxEventsPerCampus;
  final int maxRedirects;
  final int maxResponseBytes;
  final Duration refreshCooldown;
  final int maxConcurrentScrapes;
  final bool enforceSharedState;
  final DateTime Function() _clock;

  static CampusScrapeTarget? findTarget(String venueKey) {
    final trimmed = venueKey.trim();
    for (final target in targets) {
      if (target.venueKey == trimmed) return target;
    }
    return null;
  }

  /// Computes a stable database-enforced idempotency key for an event.
  static String buildIdentityKey({
    required String venueKey,
    String? sourceUrl,
    required String title,
  }) {
    final cleanedUrl = sourceUrl?.trim().toLowerCase();
    if (cleanedUrl != null && cleanedUrl.isNotEmpty) {
      return '$venueKey|url:$cleanedUrl';
    }
    return '$venueKey|title:${_normalizeKey(title)}';
  }

  /// Fetches and parses a single official campus target enforcing HTTPS-only,
  /// allowlisted redirects, bounded body size, Content-Type validation, and a
  /// single total timeout covering headers AND body reading.
  Future<CampusParseOutcome> fetchAndParseOutcome(
    CampusScrapeTarget target, {
    void Function(String)? diagnostic,
  }) async {
    final stopwatch = Stopwatch()..start();
    var currentUri = Uri.parse(target.pageUrl);
    var redirectsFollowed = 0;

    try {
      while (true) {
        if (currentUri.scheme != 'https' ||
            !target.isHostAllowed(currentUri.host)) {
          return CampusParseOutcome(
            status: 'redirectBlocked',
            errorMessage:
                'Blocked non-HTTPS or off-domain URL for ${target.domainLabel}.',
          );
        }

        final remaining = requestTimeout - stopwatch.elapsed;
        if (remaining <= Duration.zero) {
          throw TimeoutException('Total scrape budget exceeded');
        }

        final request = http.Request('GET', currentUri)
          ..followRedirects = false
          ..headers.addAll(const {
            'User-Agent': browserUserAgent,
            'Accept': 'text/html,application/xhtml+xml;q=0.9,*/*;q=0.8',
          });

        final streamed = await _client.send(request).timeout(remaining);

        diagnostic?.call('GET $currentUri HTTP ${streamed.statusCode}');

        // Handle bounded HTTPS-only allowlisted redirects manually.
        if (streamed.statusCode >= 300 && streamed.statusCode < 400) {
          final location = streamed.headers['location']?.trim();
          if (location == null || location.isEmpty) {
            return CampusParseOutcome(
              status: 'error',
              errorMessage:
                  'Redirect without Location from ${target.domainLabel}.',
            );
          }
          if (redirectsFollowed >= maxRedirects) {
            return CampusParseOutcome(
              status: 'redirectBlocked',
              errorMessage:
                  'Too many redirects (>$maxRedirects) from ${target.domainLabel}.',
            );
          }
          final nextUri = currentUri.resolve(location);
          if (nextUri.scheme != 'https' ||
              !target.isHostAllowed(nextUri.host)) {
            return CampusParseOutcome(
              status: 'redirectBlocked',
              errorMessage:
                  'Blocked redirect to disallowed host or non-HTTPS URL.',
            );
          }
          redirectsFollowed++;
          currentUri = nextUri;
          continue;
        }

        if (streamed.statusCode != 200) {
          return CampusParseOutcome(
            status: 'error',
            errorMessage:
                'Official site ${target.domainLabel} returned HTTP ${streamed.statusCode}.',
          );
        }

        final contentType = (streamed.headers['content-type'] ?? '')
            .toLowerCase();
        final isHtml =
            contentType.isEmpty ||
            contentType.contains('text/html') ||
            contentType.contains('application/xhtml+xml');
        if (!isHtml) {
          return CampusParseOutcome(
            status: 'invalidContentType',
            errorMessage:
                'Unexpected Content-Type "$contentType" from ${target.domainLabel}.',
          );
        }

        // Read streamed body within the remaining timeout & byte cap.
        final bytes = <int>[];
        final bodyRemaining = requestTimeout - stopwatch.elapsed;
        if (bodyRemaining <= Duration.zero) {
          throw TimeoutException('Total scrape budget exceeded');
        }

        final bodyStream = streamed.stream.timeout(bodyRemaining);
        await for (final chunk in bodyStream) {
          if (bytes.length + chunk.length > maxResponseBytes) {
            return CampusParseOutcome(
              status: 'bodyTooLarge',
              errorMessage:
                  'Response from ${target.domainLabel} exceeded $maxResponseBytes bytes.',
            );
          }
          bytes.addAll(chunk);
        }

        final htmlBody = utf8.decode(bytes, allowMalformed: true);
        return parseHtmlOutcome(
          htmlBody,
          baseUri: currentUri,
          target: target,
          referenceNow: _clock().toUtc(),
          maxItems: maxEventsPerCampus,
          diagnostic: diagnostic,
        );
      }
    } on TimeoutException {
      return CampusParseOutcome(
        status: 'timeout',
        errorMessage:
            'Request to ${target.domainLabel} timed out after ${requestTimeout.inSeconds}s.',
      );
    } catch (error) {
      return CampusParseOutcome(
        status: 'error',
        errorMessage:
            'Could not fetch events from ${target.domainLabel}: ${error.runtimeType}',
      );
    }
  }

  /// Convenience wrapper returning parsed candidates or throwing on failure.
  Future<List<ScrapedEventCandidate>> fetchAndParseTarget(
    CampusScrapeTarget target,
  ) async {
    final outcome = await fetchAndParseOutcome(target);
    if (outcome.status == 'timeout') {
      throw TimeoutException(outcome.errorMessage ?? 'Request timed out');
    }
    if (outcome.status != 'ok' && outcome.status != 'empty') {
      throw StateError(
        outcome.errorMessage ?? 'Scrape failed: ${outcome.status}',
      );
    }
    return outcome.candidates;
  }

  /// Detects JS-only SPA shells and parses static HTML into deduplicated,
  /// allowlisted HTTPS candidates.
  static CampusParseOutcome parseHtmlOutcome(
    String rawHtml, {
    required Uri baseUri,
    required CampusScrapeTarget target,
    required DateTime referenceNow,
    int maxItems = 8,
    void Function(String)? diagnostic,
  }) {
    final document = html_parser.parse(rawHtml);

    if (_looksJavaScriptOnly(document)) {
      return CampusParseOutcome(
        status: 'jsOnly',
        errorMessage:
            '${target.domainLabel} appears to render events via JavaScript only (unsupported by static HTML parser).',
      );
    }

    final candidates = parseHtml(
      rawHtml,
      baseUri: baseUri,
      target: target,
      referenceNow: referenceNow,
      maxItems: maxItems,
      diagnostic: diagnostic,
    );

    return CampusParseOutcome(
      status: candidates.isEmpty ? 'empty' : 'ok',
      candidates: candidates,
    );
  }

  static bool _looksJavaScriptOnly(Document document) {
    final lowerBody = (document.body?.innerHtml ?? '').toLowerCase();
    final scriptCount = document.querySelectorAll('script').length;
    final visibleText = _cleanWhitespace(document.body?.text ?? '');

    final hasSpaMount =
        document.querySelector('#root') != null ||
        document.querySelector('#app') != null ||
        document.querySelector('#__next') != null;
    final mentionsEnableJs =
        lowerBody.contains('enable javascript') ||
        lowerBody.contains('requires javascript');

    if (mentionsEnableJs && visibleText.length < 180) return true;
    if (hasSpaMount && scriptCount > 0 && visibleText.length < 80) return true;
    return false;
  }

  /// Parses HTML fixtures cleanly into deduplicated, ranked
  /// [ScrapedEventCandidate] items with validated absolute HTTPS URLs.
  static List<ScrapedEventCandidate> parseHtml(
    String rawHtml, {
    required Uri baseUri,
    required CampusScrapeTarget target,
    required DateTime referenceNow,
    int maxItems = 8,
    void Function(String)? diagnostic,
  }) {
    final document = html_parser.parse(rawHtml);

    // Strip pure navigation chrome so header/footer links do not pollute results.
    for (final selector in ['nav', 'header', 'footer', 'script', 'style']) {
      for (final node in document.querySelectorAll(selector)) {
        node.remove();
      }
    }

    final anchors = <Element>[];
    final seenElements = <Element>{};

    for (final selector in target.preferredSelectors) {
      for (final el in document.querySelectorAll(selector)) {
        if (seenElements.add(el)) {
          anchors.add(el);
        }
      }
    }

    {
      for (final el in document.querySelectorAll('a[href]')) {
        if (seenElements.add(el)) {
          anchors.add(el);
        }
      }
    }

    final fallbackDate = DateTime.utc(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
    );
    final candidates = <ScrapedEventCandidate>[];
    final seenTitles = <String>{};
    final seenUrls = <String>{};

    final rejected = <String, int>{};
    void reject(String reason) => rejected.update(reason, (count) => count + 1, ifAbsent: () => 1);
    for (final anchor in anchors) {
      final rawHref = anchor.attributes['href']?.trim() ?? '';
      final resolvedUrl = _resolveValidatedHttpsUrl(baseUri, rawHref, target);
      if (resolvedUrl == null) { reject('invalid or off-site URL'); continue; }

      final rawTitle = _cleanWhitespace(anchor.text);
      if (!_isValidTitle(rawTitle)) { reject('invalid title'); continue; }

      final normalizedTitle = _normalizeKey(rawTitle);
      if (normalizedTitle.length < 8) { reject('short title'); continue; }

      // Only include parent text when the parent wraps this single link
      // (e.g. an individual <li> row), so undated links never inherit a date
      // from a sibling event inside a shared container <div>.
      final parent = anchor.parent;
      final parentLinkCount = parent == null
          ? 0
          : parent.querySelectorAll('a').length;
      final contextText = parentLinkCount <= 1
          ? _cleanWhitespace(parent?.text ?? rawTitle)
          : rawTitle;
      final score = _scoreCandidate(rawTitle, resolvedUrl, contextText);
      if (score <= 0) { reject('unrelated link'); continue; }

      if (!seenTitles.add(normalizedTitle)) { reject('duplicate title'); continue; }
      if (!seenUrls.add(resolvedUrl.toLowerCase())) { reject('duplicate URL'); continue; }

      final parsedDate =
          _tryExtractDate(rawTitle) ?? _tryExtractDate(contextText);
      final hasVerifiedDate = parsedDate != null;
      final startAt = parsedDate ?? fallbackDate;

      final description = hasVerifiedDate
          ? 'Official notice from ${target.domainLabel}. Tap domain badge to verify details.'
          : 'Official notice from ${target.domainLabel} (date on official site).';

      candidates.add(
        ScrapedEventCandidate(
          title: _truncate(rawTitle, 140),
          description: description,
          sourceUrl: resolvedUrl,
          startAt: startAt,
          endAt: DateTime.utc(
            startAt.year,
            startAt.month,
            startAt.day,
            23,
            59,
            59,
          ),
          hasVerifiedDate: hasVerifiedDate,
          relevanceScore: score,
        ),
      );
    }

    diagnostic?.call('$baseUri parsed ${anchors.length} links, kept ${candidates.length} candidates before limit $maxItems, rejected $rejected');
    candidates.sort((a, b) {
      final scoreCompare = b.relevanceScore.compareTo(a.relevanceScore);
      if (scoreCompare != 0) return scoreCompare;
      return b.startAt.compareTo(a.startAt);
    });

    return candidates.take(maxItems.clamp(1, 8)).toList(growable: false);
  }

  /// Fetches and idempotently upserts live notices/events for a single venue
  /// into PostgreSQL `VenueEvent`. Enforces cooldown, concurrency control,
  /// and preserves all `isVerified == true` records and missing prior events.
  Future<VenueEventSyncResult> syncVenue(
    Session session,
    String venueKey,
  ) async {
    final now = _clock().toUtc();
    final target = findTarget(venueKey);
    if (target == null) {
      return VenueEventSyncResult(
        venueKey: venueKey,
        sourceUrl: '',
        status: 'unsupported',
        eventsFound: 0,
        eventsAdded: 0,
        eventsUpdated: 0,
        eventsSkippedVerified: 0,
        errorMessage: 'No official scraper configured for $venueKey.',
        syncedAt: now,
      );
    }

    if (enforceSharedState) {
      final existingInFlight = _inFlightByVenue[target.venueKey];
      if (existingInFlight != null) {
        return existingInFlight;
      }

      final lastSynced = _lastSyncedAtByVenue[target.venueKey];
      if (lastSynced != null && now.difference(lastSynced) < refreshCooldown) {
        return VenueEventSyncResult(
          venueKey: target.venueKey,
          sourceUrl: target.pageUrl,
          status: 'cooldown',
          eventsFound: 0,
          eventsAdded: 0,
          eventsUpdated: 0,
          eventsSkippedVerified: 0,
          errorMessage:
              'Please wait before refreshing ${target.domainLabel} again.',
          syncedAt: now,
        );
      }

      if (_activeScrapes >= maxConcurrentScrapes) {
        return VenueEventSyncResult(
          venueKey: target.venueKey,
          sourceUrl: target.pageUrl,
          status: 'busy',
          eventsFound: 0,
          eventsAdded: 0,
          eventsUpdated: 0,
          eventsSkippedVerified: 0,
          errorMessage: 'Another campus sync is currently running.',
          syncedAt: now,
        );
      }
    }

    final future = _executeSyncVenue(session, target, now);
    if (enforceSharedState) {
      _inFlightByVenue[target.venueKey] = future;
      _activeScrapes++;
    }

    try {
      final result = await future;
      if (enforceSharedState &&
          (result.status == 'ok' ||
              result.status == 'empty' ||
              result.status == 'jsOnly')) {
        _lastSyncedAtByVenue[target.venueKey] = _clock().toUtc();
      }
      return result;
    } finally {
      if (enforceSharedState) {
        unawaited(_inFlightByVenue.remove(target.venueKey));
        _activeScrapes = (_activeScrapes - 1).clamp(0, 999);
      }
    }
  }

  Future<VenueEventSyncResult> _executeSyncVenue(
    Session session,
    CampusScrapeTarget target,
    DateTime now,
  ) async {
    final outcome = await fetchAndParseOutcome(target, diagnostic: (message) {
      session.log('Campus events $message');
    });
    session.log('Campus events ${target.pageUrl} result ${outcome.status}, '
        '${outcome.candidates.length} candidates ${outcome.errorMessage ?? ''}');
    if (outcome.status != 'ok' && outcome.status != 'empty') {
      return VenueEventSyncResult(
        venueKey: target.venueKey,
        sourceUrl: target.pageUrl,
        status: outcome.status,
        eventsFound: 0,
        eventsAdded: 0,
        eventsUpdated: 0,
        eventsSkippedVerified: 0,
        errorMessage: outcome.errorMessage,
        syncedAt: now,
      );
    }

    final parsed = outcome.candidates;
    final existingRows = await VenueEvent.db.find(
      session,
      where: (t) => t.venueKey.equals(target.venueKey),
    );

    var added = 0;
    var updated = 0;
    var skippedVerified = 0;

    for (final candidate in parsed) {
      final identityKey = buildIdentityKey(
        venueKey: target.venueKey,
        sourceUrl: candidate.sourceUrl,
        title: candidate.title,
      );
      final candidateNormTitle = _normalizeKey(candidate.title);
      final candidateUrlLower = candidate.sourceUrl.toLowerCase();

      VenueEvent? match;
      for (final row in existingRows) {
        final sameIdentity = row.identityKey == identityKey;
        final sameUrl =
            row.sourceUrl != null &&
            row.sourceUrl!.trim().toLowerCase() == candidateUrlLower;
        final sameTitle = _normalizeKey(row.title) == candidateNormTitle;
        if (sameIdentity || sameUrl || sameTitle) {
          match = row;
          break;
        }
      }

      if (match != null) {
        // NEVER overwrite or delete organizer-verified events like YUGMORA '26
        // or curated DEMO PREVIEW records.
        if (match.isVerified ||
            match.sourceType == 'verified' ||
            match.sourceType == 'demo_preview') {
          skippedVerified++;
          continue;
        }

        final changed =
            match.title != candidate.title ||
            match.description != candidate.description ||
            match.sourceUrl != candidate.sourceUrl ||
            match.identityKey != identityKey ||
            match.hasVerifiedDate != candidate.hasVerifiedDate ||
            (candidate.hasVerifiedDate &&
                (match.startAt != candidate.startAt ||
                    match.endAt != candidate.endAt));

        if (changed) {
          final updatedRow = await VenueEvent.db.updateRow(
            session,
            match.copyWith(
              identityKey: identityKey,
              sourceType: 'scraped',
              hasVerifiedDate: candidate.hasVerifiedDate,
              title: candidate.title,
              description: candidate.description,
              sourceUrl: candidate.sourceUrl,
              startAt: candidate.hasVerifiedDate
                  ? candidate.startAt
                  : match.startAt,
              endAt: candidate.hasVerifiedDate ? candidate.endAt : match.endAt,
            ),
          );
          final idx = existingRows.indexOf(match);
          if (idx >= 0) existingRows[idx] = updatedRow;
          updated++;
        }
      } else {
        try {
          final inserted = await VenueEvent.db.insertRow(
            session,
            VenueEvent(
              venueKey: target.venueKey,
              identityKey: identityKey,
              sourceType: 'scraped',
              hasVerifiedDate: candidate.hasVerifiedDate,
              title: candidate.title,
              description: candidate.description,
              startAt: candidate.startAt,
              endAt: candidate.endAt,
              sourceUrl: candidate.sourceUrl,
              registrationUrl: candidate.sourceUrl,
              isVerified: false,
              createdAt: now,
            ),
          );
          existingRows.add(inserted);
          added++;
        } on Exception {
          // Concurrent insert hit unique identityKey index cleanly.
          final concurrent = await VenueEvent.db.findFirstRow(
            session,
            where: (t) => t.identityKey.equals(identityKey),
          );
          if (concurrent != null && concurrent.isVerified) {
            skippedVerified++;
          }
        }
      }
    }

    return VenueEventSyncResult(
      venueKey: target.venueKey,
      sourceUrl: target.pageUrl,
      status: parsed.isEmpty ? 'empty' : 'ok',
      eventsFound: parsed.length,
      eventsAdded: added,
      eventsUpdated: updated,
      eventsSkippedVerified: skippedVerified,
      errorMessage: null,
      syncedAt: now,
    );
  }

  /// Syncs all four canonical campus websites independently so one failure
  /// never aborts the others.
  Future<CampusEventsSyncSummary> syncAll(Session session) async {
    final results = <VenueEventSyncResult>[];
    var succeeded = 0;
    var totalAdded = 0;
    var totalUpdated = 0;

    for (final target in targets) {
      final result = await syncVenue(session, target.venueKey);
      results.add(result);
      if (result.status == 'ok' || result.status == 'empty') {
        succeeded++;
      }
      totalAdded += result.eventsAdded;
      totalUpdated += result.eventsUpdated;
    }

    return CampusEventsSyncSummary(
      venuesAttempted: targets.length,
      venuesSucceeded: succeeded,
      totalAdded: totalAdded,
      totalUpdated: totalUpdated,
      results: results,
      syncedAt: _clock().toUtc(),
    );
  }

  static String? _resolveValidatedHttpsUrl(
    Uri baseUri,
    String rawHref,
    CampusScrapeTarget target,
  ) {
    if (rawHref.isEmpty) return null;
    final lower = rawHref.toLowerCase();
    if (lower.startsWith('#') ||
        lower.startsWith('javascript:') ||
        lower.startsWith('mailto:') ||
        lower.startsWith('tel:') ||
        lower.startsWith('data:')) {
      return null;
    }

    final Uri resolved;
    try {
      resolved = baseUri.resolve(rawHref);
    } on FormatException {
      return null;
    }

    // Strict HTTPS-only + official domain allowlist validation for relative
    // and absolute links alike.
    if (resolved.scheme != 'https') return null;
    if (resolved.host.isEmpty || !target.isHostAllowed(resolved.host)) {
      return null;
    }
    return resolved.toString();
  }

  static bool _isValidTitle(String title) {
    if (title.length < 12 || title.length > 220) return false;
    final lower = title.toLowerCase();
    if (_boilerplateTitles.contains(lower)) return false;
    if (RegExp(r'^[\d\s\W]+$').hasMatch(title)) return false;
    return true;
  }

  static int _scoreCandidate(String title, String url, String contextText) {
    final haystack = '$title $url $contextText'.toLowerCase();
    var score = 0;
    for (final entry in _keywordWeights.entries) {
      if (haystack.contains(entry.key)) {
        score += entry.value;
      }
    }
    final lowerUrl = url.toLowerCase();
    if (lowerUrl.endsWith('.pdf')) score += 2;
    if (lowerUrl.contains('event') ||
        lowerUrl.contains('notice') ||
        lowerUrl.contains('notification') ||
        lowerUrl.contains('circular') ||
        lowerUrl.contains('bulletin') ||
        lowerUrl.contains('news')) {
      score += 2;
    }
    return score;
  }

  static DateTime? _tryExtractDate(String text) {
    final iso = RegExp(r'\b(20\d{2})-(\d{1,2})-(\d{1,2})\b').firstMatch(text);
    if (iso != null) {
      return _safeUtcDate(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    final dmy = RegExp(
      r'\b(\d{1,2})[-/](\d{1,2})[-/](20\d{2})\b',
    ).firstMatch(text);
    if (dmy != null) {
      return _safeUtcDate(
        int.parse(dmy.group(3)!),
        int.parse(dmy.group(2)!),
        int.parse(dmy.group(1)!),
      );
    }

    const months = <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final mdy = RegExp(
      r'\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+(\d{1,2})(?:st|nd|rd|th)?,?\s+(20\d{2})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (mdy != null) {
      final month = months[mdy.group(1)!.substring(0, 3).toLowerCase()];
      if (month != null) {
        return _safeUtcDate(
          int.parse(mdy.group(3)!),
          month,
          int.parse(mdy.group(2)!),
        );
      }
    }

    final dMonthY = RegExp(
      r'\b(\d{1,2})(?:st|nd|rd|th)?\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?,?\s+(20\d{2})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (dMonthY != null) {
      final month = months[dMonthY.group(2)!.substring(0, 3).toLowerCase()];
      if (month != null) {
        return _safeUtcDate(
          int.parse(dMonthY.group(3)!),
          month,
          int.parse(dMonthY.group(1)!),
        );
      }
    }

    return null;
  }

  static DateTime? _safeUtcDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  static String _cleanWhitespace(String input) {
    return input.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _normalizeKey(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _truncate(String input, int maxLen) {
    if (input.length <= maxLen) return input;
    return '${input.substring(0, maxLen - 1).trim()}…';
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
