import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'campus_event_scraper_service.dart';

abstract class LiveEventsProvider {
  Future<List<VenueEvent>> upcoming(Venue venue);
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

  Future<void> refresh(Session session, Venue venue) {
    final key = venue.venueKey;
    final running = _running[key];
    if (running != null) return running;
    final future = _refresh(session, venue);
    _running[key] = future;
    return future.whenComplete(() => _running.remove(key));
  }

  Future<void> _refresh(Session session, Venue venue) async {
    final cached = await ExternalEventCache.db.findFirstRow(
      session,
      where: (t) => t.venueKey.equals(venue.venueKey),
    );
    final now = DateTime.now().toUtc();
    if (cached != null && now.difference(cached.refreshedAt) < ttl) return;
    var success = true;
    var events = <VenueEvent>[];
    if (CampusEventScraperService.findTarget(venue.venueKey) != null) {
      try {
        final result = await _scraper.syncVenue(session, venue.venueKey);
        if (!['ok', 'empty', 'jsOnly', 'cooldown'].contains(result.status)) {
          success = false;
        }
      } catch (_) {
        success = false;
      }
    }
    if (provider != null) {
      try {
        events = await provider!.upcoming(venue);
      } catch (_) {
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
