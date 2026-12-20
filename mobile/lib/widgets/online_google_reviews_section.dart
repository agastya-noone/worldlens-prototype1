import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/online_reviews.dart';
import '../places/venue_action_launcher.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Displays live external **Online Reviews — Google** fetched on demand when
/// Venue Details opens (never during camera scans, never mixed with WorldLens
/// PostgreSQL community reviews).
class OnlineGoogleReviewsSection extends StatefulWidget {
  const OnlineGoogleReviewsSection({
    super.key,
    required this.placeIdOrVenueKey,
    this.loader,
    this.actionLauncher,
    this.fallbackGoogleMapsUri,
  });

  final String placeIdOrVenueKey;
  final OnlineReviewsLoader? loader;
  final VenueActionLauncher? actionLauncher;
  final String? fallbackGoogleMapsUri;

  /// Clears the in-memory session cache used across widget instances in tests.
  static void clearCacheForTesting() {
    _OnlineGoogleReviewsSectionState._sessionCache.clear();
  }

  @override
  State<OnlineGoogleReviewsSection> createState() =>
      _OnlineGoogleReviewsSectionState();
}

class _OnlineGoogleReviewsSectionState
    extends State<OnlineGoogleReviewsSection> {
  static final Map<String, OnlineGoogleReviewsResult> _sessionCache = {};

  OnlineGoogleReviewsResult? _result;
  bool _loading = false;
  String? _loadedKey;

  @override
  void initState() {
    super.initState();
    _fetchOnce();
  }

  @override
  void didUpdateWidget(covariant OnlineGoogleReviewsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placeIdOrVenueKey != widget.placeIdOrVenueKey) {
      _fetchOnce();
    }
  }

  Future<void> _fetchOnce({bool force = false}) async {
    final key = widget.placeIdOrVenueKey.trim();
    if (!force && _loadedKey == key) return;
    _loadedKey = key;

    final loader = widget.loader;
    if (loader == null) {
      setState(() {
        _loading = false;
        _result = OnlineGoogleReviewsResult(
          status: OnlineReviewsStatus.empty,
          googleMapsUri: widget.fallbackGoogleMapsUri,
        );
      });
      return;
    }

    if (!force) {
      final cached = _sessionCache[key];
      if (cached != null) {
        setState(() {
          _loading = false;
          _result = cached;
        });
        return;
      }
    }

    setState(() {
      _loading = true;
    });

    try {
      final response = await loader(key);
      if (!mounted || _loadedKey != key) return;
      if (response.status == OnlineReviewsStatus.loaded ||
          response.status == OnlineReviewsStatus.empty) {
        _sessionCache[key] = response;
      }
      setState(() {
        _loading = false;
        _result = response;
      });
    } catch (_) {
      if (!mounted || _loadedKey != key) return;
      setState(() {
        _loading = false;
        _result = const OnlineGoogleReviewsResult(
          status: OnlineReviewsStatus.error,
          errorMessage: 'Could not load online Google reviews right now.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final launcher =
        widget.actionLauncher ?? const UrlLauncherVenueActionLauncher();
    final res = _result;
    final mapsUri = res?.googleMapsUri ?? widget.fallbackGoogleMapsUri;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Online Reviews — Google',
                style: WorldLensTypography.display(
                  size: 18,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            if (mapsUri != null && mapsUri.isNotEmpty)
              TextButton.icon(
                onPressed: () => launcher.openWebsite(mapsUri),
                style: TextButton.styleFrom(
                  foregroundColor: WorldLensColors.limePulse,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(LucideIcons.externalLink, size: 13),
                label: Text(
                  'Google Maps',
                  style: WorldLensTypography.body(
                    size: 11,
                    weight: FontWeight.w600,
                    color: WorldLensColors.limePulse,
                  ),
                ),
              ),
          ],
        ),
        Text(
          'External reviews attributed to Google Maps · Not mixed with WorldLens community reviews.',
          style: WorldLensTypography.body(
            size: 11,
            color: WorldLensColors.muted,
          ),
        ),
        const SizedBox(height: 12),
        if (_loading)
          _buildSkeleton()
        else if (res == null ||
            res.status == OnlineReviewsStatus.empty ||
            res.status == OnlineReviewsStatus.notFound ||
            res.status == OnlineReviewsStatus.ambiguous)
          _buildEmptyCard()
        else if (res.status == OnlineReviewsStatus.error ||
            res.status == OnlineReviewsStatus.unavailable)
          _buildErrorCard(
            res.errorMessage ?? 'Could not load online Google reviews.',
          )
        else ...[
          if (res.rating != null) ...[
            _RatingSummaryCard(
              rating: res.rating!,
              count: res.userRatingCount,
              attribution: res.attribution,
            ),
            const SizedBox(height: 10),
          ],
          if (res.reviews.isEmpty)
            _buildEmptyCard()
          else
            for (final review in res.reviews) ...[
              _OnlineReviewCard(
                review: review,
                onOpenLink: (url) => launcher.openWebsite(url),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ],
    );
  }

  Widget _buildSkeleton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _skeletonBar(width: 120, height: 14),
          const SizedBox(height: 10),
          _skeletonBar(width: double.infinity, height: 12),
          const SizedBox(height: 6),
          _skeletonBar(width: 210, height: 12),
        ],
      ),
    );
  }

  Widget _skeletonBar({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: WorldLensColors.graphite,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Text(
        'No online reviews available for this place yet.',
        style: WorldLensTypography.body(
          size: 13,
          color: WorldLensColors.stone,
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: WorldLensColors.borderElevated),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: WorldLensTypography.body(
                size: 12,
                color: WorldLensColors.softText,
              ),
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: () => _fetchOnce(force: true),
            style: TextButton.styleFrom(
              foregroundColor: WorldLensColors.limePulse,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _RatingSummaryCard extends StatelessWidget {
  const _RatingSummaryCard({
    required this.rating,
    required this.count,
    required this.attribution,
  });

  final double rating;
  final int? count;
  final String attribution;

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor().clamp(0, 5);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Row(
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: WorldLensTypography.mono(
              size: 18,
              weight: FontWeight.w600,
              color: WorldLensColors.warmWhite,
            ),
          ),
          const SizedBox(width: 8),
          for (var i = 1; i <= 5; i++)
            Icon(
              LucideIcons.star,
              size: 14,
              color: i <= fullStars
                  ? WorldLensColors.limePulse
                  : WorldLensColors.muted,
              fill: i <= fullStars ? 1.0 : 0.0,
            ),
          const SizedBox(width: 8),
          if (count != null)
            Expanded(
              child: Text(
                '($count ratings · $attribution)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WorldLensTypography.body(
                  size: 12,
                  color: WorldLensColors.stone,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OnlineReviewCard extends StatelessWidget {
  const _OnlineReviewCard({
    required this.review,
    required this.onOpenLink,
  });

  final OnlineGoogleReview review;
  final ValueChanged<String> onOpenLink;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'G';
    return parts.first[0].toUpperCase();
  }

  String? _dateLabel() {
    if (review.relativePublishTime != null &&
        review.relativePublishTime!.trim().isNotEmpty) {
      return review.relativePublishTime!.trim();
    }
    final ts = review.publishTime;
    if (ts == null) return null;
    return '${ts.year}-${ts.month.toString().padLeft(2, '0')}-${ts.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _dateLabel();
    final photoUrl = review.authorPhotoUrl;
    final link = review.googleMapsUri ?? review.authorUri;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: WorldLensColors.graphite,
                child: photoUrl != null && photoUrl.startsWith('https://')
                    ? ClipOval(
                        child: Image.network(
                          photoUrl,
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Text(
                            _initials(review.authorName),
                            style: WorldLensTypography.mono(
                              size: 11,
                              color: WorldLensColors.warmWhite,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        _initials(review.authorName),
                        style: WorldLensTypography.mono(
                          size: 11,
                          color: WorldLensColors.warmWhite,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WorldLensTypography.display(
                        size: 13,
                        weight: FontWeight.w600,
                      ),
                    ),
                    if (dateText != null)
                      Text(
                        dateText,
                        style: WorldLensTypography.mono(
                          size: 10,
                          color: WorldLensColors.muted,
                        ),
                      ),
                  ],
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
                  const SizedBox(width: 3),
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
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.text,
              style: WorldLensTypography.body(
                size: 13,
                color: WorldLensColors.softText,
                height: 1.4,
              ),
            ),
          ],
          if (link != null && link.isNotEmpty) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => onOpenLink(link),
              behavior: HitTestBehavior.opaque,
              child: Text(
                'View on Google Maps',
                style: WorldLensTypography.mono(
                  size: 10,
                  weight: FontWeight.w600,
                  color: WorldLensColors.limePulse,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
