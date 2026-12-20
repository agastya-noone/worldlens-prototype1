import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'venue_matcher.dart';

String? serverSecret(
  Map<String, String> passwords,
  String name, [
  String? env,
]) {
  final value = passwords[name]?.trim();
  if (value != null && value.isNotEmpty) return value;
  final fallback = Platform.environment[env ?? name]?.trim();
  return fallback == null || fallback.isEmpty ? null : fallback;
}

class OcrQuery {
  static String normalize(String input) => input
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .replaceAll(
        RegExp(
          r'\b(camera|scan|rescan|flash|battery|loading|auto scan|worldlens)\b',
        ),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static String searchText(String input) {
    final lines = input
        .split(RegExp(r'[\n\r]+'))
        .map((s) => s.trim())
        .where((s) => normalize(s).length >= 3)
        .toList();
    if (lines.isEmpty) return '';
    return lines
        .map(normalize)
        .where((s) => s.isNotEmpty)
        .join(' ')
        .split(' ')
        .take(24)
        .join(' ');
  }

  static bool plausible(String input) {
    final text = normalize(input);
    return text.length >= 4 && RegExp(r'\p{L}', unicode: true).hasMatch(text);
  }

  static bool supportsName(String query, String name) {
    final q = normalize(query);
    final n = normalize(name);
    if (n.isEmpty) return false;
    if (' $q '.contains(' $n ')) return true;
    const generic = {
      'the',
      'of',
      'and',
      'college',
      'university',
      'institute',
      'school',
      'building',
      'campus',
      'road',
      'india',
      'hyderabad',
    };
    final words = n
        .split(' ')
        .where((w) => w.length >= 3 && !generic.contains(w))
        .toSet();
    final tokens = q.split(' ').toSet();
    return words.isNotEmpty &&
        words.where(tokens.contains).length / words.length >= 0.75;
  }
}

class PlaceCandidate {
  const PlaceCandidate({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.provider,
    this.address,
    this.website,
  });
  final String id, name, provider;
  final double lat, lng;
  final String? address, website;

  double distanceTo(PlaceCandidate other) {
    const radians = math.pi / 180;
    final a = math.sin((other.lat - lat) * radians / 2);
    final b = math.sin((other.lng - lng) * radians / 2);
    final h =
        a * a + math.cos(lat * radians) * math.cos(other.lat * radians) * b * b;
    return 12742000 * math.asin(math.sqrt(h.clamp(0.0, 1.0)));
  }
}

abstract class PlaceProvider {
  Future<PlaceCandidate?> search(String query, double? lat, double? lng);
}

class GooglePlacesProvider implements PlaceProvider {
  GooglePlacesProvider(this.client, this.key);
  final http.Client client;
  final String key;
  static const timeout = Duration(seconds: 5);

