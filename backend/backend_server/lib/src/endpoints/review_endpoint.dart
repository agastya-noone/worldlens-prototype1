import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Public endpoint for submitting and reading **community reviews**.
///
/// Reviews are explicitly labeled as community reviews (not institution-
/// verified ratings). Idempotent writes are enforced via the unique
/// `clientSubmissionId` index so retries never create duplicate records.
class ReviewEndpoint extends Endpoint {
  static const String communityReviewLabel =
      'Community reviews — not institution-verified';
  static const int maxReviewerNameLength = 60;
  static const int maxReviewTextLength = 500;
  static const int maxClientSubmissionIdLength = 128;
  static const int maxReviewFetchLimit = 50;

  /// Persists a validated community review idempotently using
  /// [clientSubmissionId] and returns the persisted row + updated aggregate.
  Future<ReviewSubmissionResult> submitReview(
    Session session, {
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  }) async {
    final trimmedKey = venueKey.trim();
    final trimmedName = reviewerName.trim();
    final trimmedText = reviewText.trim();
    final trimmedSubmissionId = clientSubmissionId.trim();

    if (trimmedKey.isEmpty) {
      throw ArgumentError('Venue key is required.');
    }
    if (trimmedName.isEmpty || trimmedName.length > maxReviewerNameLength) {
      throw ArgumentError(
        'Reviewer name must be between 1 and $maxReviewerNameLength characters.',
      );
    }
    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating must be an integer between 1 and 5.');
    }
    if (trimmedText.isEmpty || trimmedText.length > maxReviewTextLength) {
      throw ArgumentError(
        'Review text must be between 1 and $maxReviewTextLength characters.',
      );
    }
    if (trimmedSubmissionId.isEmpty ||
        trimmedSubmissionId.length > maxClientSubmissionIdLength) {
      throw ArgumentError(
        'Client submission ID must be between 1 and $maxClientSubmissionIdLength characters.',
      );
    }

    final venue = await Venue.db.findFirstRow(
      session,
      where: (t) => t.venueKey.equals(trimmedKey),
    );
    if (venue == null) {
      throw StateError('Venue not found for review submission.');
    }

    // Fast path idempotency check for retried submissions.
    final existing = await VenueReview.db.findFirstRow(
      session,
      where: (t) => t.clientSubmissionId.equals(trimmedSubmissionId),
    );
    if (existing != null) {
      final aggregate = await _buildAggregate(
        session,
        venueKey: existing.venueKey,
        limit: 20,
      );
      return ReviewSubmissionResult(
        review: existing,
        aggregate: aggregate,
        wasDuplicate: true,
      );
    }

    final row = VenueReview(
      venueKey: venue.venueKey,
      reviewerName: trimmedName,
      rating: rating,
      reviewText: trimmedText,
      clientSubmissionId: trimmedSubmissionId,
      createdAt: DateTime.now().toUtc(),
    );

    VenueReview persisted;
    var wasDuplicate = false;
    try {
      persisted = await VenueReview.db.insertRow(session, row);
    } on Exception {
      // Handle concurrent duplicate retries hitting the unique index cleanly
      // without leaking internal PostgreSQL error messages.
      final retryExisting = await VenueReview.db.findFirstRow(
        session,
        where: (t) => t.clientSubmissionId.equals(trimmedSubmissionId),
      );
      if (retryExisting == null) {
        throw StateError('Could not save review right now. Please retry.');
      }
      persisted = retryExisting;
      wasDuplicate = true;
    }

    final aggregate = await _buildAggregate(
      session,
      venueKey: persisted.venueKey,
      limit: 20,
    );

    return ReviewSubmissionResult(
      review: persisted,
      aggregate: aggregate,
      wasDuplicate: wasDuplicate,
    );
  }

  /// Returns bounded recent community reviews and exact rating aggregate.
  /// `averageRating` is `null` when zero reviews exist.
  Future<ReviewAggregate> getReviews(
    Session session,
    String venueKey,
    int limit,
  ) async {
    final trimmedKey = venueKey.trim();
    if (trimmedKey.isEmpty) {
      throw ArgumentError('Venue key is required.');
    }
    final safeLimit = limit.clamp(1, maxReviewFetchLimit);
    return _buildAggregate(session, venueKey: trimmedKey, limit: safeLimit);
  }

  Future<ReviewAggregate> _buildAggregate(
    Session session, {
    required String venueKey,
    required int limit,
  }) async {
    final allReviews = await VenueReview.db.find(
      session,
      where: (t) => t.venueKey.equals(venueKey),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );

    final count = allReviews.length;
    final double? average = count == 0
        ? null
        : allReviews.fold<int>(0, (sum, r) => sum + r.rating) / count;

    return ReviewAggregate(
      venueKey: venueKey,
      reviewCount: count,
      averageRating: average,
      reviews: allReviews.take(limit).toList(growable: false),
      reviewLabel: communityReviewLabel,
    );
  }
}
