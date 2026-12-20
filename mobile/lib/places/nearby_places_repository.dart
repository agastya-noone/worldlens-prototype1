import '../models/nearby_place.dart';

/// Structured failure categories for nearby-places discovery providers.
enum NearbyPlacesFailureType {
  networkUnavailable,
  timeout,
  rateLimited,
  serverError,
  malformedResponse,
}

/// Domain exception thrown by [NearbyPlacesRepository] implementations.
class NearbyPlacesException implements Exception {
  const NearbyPlacesException({
    required this.type,
    required this.message,
  });

  final NearbyPlacesFailureType type;
  final String message;

  @override
  String toString() => 'NearbyPlacesException($type): $message';
}

/// Immutable nearby-places response returned by [NearbyPlacesRepository].
class NearbyPlacesResult {
  const NearbyPlacesResult({
    required this.places,
    required this.fetchedAt,
    required this.radiusMeters,
    this.fromCache = false,
    this.attribution = 'Data © OpenStreetMap contributors',
  });

  final List<NearbyPlace> places;
  final DateTime fetchedAt;
  final int radiusMeters;
  final bool fromCache;
  final String attribution;
}

/// Provider-agnostic repository contract for retrieving real nearby places.
///
/// Initially implemented with OpenStreetMap Overpass API; designed to be
/// swapped seamlessly for a Serverpod backend endpoint later.
abstract class NearbyPlacesRepository {
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  });

  void clearCache();
}
