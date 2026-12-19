/// Community review domain model returned by or queued for Serverpod.
///
/// Always labeled as community-submitted content — never presented as an
/// institution-verified rating.
class CommunityReview {
  const CommunityReview({
    this.id,
    required this.venueKey,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.clientSubmissionId,
    required this.createdAt,
    this.isPendingSync = false,
  });

  final int? id;
  final String venueKey;
  final String reviewerName;
  final int rating;
  final String reviewText;
  final String clientSubmissionId;
  final DateTime createdAt;
  final bool isPendingSync;

  CommunityReview copyWith({
    int? id,
    bool? isPendingSync,
  }) {
    return CommunityReview(
      id: id ?? this.id,
      venueKey: venueKey,
      reviewerName: reviewerName,
      rating: rating,
      reviewText: reviewText,
      clientSubmissionId: clientSubmissionId,
      createdAt: createdAt,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'venueKey': venueKey,
        'reviewerName': reviewerName,
        'rating': rating,
        'reviewText': reviewText,
        'clientSubmissionId': clientSubmissionId,
        'createdAt': createdAt.toIso8601String(),
        'isPendingSync': isPendingSync,
      };

  static CommunityReview? fromJson(Map<String, dynamic> json) {
    final venueKey = json['venueKey'];
    final reviewerName = json['reviewerName'];
    final rating = json['rating'];
    final reviewText = json['reviewText'];
    final clientSubmissionId = json['clientSubmissionId'];
    final createdAtRaw = json['createdAt'];

    if (venueKey is! String ||
        reviewerName is! String ||
        rating is! int ||
        reviewText is! String ||
        clientSubmissionId is! String ||
        createdAtRaw is! String) {
      return null;
    }
    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) return null;

    return CommunityReview(
      id: json['id'] as int?,
      venueKey: venueKey,
      reviewerName: reviewerName,
      rating: rating,
      reviewText: reviewText,
      clientSubmissionId: clientSubmissionId,
      createdAt: createdAt,
      isPendingSync: (json['isPendingSync'] as bool?) ?? false,
    );
  }
}

/// Community rating summary computed strictly from persisted server reviews.
/// [averageRating] is `null` when zero published reviews exist.
class CommunityReviewAggregate {
  const CommunityReviewAggregate({
    required this.venueKey,
    this.reviewCount = 0,
    this.averageRating,
    this.reviews = const [],
    this.reviewLabel = defaultLabel,
  });

  static const String defaultLabel =
      'Community reviews — not institution-verified';

  final String venueKey;
  final int reviewCount;
  final double? averageRating;
  final List<CommunityReview> reviews;
  final String reviewLabel;
}
