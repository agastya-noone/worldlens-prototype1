import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../backend/worldlens_backend_service.dart';
import '../models/community_review.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Displays **community reviews** (explicitly labeled as not institution-
/// verified), honest empty states, durable pending-sync items with same-ID
/// retry, and a compact submission composer.
class CommunityReviewsSection extends StatefulWidget {
  const CommunityReviewsSection({
    super.key,
    required this.venueKey,
    required this.backendService,
    this.initialAggregate,
  });

  final String venueKey;
  final WorldLensBackendService backendService;
  final CommunityReviewAggregate? initialAggregate;

  @override
  State<CommunityReviewsSection> createState() =>
      _CommunityReviewsSectionState();
}

class _CommunityReviewsSectionState extends State<CommunityReviewsSection> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _textController = TextEditingController();

  CommunityReviewAggregate? _aggregate;
  List<CommunityReview> _pending = const [];
  int _selectedRating = 0;
  bool _submitting = false;
  String? _statusMessage;
  bool _statusIsPending = false;
  String? _draftSubmissionId;
  bool _showComposer = false;

  @override
  void initState() {
    super.initState();
    _aggregate = widget.initialAggregate;
    _loadPending();
  }

  @override
  void didUpdateWidget(covariant CommunityReviewsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialAggregate != oldWidget.initialAggregate &&
        widget.initialAggregate != null) {
      _aggregate = widget.initialAggregate;
    }
    if (widget.venueKey != oldWidget.venueKey) {
      _draftSubmissionId = null;
      _loadPending();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadPending() async {
    final items = await widget.backendService.pendingQueue.forVenue(
      widget.venueKey,
    );
    if (!mounted) return;
    setState(() => _pending = items);
  }

  Future<void> _handleSubmit() async {
    final name = _nameController.text.trim();
    final text = _textController.text.trim();
    if (name.isEmpty || text.isEmpty || _selectedRating < 1 || _submitting) {
      setState(() {
        _statusMessage = 'Enter your name, pick 1–5 stars, and write a review.';
        _statusIsPending = false;
      });
      return;
    }

    // Reuse the same draft submission ID if retrying an unconfirmed write.
    final submissionId =
        _draftSubmissionId ?? widget.backendService.generateClientSubmissionId();
    _draftSubmissionId = submissionId;

    setState(() {
      _submitting = true;
      _statusMessage = null;
      _statusIsPending = false;
    });

    final outcome = await widget.backendService.submitReview(
      venueKey: widget.venueKey,
      reviewerName: name,
      rating: _selectedRating,
      reviewText: text,
      clientSubmissionId: submissionId,
    );

    if (!mounted) return;
    final pending = await widget.backendService.pendingQueue.forVenue(
      widget.venueKey,
    );
    if (!mounted) return;

    setState(() {
      _submitting = false;
      _pending = pending;
      if (outcome.published) {
        _aggregate = outcome.aggregate ?? _aggregate;
        _draftSubmissionId = null;
        _nameController.clear();
        _textController.clear();
        _selectedRating = 0;
        _showComposer = false;
        _statusMessage = 'Review published to WorldLens community.';
        _statusIsPending = false;
      } else {
        _statusMessage = ReviewSubmitOutcome.pendingSyncLabel;
        _statusIsPending = true;
      }
    });
  }

  Future<void> _handleRetryPending(CommunityReview pendingReview) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _statusMessage = null;
      _statusIsPending = false;
    });

    final outcome = await widget.backendService.retryPendingReview(
      pendingReview,
    );

    if (!mounted) return;
    final pending = await widget.backendService.pendingQueue.forVenue(
      widget.venueKey,
    );
    if (!mounted) return;

    setState(() {
      _submitting = false;
      _pending = pending;
      if (outcome.published) {
        _aggregate = outcome.aggregate ?? _aggregate;
        _statusMessage = 'Pending review synced and published.';
        _statusIsPending = false;
      } else {
        _statusMessage = ReviewSubmitOutcome.pendingSyncLabel;
        _statusIsPending = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final publishedReviews = _aggregate?.reviews ?? const <CommunityReview>[];
    final reviewCount = _aggregate?.reviewCount ?? 0;
    final averageRating = _aggregate?.averageRating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'WorldLens Community Reviews',
                style: WorldLensTypography.display(
                  size: 18,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _showComposer = !_showComposer),
              icon: Icon(
                _showComposer ? LucideIcons.x : LucideIcons.penLine,
                size: 14,
                color: WorldLensColors.limePulse,
              ),
              label: Text(
                _showComposer ? 'Close' : 'Write review',
                style: WorldLensTypography.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: WorldLensColors.limePulse,
                ),
              ),
            ),
          ],
        ),
        Text(
          CommunityReviewAggregate.defaultLabel,
          style: WorldLensTypography.body(
            size: 11,
            color: WorldLensColors.muted,
          ),
        ),
        const SizedBox(height: 12),

        // Exact average rating only when actual published reviews exist.
        if (reviewCount > 0 && averageRating != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: WorldLensColors.charcoal,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WorldLensColors.borderDefault),
            ),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.star,
                  size: 18,
                  color: WorldLensColors.limePulse,
                  fill: 1.0,
                ),
                const SizedBox(width: 8),
                Text(
                  '${averageRating.toStringAsFixed(1)} / 5',
                  style: WorldLensTypography.mono(
                    size: 15,
                    weight: FontWeight.w600,
                    color: WorldLensColors.warmWhite,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '($reviewCount review${reviewCount == 1 ? '' : 's'})',
                  style: WorldLensTypography.body(
                    size: 12,
                    color: WorldLensColors.stone,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        if (_statusMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _statusIsPending
                  ? WorldLensColors.graphite
                  : WorldLensColors.limeDim,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _statusIsPending
                    ? WorldLensColors.borderElevated
                    : WorldLensColors.limePulse.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              _statusMessage!,
              style: WorldLensTypography.body(
                size: 12,
                weight: FontWeight.w500,
                color: _statusIsPending
                    ? WorldLensColors.softText
                    : WorldLensColors.limePulse,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],

        if (_showComposer) ...[
          _buildComposer(),
          const SizedBox(height: 12),
        ],

        for (final pending in _pending) ...[
          _ReviewCard(
            review: pending,
            onRetry: _submitting ? null : () => _handleRetryPending(pending),
          ),
          const SizedBox(height: 10),
        ],

        for (final review in publishedReviews) ...[
          _ReviewCard(review: review),
          const SizedBox(height: 10),
        ],

        if (publishedReviews.isEmpty && _pending.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: WorldLensColors.charcoal,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: WorldLensColors.borderDefault),
            ),
            child: Text(
              'No community reviews yet',
              style: WorldLensTypography.body(
                size: 13,
                color: WorldLensColors.stone,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameController,
            maxLength: 60,
            style: WorldLensTypography.body(
              size: 14,
              color: WorldLensColors.warmWhite,
            ),
            decoration: const InputDecoration(
              hintText: 'Display name',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Rating:',
                style: WorldLensTypography.body(
                  size: 12,
                  color: WorldLensColors.stone,
                ),
              ),
              const SizedBox(width: 8),
              for (var star = 1; star <= 5; star++)
                IconButton(
                  onPressed: () => setState(() => _selectedRating = star),
                  tooltip: '$star star${star == 1 ? '' : 's'}',
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: Icon(
                    LucideIcons.star,
                    size: 18,
                    color: star <= _selectedRating
                        ? WorldLensColors.limePulse
                        : WorldLensColors.muted,
                    fill: star <= _selectedRating ? 1.0 : 0.0,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _textController,
            maxLines: 3,
            maxLength: 500,
            style: WorldLensTypography.body(
              size: 14,
              color: WorldLensColors.warmWhite,
            ),
            decoration: const InputDecoration(
              hintText: 'Share a short community note...',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitting ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: WorldLensColors.limePulse,
                foregroundColor: WorldLensColors.obsidian,
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: WorldLensColors.obsidian,
                      ),
                    )
                  : const Text('Submit review'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    this.onRetry,
  });

  final CommunityReview review;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: review.isPendingSync
              ? WorldLensColors.borderElevated
              : WorldLensColors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.display(
                    size: 14,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.star,
                    size: 12,
                    color: WorldLensColors.limePulse,
                    fill: 1.0,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${review.rating}/5',
                    style: WorldLensTypography.mono(
                      size: 11,
                      color: WorldLensColors.warmWhite,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (review.isPendingSync) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    ReviewSubmitOutcome.pendingSyncLabel,
                    style: WorldLensTypography.mono(
                      size: 10,
                      color: WorldLensColors.stone,
                    ),
                  ),
                ),
                if (onRetry != null)
                  TextButton(
                    onPressed: onRetry,
                    style: TextButton.styleFrom(
                      foregroundColor: WorldLensColors.limePulse,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Retry'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Text(
            review.reviewText,
            style: WorldLensTypography.body(
              size: 13,
              color: WorldLensColors.softText,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
