import 'dart:async';
import 'dart:math' as math;

import '../data/verified_venues.dart';
import '../places/geo_math.dart';
import '../sensors/location_session_controller.dart';

/// Confirmed result produced solely by matching on-device OCR text against
/// verified venue names and aliases.
///
/// Visual identity and [confidence] depend strictly on OCR text evidence.
/// [distanceMeters] and [bearingDegrees] are optional supporting context
/// computed *after* the venue has already been identified, and are `null` when
/// GPS is unavailable.
class SignageRecognitionResult {
  const SignageRecognitionResult({
    required this.venue,
    required this.matchedAlias,
    required this.rawTextSnippet,
    required this.confidence,
    this.distanceMeters,
    this.bearingDegrees,
    this.source = 'local_verified',
  });

  final VerifiedVenueRecord venue;
  final String matchedAlias;
  final String rawTextSnippet;

  /// Pure visual/text match confidence in `[0.0, 1.0]`. Never altered by GPS.
  final double confidence;

  /// Optional supporting distance from the device's current GPS position.
  final double? distanceMeters;

  /// Optional supporting compass bearing from the device's current GPS position.
  final double? bearingDegrees;
  final String source;
}

/// Pure on-device venue signage matcher combining normalized alias matching,
/// OCR-error tolerance on distinctive tokens, generic-term filtering, and
/// ambiguity rejection.
///
/// GPS is NEVER used to reject, boost, or penalize a visual match.
class VenueSignageMatcher {
  const VenueSignageMatcher({
    this.venueCatalog = const VerifiedVenueCatalog(),
    this.minConfidence = 0.78,
    this.ambiguityMargin = 0.08,
  });

  final VerifiedVenueCatalog venueCatalog;

  /// Minimum pure-text confidence required to confirm a visual match.
  final double minConfidence;

  /// Minimum confidence lead required over a competing distinct venue.
  /// Prevents arbitrarily selecting between ambiguous results such as
  /// `"CBIT vs JNTUH Hackathon"`.
  final double ambiguityMargin;

  static const Set<String> _genericTokens = {
    'the',
    'of',
    'and',
    'at',
    'in',
    'on',
    'to',
    'for',
    'by',
    'with',
    'welcome',
    'affiliated',
    'approved',
    'autonomous',
    'college',
    'campus',
    'institute',
    'institution',
    'engineering',
    'technology',
    'technological',
    'university',
    'school',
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
    'coffee',
    'shop',
    'store',
    'mart',
    'hotel',
    'bank',
    'office',
    'center',
    'centre',
    'hyderabad',
    'telangana',
    'india',
  };

