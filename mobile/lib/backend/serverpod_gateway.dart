import 'package:backend_client/backend_client.dart' as api;

import '../camera/venue_signage_recognizer.dart';
import '../config/worldlens_config.dart';
import '../data/verified_venues.dart';
import '../models/community_review.dart';
import '../models/nearby_place.dart';
import '../models/online_reviews.dart';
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
          .map((e) {
            final isDemo = e.sourceType == 'demo_preview' && !e.isVerified;
            var category = 'Event';
            var description = e.description;
            final catMatch = RegExp(r'^\[Category:\s*([^\]]+)\]\s*')
                .firstMatch(description);
            if (catMatch != null) {
              category = catMatch.group(1)!.trim();
              description = description.substring(catMatch.end).trim();
            }
            String? timeLabel;
            final timeMatch =
                RegExp(r'\s*Time:\s*([^.]+\bIST)\.?$').firstMatch(description);
            if (timeMatch != null) {
              timeLabel = timeMatch.group(1)!.trim();
              description = description.substring(0, timeMatch.start).trim();
            }
            return VenueEvent(
              id: e.identityKey ?? 'event:${e.id}',
              title: e.title,
              description: description,
              venueId: key,
              venueName: r.venue!.canonicalName,
              startTime: e.startAt,
              endTime: e.endAt,
              category: category,
              timeLabel: timeLabel,
              dataSource: isDemo
                  ? 'DEMO PREVIEW (Seeded Campus Event)'
                  : e.sourceType,
              sourceUrl: e.sourceUrl,
              registrationUrl: e.registrationUrl,
              isVerified: e.isVerified,
              isSampleData: isDemo,
            );
          })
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

  /// Calls the generated `client.venue.searchNearby` endpoint using the single
  /// shared Serverpod client and maps each [api.DiscoveredPlace] cleanly into
  /// a multi-provider [NearbyPlace] without fabricating OSM identifiers.
  Future<List<NearbyPlace>> searchNearby({
    required double latitude,
    required double longitude,
    required int radiusMeters,
    String? category,
  }) async {
    final items = await client.venue.searchNearby(
      latitude,
      longitude,
      radiusMeters,
      category: category,
    );
    return items
        .map(
          (p) => mapDiscoveredPlace(
            p,
            userLatitude: latitude,
            userLongitude: longitude,
          ),
        )
        .toList(growable: false);
  }

  /// Maps a generated [api.DiscoveredPlace] into [NearbyPlace] preserving exact
  /// provider identity (`google_places`, `osm`, or `worldlens_verified`).
  static NearbyPlace mapDiscoveredPlace(
    api.DiscoveredPlace p, {
    required double userLatitude,
    required double userLongitude,
  }) {
    final parts = p.id.split(':');
    final isOsmId = parts.length == 3 &&
        parts.first == 'osm' &&
        (parts[1] == 'node' || parts[1] == 'way' || parts[1] == 'relation');
    final parsedOsmId = isOsmId ? int.tryParse(parts[2]) : null;

    final String provider;
    final String osmType;
    final String providerPlaceId;
    final String attribution;

    if (p.source == 'google_places') {
      provider = 'google_places';
      osmType = 'google_places';
      providerPlaceId = p.id.startsWith('google_places:')
          ? p.id.substring('google_places:'.length)
          : p.id;
      attribution = 'Google Maps';
    } else if (isOsmId) {
      provider = 'osm';
      osmType = parts[1];
      providerPlaceId = p.id;
      attribution = p.isVerified
          ? 'OpenStreetMap · Verified venue record'
          : 'Data © OpenStreetMap contributors';
    } else {
      provider = p.source;
      osmType = p.source;
      providerPlaceId = p.id;
      attribution = p.isVerified
          ? 'Verified WorldLens campus record'
          : p.source;
    }

    return NearbyPlace(
      id: p.id,
      osmType: osmType,
      osmId: parsedOsmId,
      provider: provider,
      providerPlaceId: providerPlaceId,
      name: p.name,
      category: NearbyPlaceCategory.fromName(p.category),
      rawCategoryLabel: p.rawCategoryLabel,
      latitude: p.latitude,
      longitude: p.longitude,
      distanceMeters: GeoMath.distanceMeters(
        userLatitude,
        userLongitude,
        p.latitude,
        p.longitude,
      ),
      bearingDegrees: GeoMath.bearingDegrees(
        userLatitude,
        userLongitude,
        p.latitude,
        p.longitude,
      ),
      address: p.address,
      website: p.website,
      googleMapsUri: p.googleMapsUri,
      rating: p.rating,
      userRatingCount: p.userRatingCount,
      sourceAttribution: attribution,
      isVerified: p.isVerified,
    );
  }

  /// Calls the generated `client.venue.getOnlineReviews(placeId)` endpoint
  /// using the single shared Serverpod client and maps [api.OnlineReviewsResponse]
  /// into mobile models without storing external review text locally in Postgres.
  Future<OnlineGoogleReviewsResult> getOnlineReviews(
    String placeIdOrVenueKey,
  ) async {
    final response = await client.venue.getOnlineReviews(placeIdOrVenueKey);
    return mapOnlineReviewsResponse(response);
  }

  /// Maps a generated [api.OnlineReviewsResponse] and nested [api.OnlineReview]
  /// DTOs into [OnlineGoogleReviewsResult] / [OnlineGoogleReview].
  static OnlineGoogleReviewsResult mapOnlineReviewsResponse(
    api.OnlineReviewsResponse response,
  ) {
    final OnlineReviewsStatus status;
    switch (response.status) {
      case 'ok':
        status = OnlineReviewsStatus.loaded;
      case 'empty':
        status = OnlineReviewsStatus.empty;
      case 'notFound':
        status = OnlineReviewsStatus.notFound;
      case 'ambiguous':
        status = OnlineReviewsStatus.ambiguous;
      case 'unavailable':
        status = OnlineReviewsStatus.unavailable;
      default:
        status = OnlineReviewsStatus.error;
    }

    return OnlineGoogleReviewsResult(
      status: status,
      placeId: response.placeId,
      displayName: response.displayName,
      rating: response.rating,
      userRatingCount: response.userRatingCount,
      reviews: response.reviews
          .map(
            (r) => OnlineGoogleReview(
              authorName: r.authorName,
              authorPhotoUrl: r.authorPhotoUrl,
              authorUri: r.authorUri,
              rating: r.rating,
              text: r.text,
              relativePublishTime: r.relativePublishTime,
              publishTime: r.publishTime,
              googleMapsUri: r.googleMapsUri,
            ),
          )
          .toList(growable: false),
      googleMapsUri: response.googleMapsUri,
      attribution: response.attribution,
      errorMessage: response.errorMessage,
    );
  }

  @override
  void dispose() {
    client.close();
  }
}
