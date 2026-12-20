import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'campus_event_scraper_service.dart';

abstract class LiveEventsProvider {
  Future<List<VenueEvent>> upcoming(Venue venue);
}

class SerpApiEventsProvider implements LiveEventsProvider {
  SerpApiEventsProvider(this.client, this.key);
  final http.Client client;
  final String key;

  @override
  Future<List<VenueEvent>> upcoming(Venue venue) async {
    final response = await client.get(Uri.https('serpapi.com', '/search.json', {
      'engine': 'google_events',
      'q': venue.canonicalName,
      'api_key': key,
    })).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) throw StateError('Events provider unavailable');
    final body = jsonDecode(response.body) as Map;
    final results = <VenueEvent>[];
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final matchTerms = <String>{
      venue.canonicalName.toLowerCase(),
      ...venue.aliases.map((a) => a.toLowerCase()),
    }..removeWhere((s) => s.length < 3);

    for (final event in (body['events_results'] as List? ?? []).whereType<Map>()) {
      final rawStart = event['date']?['start_date']?.toString() ?? '';
      final start = _parseSerpApiDate(rawStart, today);
      final address = event['address'];
      final venueName = event['venue'] is Map
          ? (event['venue']['name']?.toString() ?? '')
          : '';
      final location =
          '${address is List ? address.join(' ') : address?.toString() ?? ''} $venueName'
              .toLowerCase();
      final title = event['title']?.toString().trim();
      if (start == null ||
          start.isBefore(today) ||
          title == null ||
          title.isEmpty ||
          !matchTerms.any((term) => location.contains(term))) {
        continue;
      }
      final rawLink = event['link']?.toString();
      results.add(VenueEvent(
        venueKey: venue.venueKey,
        identityKey: 'serpapi:${venue.venueKey}:${rawLink ?? title.toLowerCase()}',
        sourceType: 'serpapi',
        hasVerifiedDate: true,
        title: title,
        description: event['description']?.toString() ?? '',
        startAt: start.toUtc(),
        endAt: DateTime.utc(start.year, start.month, start.day, 23, 59, 59),
        sourceUrl: rawLink,
        isVerified: false,
        createdAt: now,
      ));
    }
    return results;
  }

  /// Parses SerpApi `google_events` date strings such as ISO dates,
  /// `"Dec 20"`, `"Dec 21, 2026"`, `"Sat, Dec 20"`, or `"20 Dec 2026"`.
  static DateTime? _parseSerpApiDate(String raw, DateTime today) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return DateTime.utc(iso.year, iso.month, iso.day);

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

    // "Dec 20" or "Dec 20, 2026" (optional weekday prefix like "Sat, ").
    final mdy = RegExp(
      r'(?:[A-Za-z]+,\s*)?(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+(\d{1,2})(?:st|nd|rd|th)?(?:,?\s+(20\d{2}))?',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (mdy != null) {
      final month = months[mdy.group(1)!.substring(0, 3).toLowerCase()];
      final day = int.parse(mdy.group(2)!);
      final explicitYear = mdy.group(3);
      if (month != null) {
        final year = explicitYear != null ? int.parse(explicitYear) : today.year;
        var parsed = DateTime.utc(year, month, day);
        if (explicitYear == null && parsed.isBefore(today)) {
          // Handle December -> January rollover only when year is omitted.
          if (today.month >= 11 && month <= 2) {
            parsed = DateTime.utc(year + 1, month, day);
          }
        }
        return parsed;
      }
    }

    // "20 Dec 2026"
    final dmy = RegExp(
      r'\b(\d{1,2})\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?,?\s+(20\d{2})\b',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (dmy != null) {
      final day = int.parse(dmy.group(1)!);
      final month = months[dmy.group(2)!.substring(0, 3).toLowerCase()];
      final year = int.parse(dmy.group(3)!);
      if (month != null) {
        return DateTime.utc(year, month, day);
      }
    }

    return null;
  }
}

LiveEventsProvider eventsProvider(http.Client client, String key) {
  if (key.startsWith('serpapi:')) {
    return SerpApiEventsProvider(client, key.substring('serpapi:'.length));
  }
  if (RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(key)) {
    return SerpApiEventsProvider(client, key);
  }
  return TicketmasterEventsProvider(client, key);
}

/// Ticketmaster Discovery API adapter. Results require a real start date.
class TicketmasterEventsProvider implements LiveEventsProvider {
  TicketmasterEventsProvider(this.client, this.key);
  final http.Client client;
  final String key;