  /// Identifies a venue strictly from recognized OCR [text].
  ///
  /// When [location] is supplied and finite, computes supporting
  /// `distanceMeters` and `bearingDegrees` *after* selecting the venue.
  /// Returns `null` when text is empty, generic, below [minConfidence], or
  /// ambiguous across two distinct venues.
  SignageRecognitionResult? match({
    required String text,
    LocationSnapshot? location,
  }) {
    final normalizedText = VerifiedVenueCatalog.normalizeText(text);
    if (normalizedText.length < 3) return null;

    final paddedText = ' $normalizedText ';
    final textTokens = normalizedText
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();
    final textTokenSet = textTokens.toSet();
    final foldedText = _foldOcrConfusions(normalizedText);
    final paddedFoldedText = ' $foldedText ';
    final foldedTextTokenSet = foldedText
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toSet();

    final venueCandidates = <_VenueCandidateScore>[];

    for (final venue in venueCatalog.venues) {
      double bestScore = 0.0;
      String? bestAlias;

      final uniqueAliases = <String>{venue.officialName, ...venue.aliases};
      for (final alias in uniqueAliases) {
        final normalizedAlias = VerifiedVenueCatalog.normalizeText(alias);
        if (normalizedAlias.isEmpty) continue;

        final score = _scoreAlias(
          normalizedAlias: normalizedAlias,
          paddedText: paddedText,
          textTokenSet: textTokenSet,
          foldedText: paddedFoldedText,
          foldedTextTokenSet: foldedTextTokenSet,
        );

        if (score > bestScore) {
          bestScore = score;
          bestAlias = alias;
        }
      }

      if (bestAlias != null && bestScore >= minConfidence) {
        venueCandidates.add(
          _VenueCandidateScore(
            venue: venue,
            alias: bestAlias,
            score: bestScore,
          ),
        );
      }
    }

    if (venueCandidates.isEmpty) return null;

    venueCandidates.sort((a, b) => b.score.compareTo(a.score));
    final top = venueCandidates.first;

    // Reject ambiguous matches where a different venue is almost equally likely.
    if (venueCandidates.length > 1) {
      final runnerUp = venueCandidates[1];
      if ((top.score - runnerUp.score) < ambiguityMargin) {
        return null;
      }
    }

    // Compute optional GPS context strictly AFTER visual identity is fixed.
    double? distance;
    double? bearing;
    if (location != null &&
        location.latitude.isFinite &&
        location.longitude.isFinite &&
        location.latitude >= -90 &&
        location.latitude <= 90 &&
        location.longitude >= -180 &&
        location.longitude <= 180) {
      distance = GeoMath.distanceMeters(
        location.latitude,
        location.longitude,
        top.venue.latitude,
        top.venue.longitude,
      );
      bearing = GeoMath.bearingDegrees(
        location.latitude,
        location.longitude,
        top.venue.latitude,
        top.venue.longitude,
      );
    }

    final snippet = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return SignageRecognitionResult(
      venue: top.venue,
      matchedAlias: top.alias,
      rawTextSnippet: snippet.length > 100
          ? '${snippet.substring(0, 100)}…'
          : snippet,
      confidence: top.score.clamp(0.0, 1.0),
      distanceMeters: distance,
      bearingDegrees: bearing,
    );
  }

  double _scoreAlias({
    required String normalizedAlias,
    required String paddedText,
    required Set<String> textTokenSet,
    required String foldedText,
    required Set<String> foldedTextTokenSet,
  }) {
    final aliasTokens = normalizedAlias
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();
    if (aliasTokens.isEmpty) return 0.0;

    final distinctiveTokens = aliasTokens
        .where((t) => !_genericTokens.contains(t) && !_isPureDigits(t))
        .toList();
    if (distinctiveTokens.isEmpty) return 0.0;

    // 1. Exact word-bounded normalized phrase match.
    // Higher specificity for full institutional names so a real campus sign
    // that also says "Affiliated to JNTUH" unambiguously selects the campus.
    if (paddedText.contains(' $normalizedAlias ')) {
      if (aliasTokens.length >= 3) return 0.98;
      if (aliasTokens.length == 2) return 0.93;
      return 0.85; // Exact single-token acronym (e.g. CBIT, CMRTC, JNTUH).
    }

    // 2. OCR-confusion-folded phrase match (e.g. "CB1T" -> "cbit", "VJ1ET" -> "vjiet").
    final foldedAlias = _foldOcrConfusions(normalizedAlias);
    if (foldedAlias.length >= 4 && foldedText.contains(' $foldedAlias ')) {
      if (aliasTokens.length >= 3) return 0.94;
      if (aliasTokens.length == 2) return 0.89;
      return 0.81;
    }

    // 3. Token-by-token match with bounded edit-distance typo tolerance on
    // distinctive tokens only (length >= 5 -> dist <= 1, length >= 8 -> dist <= 2).
    if (aliasTokens.length == 1) {
      final target = aliasTokens.first;
      if (target.length < 5) return 0.0;
      final foldedTarget = _foldOcrConfusions(target);
      for (final token in foldedTextTokenSet) {
        if (_isFuzzyTokenMatch(foldedTarget, token)) {
          return 0.80;
        }
      }
      return 0.0;
    }

    var matchedAll = 0;
    var matchedDistinctive = 0;
    var usedFuzzy = false;

    for (final token in aliasTokens) {
      final isDistinctive =
          !_genericTokens.contains(token) && !_isPureDigits(token);

      if (textTokenSet.contains(token)) {
        matchedAll++;
        if (isDistinctive) matchedDistinctive++;
        continue;
      }

      final foldedToken = _foldOcrConfusions(token);
      if (foldedTextTokenSet.contains(foldedToken)) {
        matchedAll++;
        if (isDistinctive) matchedDistinctive++;
        usedFuzzy = true;
        continue;
      }

      if (isDistinctive && foldedToken.length >= 5) {
        final hasFuzzy = foldedTextTokenSet.any(
          (candidate) => _isFuzzyTokenMatch(foldedToken, candidate),
        );
        if (hasFuzzy) {
          matchedAll++;
          matchedDistinctive++;
          usedFuzzy = true;
        }
      }
    }

    if (matchedDistinctive < distinctiveTokens.length) {
      // Allow partial distinctive match only for long multi-word names where
      // most distinctive tokens (and >= 75% of all tokens) match.
      if (distinctiveTokens.length < 3 ||
          matchedDistinctive / distinctiveTokens.length < 0.66) {
        return 0.0;
      }
    }

    final coverage = matchedAll / aliasTokens.length;
    if (coverage >= 0.75) {
      final base = usedFuzzy ? 0.82 : 0.88;
      return (base + (coverage - 0.75) * 0.28).clamp(0.0, 0.94);
    }

    return 0.0;
  }