  @override
  Future<PlaceCandidate?> search(String query, double? lat, double? lng) async {
    final body = <String, dynamic>{'textQuery': query, 'pageSize': 5};
    if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
      body['locationBias'] = {
        'circle': {
          'center': {'latitude': lat, 'longitude': lng},
          'radius': 50000.0,
        },
      };
    }
    final response = await client
        .post(
          Uri.parse('https://places.googleapis.com/v1/places:searchText'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask':
                'places.id,places.displayName,places.location,places.formattedAddress',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    for (final p in (data['places'] as List? ?? []).whereType<Map>()) {
      final name = p['displayName']?['text'] as String?;
      final loc = p['location'] as Map?;
      final id = p['id'] as String?;
      if (name == null ||
          id == null ||
          loc == null ||
          !OcrQuery.supportsName(query, name)) {
        continue;
      }
      final lat = (loc['latitude'] as num?)?.toDouble();
      final lng = (loc['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      return PlaceCandidate(
        id: id,
        name: name,
        lat: lat,
        lng: lng,
        provider: 'google_places',
        address: p['formattedAddress'] as String?,
      );
    }
    return null;
  }

  Future<({double? rating, int? count, List<SourcedReview> reviews})?> details(
    String id,
  ) async {
    final response = await client
        .get(
          Uri.https('places.googleapis.com', '/v1/places/$id'),
          headers: {
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask': 'rating,userRatingCount,reviews,googleMapsUri',
          },
        )
        .timeout(timeout);
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final reviews = <SourcedReview>[];
    for (final r in (data['reviews'] as List? ?? []).whereType<Map>()) {
      final text = r['text']?['text'] as String?;
      final rating = r['rating'] as num?;
      if (text == null || rating == null) continue;
      reviews.add(
        SourcedReview(
          source: 'google_places',
          author:
              r['authorAttribution']?['displayName'] as String? ??
              'Google user',
          rating: rating.toInt(),
          text: text,
          sourceUrl:
              r['googleMapsUri'] as String? ?? data['googleMapsUri'] as String?,
        ),
      );
    }
    return (
      rating: (data['rating'] as num?)?.toDouble(),
      count: data['userRatingCount'] as int?,
      reviews: reviews,
    );
  }
}

class NominatimProvider implements PlaceProvider {
  NominatimProvider(this.client);
  final http.Client client;
  static DateTime? _lastRequest;
  static Future<void> _gate = Future.value();

  @override
  Future<PlaceCandidate?> search(String query, double? lat, double? lng) {
    final completer = Completer<PlaceCandidate?>();
    _gate = _gate.catchError((Object _) {}).then((_) async {
      try {
        final last = _lastRequest;
        if (last != null) {
          final delay =
              const Duration(seconds: 1) - DateTime.now().difference(last);
          if (delay > Duration.zero) await Future<void>.delayed(delay);
        }
        _lastRequest = DateTime.now();
        final response = await client
            .get(
              Uri.https('nominatim.openstreetmap.org', '/search', {
                'q': query,
                'format': 'jsonv2',
                'limit': '5',
              }),
              headers: {
                'User-Agent': 'WorldLens/1.0',
                'Accept': 'application/json',
              },
            )
            .timeout(const Duration(seconds: 5));
        if (response.statusCode != 200) {
          completer.complete(null);
          return;
        }
        for (final p in (jsonDecode(response.body) as List).whereType<Map>()) {
          final name =
              (p['name'] as String?) ??
              (p['display_name'] as String? ?? '').split(',').first;
          final lat = double.tryParse(p['lat']?.toString() ?? '');
          final lng = double.tryParse(p['lon']?.toString() ?? '');
          if (lat == null ||
              lng == null ||
              !OcrQuery.supportsName(query, name)) {
            continue;
          }
          completer.complete(
            PlaceCandidate(
              id: '${p['osm_type']}:${p['osm_id']}',
              name: name,
              lat: lat,
              lng: lng,
              provider: 'osm',
              address: p['display_name'] as String?,
            ),
          );
          return;
        }
        completer.complete(null);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }
}

class UniversalVenueResolver {
  UniversalVenueResolver({required this.google, required this.osm});
  final PlaceProvider? google;
  final PlaceProvider osm;
  static const ttl = Duration(hours: 12);
  static final Map<String, Future<VenueResolutionResult>> _inFlight = {};

  Future<VenueResolutionResult> resolve(
    Session session,
    String text, {
    double? latitude,
    double? longitude,
  }) {
    final query = OcrQuery.searchText(text);
    final key = OcrQuery.normalize(query);
    if (!OcrQuery.plausible(key)) {
      return Future.value(
        VenueResolutionResult(status: 'notFound', source: 'no_match'),
      );
    }
    final existing = _inFlight[key];
    if (existing != null) return existing;
    final future = _resolve(session, query, key, latitude, longitude);
    _inFlight[key] = future;
    return future.whenComplete(() {
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    });
  }

  Future<VenueResolutionResult> _resolve(
    Session session,
    String query,
    String key,
    double? lat,
    double? lng,
  ) async {
    final verified = await Venue.db.find(
      session,
      where: (t) => t.isVerified.equals(true),
    );
    final match = BackendVenueMatcher.resolve(query, verified);
    if (match.status == 'matched') {
      match.source = 'backend_verified';
      return match;
    }
    final cached = await ExternalVenueCache.db.findFirstRow(
      session,
      where: (t) => t.queryKey.equals(key),
    );
    if (cached != null &&
        DateTime.now().toUtc().difference(cached.refreshedAt) < ttl) {
      final venue = await Venue.db.findFirstRow(
        session,
        where: (t) => t.venueKey.equals(cached.venueKey),
      );
      if (venue != null) {
        return VenueResolutionResult(
          status: 'matched',
          venue: venue,
          source: cached.provider,
        );
      }
    }
    // Google search and OSM search use the OCR text. GPS only biases Google.
    PlaceCandidate? candidate;
    for (final provider in [?google, osm]) {
      try {
        candidate = await provider.search(query, lat, lng);
        if (candidate != null) break;
      } catch (_) {
        /* Try the next provider. */
      }
    }
    if (candidate == null) {
      return VenueResolutionResult(status: 'notFound', source: 'no_match');
    }
    if (candidate.provider == 'google_places') {
      try {
        final extra = await osm
            .search(query, null, null)
            .timeout(const Duration(seconds: 2));
        if (extra != null && candidate.distanceTo(extra) <= 500) {
          candidate = PlaceCandidate(
            id: candidate.id,
            name: candidate.name,
            lat: candidate.lat,
            lng: candidate.lng,
            provider: candidate.provider,
            address: candidate.address ?? extra.address,
            website: candidate.website ?? extra.website,
          );
        }
      } catch (_) {
        // Enrichment is optional.
      }
    }
    final resolved = candidate!;
    final now = DateTime.now().toUtc();
    final venueKey = '${resolved.provider}:${resolved.id}';
    var venue = await Venue.db.findFirstRow(
      session,
      where: (t) => t.venueKey.equals(venueKey),
    );
    if (venue == null) {
      final row = Venue(
        venueKey: venueKey,
        canonicalName: resolved.name,
        aliases: [],
        category: 'other',
        address: resolved.address,
        latitude: resolved.lat,
        longitude: resolved.lng,
        website: resolved.website,
        isVerified: false,
        createdAt: now,
        updatedAt: now,
      );
      try {
        venue = await Venue.db.insertRow(session, row);
      } catch (_) {
        venue = await Venue.db.findFirstRow(
          session,
          where: (t) => t.venueKey.equals(venueKey),
        );
        if (venue == null) rethrow;
      }
    }
    // Never update an existing verified venue.
    final cache = ExternalVenueCache(
      queryKey: key,
      venueKey: venueKey,
      provider: resolved.provider,
      externalId: resolved.id,
      refreshedAt: now,
    );
    if (cached != null) {
      cache.id = cached.id;
      await ExternalVenueCache.db.updateRow(session, cache);
    } else {
      try {
        await ExternalVenueCache.db.insertRow(session, cache);
      } catch (_) {
        /* Concurrent insert. */
      }
    }
    return VenueResolutionResult(
      status: 'matched',
      venue: venue,
      source: resolved.provider,
    );
  }
}