  @override
  Future<List<VenueEvent>> upcoming(Venue venue) async {
    final now = DateTime.now().toUtc();
    final response = await client
        .get(
          Uri.https('app.ticketmaster.com', '/discovery/v2/events.json', {
            'apikey': key,
            'keyword': venue.canonicalName,
            'startDateTime': '${now.toIso8601String().split('.').first}Z',
            'size': '20',
          }),
        )
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw StateError('Events provider unavailable');
    }
    final body = jsonDecode(response.body) as Map;
    final events = body['_embedded']?['events'] as List? ?? [];
    final result = <VenueEvent>[];
    for (final e in events.whereType<Map>()) {
      final start = DateTime.tryParse(
        e['dates']?['start']?['dateTime']?.toString() ?? '',
      );
      final embeddedVenue = (e['_embedded']?['venues'] as List? ?? [])
          .whereType<Map>();
      if (start == null ||
          start.isBefore(now) ||
          e['id'] == null ||
          e['name'] == null ||
          !embeddedVenue.any(
            (v) =>
                v['name']?.toString().toLowerCase() ==
                venue.canonicalName.toLowerCase(),
          )) {
        continue;
      }
      result.add(
        VenueEvent(
          venueKey: venue.venueKey,
          identityKey: 'ticketmaster:${e['id']}',
          sourceType: 'ticketmaster',
          hasVerifiedDate: true,
          title: e['name'].toString(),
          description: e['info']?.toString() ?? '',
          startAt: start.toUtc(),
          endAt:
              DateTime.tryParse(
                e['dates']?['end']?['dateTime']?.toString() ?? '',
              )?.toUtc() ??
              start.toUtc(),
          sourceUrl: e['url']?.toString(),
          isVerified: false,
          createdAt: now,
        ),
      );
    }
    return result;
  }
}

class VenueEventsService {
  VenueEventsService(this.provider);
  final LiveEventsProvider? provider;
  static const ttl = Duration(hours: 3);
  static final _running = <String, Future<void>>{};
  static final _scraper = CampusEventScraperService();

  static Future<void> refreshCampus(Session request, String venueKey) async {
    if (request.serverpod.runMode == ServerpodRunMode.test ||
        CampusEventScraperService.findTarget(venueKey) == null) return;
    final session = await request.serverpod.createSession();
    try {
      final result = await _scraper.syncVenue(session, venueKey);
      session.log(
        '[WorldLens/Scraper] venue=$venueKey source=${result.sourceUrl} '
        'status=${result.status} found=${result.eventsFound} '
        'added=${result.eventsAdded} updated=${result.eventsUpdated} '
        'skippedVerified=${result.eventsSkippedVerified}'
        '${result.errorMessage != null ? ' error="${result.errorMessage}"' : ''}',
      );
    } finally {
      await session.close();
    }
  }

  Future<void> refresh(Session session, Venue venue) {
    final key = venue.venueKey;
    final running = _running[key];
    if (running != null) return running;
    final future = _refresh(session, venue);
    _running[key] = future;
    return future.whenComplete(() => _running.remove(key));
  }

  Future<void> _refresh(Session session, Venue venue) async {
    if (provider == null) return;
    final cached = await ExternalEventCache.db.findFirstRow(
      session,
      where: (t) => t.venueKey.equals(venue.venueKey),
    );
    final now = DateTime.now().toUtc();
    if (cached != null && now.difference(cached.refreshedAt) < ttl) return;
    var success = true;
    var events = <VenueEvent>[];
    if (provider != null) {
      try {
        events = await provider!.upcoming(venue);
      } catch (_) {
        session.log('External events provider failed; using cached events.');
        success = false;
      }
    }
    if (!success) return;
    // Provider events are kept separately from curated and scraped event rows.
    final row = ExternalEventCache(
      venueKey: venue.venueKey,
      payload: jsonEncode(events.map((e) => e.toJson()).toList()),
      refreshedAt: now,
    );
    if (cached == null) {
      try {
        await ExternalEventCache.db.insertRow(session, row);
      } catch (_) {}
    } else {
      row.id = cached.id;
      await ExternalEventCache.db.updateRow(session, row);
    }
  }

  Future<List<VenueEvent>> cached(Session session, String key) async {
    final row = await ExternalEventCache.db.findFirstRow(
      session,
      where: (t) => t.venueKey.equals(key),
    );
    if (row == null) return [];
    try {
      return (jsonDecode(row.payload) as List)
          .whereType<Map<String, dynamic>>()
          .map(VenueEvent.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
