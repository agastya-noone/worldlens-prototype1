import '../models/venue_offer.dart';

/// Result envelope for backend-supplied venue offers.
class OfferQueryResult {
  const OfferQueryResult({
    this.offers = const [],
    this.providerConnected = false,
  });

  final List<VenueOffer> offers;
  final bool providerConnected;
}

/// Backend boundary for retrieving verified venue offers (future Serverpod).
abstract class OfferRepository {
  Future<OfferQueryResult> fetchOffersForVenue(String venueId);

  Future<OfferQueryResult> fetchNearbyOffers({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  });
}

/// Honest unconnected default returning zero offers until a backend is wired.
class UnconnectedOfferRepository implements OfferRepository {
  const UnconnectedOfferRepository();

  @override
  Future<OfferQueryResult> fetchOffersForVenue(String venueId) async {
    return const OfferQueryResult(offers: [], providerConnected: false);
  }

  @override
  Future<OfferQueryResult> fetchNearbyOffers({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  }) async {
    return const OfferQueryResult(offers: [], providerConnected: false);
  }
}
