/// Explicit status for live external Google Places online review fetches.
enum OnlineReviewsStatus {
  loading,
  loaded,
  empty,
  notFound,
  ambiguous,
  unavailable,
  error,
}

/// External review returned live from Google Places API (New) Place Details.
/// Kept strictly separate from WorldLens PostgreSQL community reviews.
class OnlineGoogleReview {
  const OnlineGoogleReview({
    required this.authorName,
    required this.rating,
    required this.text,
    this.authorPhotoUrl,
    this.authorUri,
    this.relativePublishTime,
    this.publishTime,
    this.googleMapsUri,
  });

  final String authorName;
  final String? authorPhotoUrl;
  final String? authorUri;
  final int rating;
  final String text;
  final String? relativePublishTime;
  final DateTime? publishTime;
  final String? googleMapsUri;
}

/// Venue-level response returned for **Online Reviews — Google**.
class OnlineGoogleReviewsResult {
  const OnlineGoogleReviewsResult({
    required this.status,
    this.placeId,
    this.displayName,
    this.rating,
    this.userRatingCount,
    this.reviews = const [],
    this.googleMapsUri,
    this.attribution = 'Google Maps',
    this.errorMessage,
  });

  final OnlineReviewsStatus status;
  final String? placeId;
  final String? displayName;
  final double? rating;
  final int? userRatingCount;
  final List<OnlineGoogleReview> reviews;
  final String? googleMapsUri;
  final String attribution;
  final String? errorMessage;
}

/// Injectable loader calling `VenueEndpoint.getOnlineReviews(placeId)`.
typedef OnlineReviewsLoader = Future<OnlineGoogleReviewsResult> Function(
  String placeIdOrVenueKey,
);
