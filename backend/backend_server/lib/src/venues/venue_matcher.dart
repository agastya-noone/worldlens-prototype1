import '../generated/protocol.dart';

/// Shared normalized text and alias matcher used by [VenueEndpoint] so
/// canonical name and alias resolution behaves consistently without picking
/// arbitrary venues on ambiguous queries.
class BackendVenueMatch {
  const BackendVenueMatch({
    required this.venue,
    required this.matchedAlias,
    required this.score,
  });

  final Venue venue;
  final String matchedAlias;
  final double score;
}

class BackendVenueMatcher {
  const BackendVenueMatcher._();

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
    'institute',
    'engineering',
    'technology',
    'technological',
    'university',
    'school',
    'road',
    'main',
    'gate',
    'parking',
    'auditorium',
    'hyderabad',
    'telangana',
    'india',
  };

  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Resolves [query] against [venues] by canonical key, canonical name, or
  /// aliases. Returns `status`: `'matched'`, `'ambiguous'`, or `'notFound'`.
  static VenueResolutionResult resolve(
    String query,
    List<Venue> venues,
  ) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return VenueResolutionResult(
        status: 'notFound',
        message: 'Query is empty.',
      );
    }

    // 1. Exact canonical venueKey match takes precedence.
    for (final venue in venues) {
      if (venue.venueKey.toLowerCase() == trimmed.toLowerCase()) {
        return VenueResolutionResult(
          status: 'matched',
          venue: venue,
          matchedAlias: venue.venueKey,
        );
      }
    }

    final normalizedQuery = normalize(trimmed);
    if (normalizedQuery.length < 3) {
      return VenueResolutionResult(
        status: 'notFound',
        message: 'Query is too short to match a venue reliably.',
      );
    }

    final paddedQuery = ' $normalizedQuery ';
    final queryTokens =
        normalizedQuery.split(' ').where((t) => t.isNotEmpty).toSet();

    final candidates = <BackendVenueMatch>[];

    for (final venue in venues) {
      var bestScore = 0.0;
      String? bestAlias;
      final terms = <String>{venue.canonicalName, ...venue.aliases};

      for (final term in terms) {
        final normalizedTerm = normalize(term);
        if (normalizedTerm.isEmpty) continue;
        final score = _scoreTerm(
          normalizedTerm: normalizedTerm,
          paddedQuery: paddedQuery,
          queryTokens: queryTokens,
        );
        if (score > bestScore) {
          bestScore = score;
          bestAlias = term;
        }
      }

      if (bestAlias != null && bestScore >= 0.78) {
        candidates.add(
          BackendVenueMatch(
            venue: venue,
            matchedAlias: bestAlias,
            score: bestScore,
          ),
        );
      }
    }

    if (candidates.isEmpty) {
      return VenueResolutionResult(
        status: 'notFound',
        message: 'No matching venue found.',
      );
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));
    final top = candidates.first;

    if (candidates.length > 1 && (top.score - candidates[1].score) < 0.08) {
      return VenueResolutionResult(
        status: 'ambiguous',
        message: 'Query matches multiple venues equally; please be more specific.',
      );
    }

    return VenueResolutionResult(
      status: 'matched',
      venue: top.venue,
      matchedAlias: top.matchedAlias,
    );
  }

  static double _scoreTerm({
    required String normalizedTerm,
    required String paddedQuery,
    required Set<String> queryTokens,
  }) {
    final termTokens =
        normalizedTerm.split(' ').where((t) => t.isNotEmpty).toList();
    if (termTokens.isEmpty) return 0.0;

    final distinctive = termTokens
        .where(
          (t) => !_genericTokens.contains(t) && !RegExp(r'^\d+$').hasMatch(t),
        )
        .toList();
    if (distinctive.isEmpty) return 0.0;

    if (paddedQuery.contains(' $normalizedTerm ')) {
      if (termTokens.length >= 3) return 0.98;
      if (termTokens.length == 2) return 0.93;
      return 0.85;
    }

    if (termTokens.length == 1) return 0.0;

    var matchedAll = 0;
    var matchedDistinctive = 0;
    for (final token in termTokens) {
      if (queryTokens.contains(token)) {
        matchedAll++;
        if (!_genericTokens.contains(token) && !RegExp(r'^\d+$').hasMatch(token)) {
          matchedDistinctive++;
        }
      }
    }

    if (matchedDistinctive < distinctive.length) {
      if (distinctive.length < 3 ||
          matchedDistinctive / distinctive.length < 0.66) {
        return 0.0;
      }
    }

    final coverage = matchedAll / termTokens.length;
    if (coverage >= 0.75) {
      return (0.85 + (coverage - 0.75) * 0.28).clamp(0.0, 0.94);
    }
    return 0.0;
  }
}
