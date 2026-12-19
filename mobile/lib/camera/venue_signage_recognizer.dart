import 'dart:async';

import '../data/verified_venues.dart';
import '../sensors/location_session_controller.dart';
import 'current_venue_resolver.dart';
import 'geo_math.dart';

/// Confirmed result produced by matching on-device recognized signage text
/// against known venue aliases and cross-checking GPS proximity.
class SignageRecognitionResult {
  const SignageRecognitionResult({
    required this.venue,
    required this.matchedAlias,
    required this.rawTextSnippet,
    required this.textScore,
    required this.gpsScore,
    required this.confidence,
    required this.distanceMeters,
  });

  final VerifiedVenueRecord venue;
  final String matchedAlias;
  final String rawTextSnippet;
  final double textScore;
  final double gpsScore;
  final double confidence;
  final double distanceMeters;

  CurrentVenueMatch toVenueMatch(double accuracyMeters) => CurrentVenueMatch(
        venue: venue,
        distanceMeters: distanceMeters,
        accuracyMeters: accuracyMeters,
        confidence: confidence,
        method: VenueMatchMethod.visualSignageAndGps,
      );
}

/// Pure on-device venue signage matcher combining normalized alias matching
/// with GPS proximity cross-checking.
///
/// Designed to avoid false positives from unrelated street signage (e.g. "EXIT",
/// "PARKING", "CAFE", "ROAD") by requiring either an exact full alias match or
/// high-specificity multi-token agreement plus valid GPS proximity.
class VenueSignageMatcher {
  const VenueSignageMatcher({
    this.venueCatalog = const VerifiedVenueCatalog(),
    this.minConfidence = 0.72,
    this.maxGpsDistanceMeters = 400.0,
    this.maxAcceptableAccuracyMeters = 120.0,
  });

  final VerifiedVenueCatalog venueCatalog;
  final double minConfidence;
  final double maxGpsDistanceMeters;
  final double maxAcceptableAccuracyMeters;

  static const Set<String> _genericTokens = {
    'the',
    'of',
    'and',
    'at',
    'in',
    'on',
    'to',
    'for',
    'college',
    'campus',
    'road',
    'main',
    'gate',
    'block',
    'building',
    'hall',
    'room',
    'auditorium',
    'entrance',
    'exit',
    'parking',
    'cafe',
    'shop',
    'store',
    'mart',
    'hotel',
    'bank',
    'school',
    'university',
    'hyderabad',
    'telangana',
    'india',
  };

  /// Attempts to confirm a venue from recognized [text] and current GPS [location].
  /// Returns `null` when evidence is insufficient.
  SignageRecognitionResult? match({
    required String text,
    required LocationSnapshot? location,
  }) {
    if (location == null) return null;
    if (!location.accuracyMeters.isFinite ||
        location.accuracyMeters < 0 ||
        location.accuracyMeters > maxAcceptableAccuracyMeters) {
      return null;
    }

    final normalizedText = VerifiedVenueCatalog.normalizeText(text);
    if (normalizedText.length < 4) return null;

    final paddedText = ' $normalizedText ';
    final textTokens = normalizedText.split(' ').where((t) => t.isNotEmpty).toSet();

    SignageRecognitionResult? best;

    for (final venue in venueCatalog.venues) {
      final distance = GeoMath.distanceMeters(
        location.latitude,
        location.longitude,
        venue.latitude,
        venue.longitude,
      );

      // Cross-check GPS proximity so stray signage far away is never confirmed.
      if (distance > maxGpsDistanceMeters) continue;

      final gpsScore = _scoreGps(distance, location.accuracyMeters);
      if (gpsScore <= 0) continue;

      final candidates = [venue.officialName, ...venue.aliases];
      for (final alias in candidates) {
        final normalizedAlias = VerifiedVenueCatalog.normalizeText(alias);
        if (normalizedAlias.isEmpty) continue;

        final textScore = _scoreAliasMatch(
          normalizedAlias: normalizedAlias,
          paddedText: paddedText,
          textTokens: textTokens,
        );
        if (textScore <= 0) continue;

        final confidence =
            (textScore * 0.72 + gpsScore * 0.28).clamp(0.0, 1.0);
        if (confidence < minConfidence) continue;

        if (best == null || confidence > best.confidence) {
          final snippet = text.trim();
          best = SignageRecognitionResult(
            venue: venue,
            matchedAlias: alias,
            rawTextSnippet:
                snippet.length > 80 ? snippet.substring(0, 80) : snippet,
            textScore: textScore,
            gpsScore: gpsScore,
            confidence: confidence,
            distanceMeters: distance,
          );
        }
      }
    }

    return best;
  }

