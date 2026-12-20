import 'package:material_ui/material_ui.dart';

import '../backend/worldlens_backend_service.dart';
import '../places/venue_intelligence_repository.dart';
import '../theme/worldlens_colors.dart';

class ExternalReviewsSection extends StatelessWidget {
  const ExternalReviewsSection({
    super.key,
    required this.snapshot,
    this.compact = false,
  });
  final VenueIntelligenceSnapshot? snapshot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final rating = snapshot?.googleRating;
    final reviews = snapshot?.sourcedReviews ?? const <ExternalReview>[];
    if (rating == null && reviews.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Google Maps · ${rating?.toStringAsFixed(1) ?? "—"}/5'
          '${snapshot?.googleReviewCount == null ? "" : " (${snapshot!.googleReviewCount} reviews)"}',
          style: const TextStyle(color: WorldLensColors.softText, fontSize: 12),
        ),
        for (final review in reviews.take(compact ? 1 : 5))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Google Places · ${review.author} · ${review.rating}/5\n${review.text}',
              maxLines: compact ? 2 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: const TextStyle(
                color: WorldLensColors.muted,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }
}
