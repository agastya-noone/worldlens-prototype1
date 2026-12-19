import '../places/nearby_places_repository.dart';

/// Canonical backend-ready abstraction for nearby venue discovery.
///
/// Extends [NearbyPlacesRepository] so existing OSM Overpass providers and
/// future Serverpod PostgreSQL endpoints share one unified contract.
abstract class VenueRepository implements NearbyPlacesRepository {}
