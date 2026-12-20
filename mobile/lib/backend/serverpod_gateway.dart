import 'package:backend_client/backend_client.dart' as api;

import '../camera/venue_signage_recognizer.dart';
import '../config/worldlens_config.dart';
import '../data/verified_venues.dart';
import '../models/community_review.dart';
import '../models/nearby_place.dart';
import '../models/venue_event.dart';
import '../models/venue_offer.dart';
import '../places/geo_math.dart';
import 'worldlens_backend_service.dart';

class ServerpodGateway extends UnconnectedBackendGateway
    implements UniversalOcrGateway {
  ServerpodGateway({String url = WorldLensConfig.serverpodApiUrl})
    : client = api.Client(url);
  final api.Client client;

  @override
  bool get isConnected => true;

  @override
  Future<void> warmup() async {}

  @override
  Future<SignageRecognitionResult?> resolveOcr(
    String text,
    double? lat,
    double? lng,
  ) async {
    final result = await client.venue.resolveFromOcr(
      text,
      latitude: lat,
      longitude: lng,
    );
    final v = result.venue;
    if (v == null || result.status != 'matched') return null;
    final source = result.source ?? 'backend_verified';
    final parts = v.venueKey.split(':');
    final record = VerifiedVenueRecord(
      id: v.venueKey,
      osmType: parts.length == 3 && parts.first == 'osm'
          ? parts[1]
          : 'external',
      osmId: parts.length == 3 ? int.tryParse(parts.last) ?? 0 : 0,
      officialName: v.canonicalName,
      category: v.category == 'education'
          ? NearbyPlaceCategory.education
          : NearbyPlaceCategory.other,
      rawCategoryLabel: v.category,
      latitude: v.latitude,
      longitude: v.longitude,
      geofenceRadiusMeters: 0,
      aliases: v.aliases,
      address: v.address,
      website: v.website,
      description: v.description,
      isVerified: v.isVerified,
      sourceAttribution: source == 'google_places'
          ? 'Google Maps'
          : source == 'osm'
          ? '© OpenStreetMap contributors'
          : 'WorldLens verified catalog',
    );
    final hasGps = lat != null && lng != null;
    return SignageRecognitionResult(
      venue: record,
      matchedAlias: result.matchedAlias ?? v.canonicalName,
      rawTextSnippet: text.length > 100 ? text.substring(0, 100) : text,
      confidence: 1,
      source: source,
      distanceMeters: hasGps
          ? GeoMath.distanceMeters(lat, lng, v.latitude, v.longitude)
          : null,
      bearingDegrees: hasGps
          ? GeoMath.bearingDegrees(lat, lng, v.latitude, v.longitude)
          : null,
    );
  }

  CommunityReview _review(api.VenueReview r) => CommunityReview(
    id: r.id,
    venueKey: r.venueKey,
    reviewerName: r.reviewerName,
    rating: r.rating,
    reviewText: r.reviewText,
    clientSubmissionId: r.clientSubmissionId,
    createdAt: r.createdAt,
  );

  CommunityReviewAggregate _aggregate(api.ReviewAggregate r) =>
      CommunityReviewAggregate(
        venueKey: r.venueKey,
        reviewCount: r.reviewCount,
        averageRating: r.averageRating,
        reviews: r.reviews.map(_review).toList(),
        reviewLabel: r.reviewLabel,
      );

  @override
  Future<RemoteVenueIntelligencePayload?> fetchIntelligence(
    String venueKeyOrAlias,
  ) async {
    final r = await client.venue.getIntelligence(venueKeyOrAlias);
    if (r.venue == null) return null;
    final key = r.venue!.venueKey;
    return RemoteVenueIntelligencePayload(
      venueKey: key,
      events: r.events
          .map(
            (e) => VenueEvent(
              id: e.identityKey ?? 'event:${e.id}',
              title: e.title,
              description: e.description,
              venueId: key,
              startTime: e.startAt,
              endTime: e.endAt,
              category: 'Event',
              dataSource: e.sourceType,
              sourceUrl: e.sourceUrl,
              registrationUrl: e.registrationUrl,
              isVerified: e.isVerified,
            ),
          )
          .toList(),
      offers: r.offers
          .map(
            (o) => VenueOffer(
              id: 'offer:${o.id}',
              title: o.title,
              description: o.description,
              venueId: key,
              validFrom: o.validFrom,
              validUntil: o.validUntil,
              dataSource: 'worldlens_community',
              terms: o.terms,
              redemptionUrl: o.redemptionUrl,
            ),
          )
          .toList(),
      reviewAggregate: CommunityReviewAggregate(
        venueKey: key,
        reviewCount: r.reviewCount,
        averageRating: r.averageRating,
        reviews: r.recentReviews.map(_review).toList(),
      ),
      googleRating: r.googleRating,
      googleReviewCount: r.googleReviewCount,
      sourcedReviews: (r.sourcedReviews ?? [])
          .where((e) => e.source == 'google_places')
          .map(
            (e) => ExternalReview(
              author: e.author,
              rating: e.rating,
              text: e.text,
              source: e.source,
              url: e.sourceUrl,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<CommunityReviewAggregate?> fetchReviews(
    String venueKey, {
    int limit = 20,
  }) async => _aggregate(await client.review.getReviews(venueKey, limit));

  @override
  Future<ReviewSubmitOutcome> submitReview({
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  }) async {
    final r = await client.review.submitReview(
      venueKey: venueKey,
      reviewerName: reviewerName,
      rating: rating,
      reviewText: reviewText,
      clientSubmissionId: clientSubmissionId,
    );
    return ReviewSubmitOutcome(
      review: _review(r.review),
      published: true,
      aggregate: _aggregate(r.aggregate),
    );
  }

  @override
  Future<LiveEventSyncOutcome> syncVenueEvents(String venueKey) async {
    final r = await client.eventSync.syncVenueEvents(venueKey);
    return LiveEventSyncOutcome(
      succeeded: r.status == 'ok' || r.status == 'empty',
      eventsAdded: r.eventsAdded,
      eventsUpdated: r.eventsUpdated,
      message: r.errorMessage,
    );
  }

  @override
  void dispose() {
    client.close();
  }
}