  double _scoreAliasMatch({
    required String normalizedAlias,
    required String paddedText,
    required Set<String> textTokens,
  }) {
    // Exact word-bounded phrase match (e.g. "cmrtc" or "cmr technical campus").
    if (paddedText.contains(' $normalizedAlias ')) {
      return normalizedAlias.split(' ').length >= 2 ? 0.98 : 0.90;
    }

    final aliasTokens =
        normalizedAlias.split(' ').where((t) => t.isNotEmpty).toList();
    if (aliasTokens.length < 2) {
      return 0.0;
    }

    final distinctiveAliasTokens =
        aliasTokens.where((t) => !_genericTokens.contains(t)).toSet();
    if (distinctiveAliasTokens.isEmpty) {
      return 0.0;
    }

    var matchedAll = 0;
    var matchedDistinctive = 0;
    for (final token in aliasTokens) {
      if (textTokens.contains(token)) {
        matchedAll++;
        if (distinctiveAliasTokens.contains(token)) {
          matchedDistinctive++;
        }
      }
    }

    // Must match at least one distinctive non-generic token (e.g. "cmr" or
    // "technical") and a strong majority of total alias tokens to avoid false
    // positives from unrelated signs like "MAIN GATE" or "COLLEGE PARKING".
    if (matchedDistinctive == 0) return 0.0;
    final coverage = matchedAll / aliasTokens.length;
    final distinctiveCoverage =
        matchedDistinctive / distinctiveAliasTokens.length;

    if (coverage >= 0.75 && distinctiveCoverage >= 0.6) {
      return (0.65 + coverage * 0.25).clamp(0.0, 0.90);
    }

    return 0.0;
  }

  double _scoreGps(double distanceMeters, double accuracyMeters) {
    if (distanceMeters > maxGpsDistanceMeters) return 0.0;
    final distScore =
        1.0 - (distanceMeters / maxGpsDistanceMeters).clamp(0.0, 1.0) * 0.55;
    final accPenalty =
        ((accuracyMeters - 15.0) / (maxAcceptableAccuracyMeters - 15.0))
            .clamp(0.0, 1.0) *
            0.35;
    return (distScore - accPenalty).clamp(0.0, 1.0);
  }
}

/// Injectable on-device text recognition backend (e.g. backed by ML Kit
/// Text Recognition on Android). Never uploads camera frames to any server.
abstract class TextRecognitionBackend {
  /// Whether a native on-device OCR engine is available in this runtime.
  bool get isAvailable;

  /// Runs on-device text extraction on a local image file path.
  Future<String?> recognizeTextFromFile(String filePath);

  void dispose();
}

/// Honest default backend when native ML Kit OCR plugin is not attached.
/// Never fabricates recognition results.
class UnconfiguredTextRecognitionBackend implements TextRecognitionBackend {
  const UnconfiguredTextRecognitionBackend();

  @override
  bool get isAvailable => false;

  @override
  Future<String?> recognizeTextFromFile(String filePath) async => null;

  @override
  void dispose() {}
}

/// Throttled on-device signage scanner that processes snapshots at most once
/// per [minInterval] and cross-checks matches against live GPS proximity.
class ThrottledSignageScanner {
  ThrottledSignageScanner({
    this.backend = const UnconfiguredTextRecognitionBackend(),
    this.matcher = const VenueSignageMatcher(),
    this.minInterval = const Duration(milliseconds: 2500),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final TextRecognitionBackend backend;
  final VenueSignageMatcher matcher;
  final Duration minInterval;
  final DateTime Function() _clock;

  DateTime? _lastScanAt;
  bool _isScanning = false;

  bool get isAvailable => backend.isAvailable;

  /// Evaluates whether a new throttled scan is permitted right now.
  bool get canScanNow {
    if (!backend.isAvailable || _isScanning) return false;
    final last = _lastScanAt;
    if (last == null) return true;
    return _clock().difference(last) >= minInterval;
  }

  /// Processes a single local image frame if allowed by the throttle window.
  Future<SignageRecognitionResult?> scanFile({
    required String filePath,
    required LocationSnapshot? location,
  }) async {
    if (!canScanNow) return null;
    _isScanning = true;
    _lastScanAt = _clock();
    try {
      final text = await backend.recognizeTextFromFile(filePath);
      if (text == null || text.trim().isEmpty) return null;
      return matcher.match(text: text, location: location);
    } catch (_) {
      return null;
    } finally {
      _isScanning = false;
    }
  }

  void dispose() {
    backend.dispose();
  }
}