  static bool _isPureDigits(String token) => RegExp(r'^\d+$').hasMatch(token);

  /// Folds common Latin OCR glyph confusions for secondary alias comparison.
  static String _foldOcrConfusions(String input) {
    return input
        .replaceAll('rn', 'm')
        .replaceAll('|', 'i')
        .replaceAll('1', 'i')
        .replaceAll('l', 'i')
        .replaceAll('0', 'o')
        .replaceAll('5', 's')
        .replaceAll('8', 'b');
  }

  static bool _isFuzzyTokenMatch(String target, String candidate) {
    final maxDist = target.length >= 8 ? 2 : (target.length >= 5 ? 1 : 0);
    if (maxDist == 0) return false;
    if ((target.length - candidate.length).abs() > maxDist) return false;
    return _levenshtein(target, candidate) <= maxDist;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (i) => i);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }

    return prev[b.length];
  }
}

class _VenueCandidateScore {
  const _VenueCandidateScore({
    required this.venue,
    required this.alias,
    required this.score,
  });

  final VerifiedVenueRecord venue;
  final String alias;
  final double score;
}

/// Injectable on-device text recognition backend (implemented in production by
/// `MlKitTextRecognitionBackend`). Never uploads camera frames to any server.
abstract class TextRecognitionBackend {
  /// Whether a native on-device OCR engine is available in this runtime.
  bool get isAvailable;

  /// Runs on-device text extraction on a local image file path.
  Future<String?> recognizeTextFromFile(String filePath);

  void dispose();
}

/// Honest fallback backend when no native OCR engine is configured.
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

/// On-device signage scanner protecting against duplicate concurrent taps and
/// optional automated throttling.
///
/// Pass `bypassThrottle: true` for explicit manual `Scan Building` / `Rescan`
/// user actions so users can always rescan immediately while duplicate taps
/// during an active scan remain blocked.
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
  String? lastText;

  bool get isAvailable => backend.isAvailable;
  bool get isScanning => _isScanning;

  /// Evaluates whether an automated throttled scan is permitted right now.
  bool get canScanNow {
    if (!backend.isAvailable || _isScanning) return false;
    final last = _lastScanAt;
    if (last == null) return true;
    return _clock().difference(last) >= minInterval;
  }

  /// Processes a single local image frame.
  ///
  /// When [bypassThrottle] is `true`, skips the [minInterval] cooldown for
  /// deliberate user-triggered scans while still preventing concurrent scans.
  Future<SignageRecognitionResult?> scanFile({
    required String filePath,
    LocationSnapshot? location,
    bool bypassThrottle = false,
  }) async {
    if (!backend.isAvailable || _isScanning) return null;
    if (!bypassThrottle && !canScanNow) return null;

    _isScanning = true;
    lastText = null;
    _lastScanAt = _clock();
    try {
      final text = await backend.recognizeTextFromFile(filePath);
      lastText = text;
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
