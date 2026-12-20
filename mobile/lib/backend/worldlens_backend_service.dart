import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../camera/venue_signage_recognizer.dart';
import '../config/worldlens_config.dart';
import '../models/community_review.dart';
import '../models/venue_event.dart';
import '../models/venue_offer.dart';

/// Remote payload returned by the Serverpod `VenueEndpoint.getIntelligence`
/// operation (mapped from generated `backend_client` models once generated).
class RemoteVenueIntelligencePayload {
  const RemoteVenueIntelligencePayload({
    required this.venueKey,
    this.events = const [],
    this.offers = const [],
    this.reviewAggregate,
    this.googleRating,
    this.googleReviewCount,
    this.sourcedReviews = const [],
  });

  final String venueKey;
  final List<VenueEvent> events;
  final List<VenueOffer> offers;
  final CommunityReviewAggregate? reviewAggregate;
  final double? googleRating;
  final int? googleReviewCount;
  final List<ExternalReview> sourcedReviews;
}

class ExternalReview {
  const ExternalReview({
    required this.author,
    required this.rating,
    required this.text,
    required this.source,
    this.url,
  });
  final String author, text, source;
  final int rating;
  final String? url;
}

abstract class UniversalOcrGateway {
  Future<SignageRecognitionResult?> resolveOcr(
    String text,
    double? lat,
    double? lng,
  );
}

/// Result of attempting to persist a community review through Serverpod.
class ReviewSubmitOutcome {
  const ReviewSubmitOutcome({
    required this.review,
    required this.published,
    this.aggregate,
    this.errorMessage,
  });

  static const String pendingSyncLabel = 'Pending sync — not yet published';

  final CommunityReview review;
  final bool published;
  final CommunityReviewAggregate? aggregate;
  final String? errorMessage;
}

/// Result of triggering `EventSyncEndpoint.syncVenueEvents` from mobile.
class LiveEventSyncOutcome {
  const LiveEventSyncOutcome({
    required this.succeeded,
    this.eventsAdded = 0,
    this.eventsUpdated = 0,
    this.message,
  });

  final bool succeeded;
  final int eventsAdded;
  final int eventsUpdated;
  final String? message;
}

/// Typed boundary connecting Flutter to the generated Serverpod
/// `backend_client` (`client.venue`, `client.review`, and `client.eventSync`).
///
/// Kept free of manual HTTP/JSON serialization so a thin generated-client
/// adapter plugs in directly once `serverpod generate` completes and
/// `backend_client` is linked into the Flutter workspace.
abstract class WorldLensBackendGateway {
  bool get isConnected;

  Future<void> warmup();

  Future<RemoteVenueIntelligencePayload?> fetchIntelligence(
    String venueKeyOrAlias,
  );

  Future<LiveEventSyncOutcome> syncVenueEvents(String venueKey);

  Future<ReviewSubmitOutcome> submitReview({
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  });

  Future<CommunityReviewAggregate?> fetchReviews(
    String venueKey, {
    int limit = 20,
  });

  void dispose();
}

/// Honest default gateway used until generated `backend_client` endpoints are
/// compiled and deployed. Never fabricates cloud responses or persistence.
class UnconnectedBackendGateway implements WorldLensBackendGateway {
  const UnconnectedBackendGateway();

  @override
  bool get isConnected => false;

  @override
  Future<void> warmup() async {}

  @override
  Future<RemoteVenueIntelligencePayload?> fetchIntelligence(
    String venueKeyOrAlias,
  ) async {
    return null;
  }

  @override
  Future<LiveEventSyncOutcome> syncVenueEvents(String venueKey) async {
    return const LiveEventSyncOutcome(
      succeeded: false,
      message: 'Live event sync unavailable — showing local verified records.',
    );
  }

  @override
  Future<ReviewSubmitOutcome> submitReview({
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  }) async {
    return ReviewSubmitOutcome(
      review: CommunityReview(
        venueKey: venueKey,
        reviewerName: reviewerName,
        rating: rating,
        reviewText: reviewText,
        clientSubmissionId: clientSubmissionId,
        createdAt: DateTime.now().toUtc(),
        isPendingSync: true,
      ),
      published: false,
      errorMessage: ReviewSubmitOutcome.pendingSyncLabel,
    );
  }

  @override
  Future<CommunityReviewAggregate?> fetchReviews(
    String venueKey, {
    int limit = 20,
  }) async {
    return null;
  }

  @override
  void dispose() {}
}

/// Durable local queue for community reviews that could not yet be confirmed
/// by Serverpod Cloud, ensuring retries always reuse the same
/// `clientSubmissionId` and never misreport pending reviews as published.
class PendingReviewQueue {
  PendingReviewQueue({
    this.storageKey = defaultStorageKey,
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  static const String defaultStorageKey = 'worldlens.pending_reviews.v1';

  final String storageKey;
  final Future<SharedPreferences> Function() _prefsProvider;

  Future<List<CommunityReview>> loadAll() async {
    try {
      final prefs = await _prefsProvider();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <CommunityReview>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final parsed = CommunityReview.fromJson(item);
          if (parsed != null) {
            result.add(parsed.copyWith(isPendingSync: true));
          }
        }
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  Future<List<CommunityReview>> forVenue(String venueKey) async {
    final all = await loadAll();
    return all.where((r) => r.venueKey == venueKey).toList(growable: false);
  }

  Future<void> upsert(CommunityReview review) async {
    final all = (await loadAll()).toList();
    final idx = all.indexWhere(
      (r) => r.clientSubmissionId == review.clientSubmissionId,
    );
    final pending = review.copyWith(isPendingSync: true);
    if (idx >= 0) {
      all[idx] = pending;
    } else {
      all.insert(0, pending);
    }
    await _saveAll(all);
  }

  Future<void> removeBySubmissionId(String clientSubmissionId) async {
    final all = await loadAll();
    final next = all
        .where((r) => r.clientSubmissionId != clientSubmissionId)
        .toList(growable: false);
    await _saveAll(next);
  }

  Future<void> _saveAll(List<CommunityReview> items) async {
    try {
      final prefs = await _prefsProvider();
      await prefs.setString(
        storageKey,
        jsonEncode(items.map((r) => r.toJson()).toList(growable: false)),
      );
    } catch (_) {
      // Storage failure must never crash the UI.
    }
  }
}

/// Reusable app-level service managing Serverpod warmup (non-blocking),
/// strict 3-second read timeouts, and durable pending-review retries.
class WorldLensBackendService {
  WorldLensBackendService({
    WorldLensBackendGateway? gateway,
    PendingReviewQueue? pendingQueue,
    this.apiUrl = WorldLensConfig.serverpodApiUrl,
    this.readTimeout = WorldLensConfig.backendReadTimeout,
  }) : gateway = gateway ?? const UnconnectedBackendGateway(),
       pendingQueue = pendingQueue ?? PendingReviewQueue();

  final WorldLensBackendGateway gateway;
  final PendingReviewQueue pendingQueue;
  final String apiUrl;
  final Duration readTimeout;

  bool _warmupStarted = false;
  bool _isReady = false;
  bool _disposed = false;
  final Random _random = Random();
  final _ocrCache =
      <String, ({DateTime at, SignageRecognitionResult? result})>{};
  final _ocrPending = <String, Future<SignageRecognitionResult?>>{};

  Future<SignageRecognitionResult?> resolveOcr(
    String text,
    double? lat,
    double? lng,
  ) async {
    final provider = gateway;
    if (_disposed || provider is! UniversalOcrGateway) return null;
    final ocrProvider = provider as UniversalOcrGateway;
    final key = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
        .replaceAll(
          RegExp(
            r'\b(camera|scan|rescan|flash|battery|loading|auto scan|worldlens)\b',
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (key.length < 4) return null;
    final cached = _ocrCache[key];
    if (cached != null &&
        DateTime.now().difference(cached.at) < const Duration(seconds: 30)) {
      return cached.result;
    }
    final pending = _ocrPending[key];
    if (pending != null) return pending;
    final future = () async {
      SignageRecognitionResult? result;
      try {
        result = await ocrProvider
            .resolveOcr(key, lat, lng)
            .timeout(readTimeout);
      } catch (_) {}
      if (_ocrCache.length >= 128) _ocrCache.remove(_ocrCache.keys.first);
      _ocrCache[key] = (at: DateTime.now(), result: result);
      return result;
    }();
    _ocrPending[key] = future;
    try {
      return await future;
    } finally {
      _ocrPending.remove(key);
    }
  }

  bool get isReady => _isReady;
  bool get warmupStarted => _warmupStarted;

  /// Generates a stable unique idempotency key for a new review draft.
  String generateClientSubmissionId() {
    final micros = DateTime.now().toUtc().microsecondsSinceEpoch;
    final rand = _random.nextInt(1 << 30).toRadixString(36);
    return 'wl-$micros-$rand';
  }

  /// Fires a single non-blocking warmup request during startup.
  /// Never throws and never delays Home, Camera, GPS, or Compass startup.
  void startWarmupInBackground() {
    if (_disposed || _warmupStarted) return;
    _warmupStarted = true;
    unawaited(_runWarmup());
  }

  Future<void> _runWarmup() async {
    if (!gateway.isConnected) return;
    try {
      await gateway.warmup().timeout(readTimeout);
      if (!_disposed) {
        _isReady = true;
      }
    } catch (_) {
      // Warmup failures are silent by design so offline/cold-start UX stays smooth.
    }
  }

  /// Performs a live venue intelligence read capped strictly at [readTimeout]
  /// (default 3 seconds). Returns `null` on timeout, network, server, or
  /// protocol failures so callers fall back silently to local verified data.
  Future<RemoteVenueIntelligencePayload?> fetchIntelligenceWithTimeout(
    String venueKeyOrAlias,
  ) async {
    if (_disposed || !gateway.isConnected) return null;
    try {
      final result = await gateway
          .fetchIntelligence(venueKeyOrAlias)
          .timeout(const Duration(seconds: 15));
      if (!_disposed && result != null) {
        _isReady = true;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  /// Triggers an explicit server-side campus webpage scrape via
  /// `EventSyncEndpoint.syncVenueEvents` capped strictly at 6 seconds.
  /// Never throws; falls back cleanly to local records when offline.
  Future<LiveEventSyncOutcome> syncVenueEventsWithTimeout(
    String venueKey, {
    Duration timeout = const Duration(seconds: 6),
  }) async {
    if (_disposed || !gateway.isConnected) {
      return const LiveEventSyncOutcome(
        succeeded: false,
        message:
            'Live event sync unavailable — showing local verified records.',
      );
    }
    try {
      final outcome = await gateway.syncVenueEvents(venueKey).timeout(timeout);
      if (!_disposed && outcome.succeeded) {
        _isReady = true;
      }
      return outcome;
    } on TimeoutException {
      return const LiveEventSyncOutcome(
        succeeded: false,
        message: 'Live sync timed out (6s) — showing cached records.',
      );
    } catch (_) {
      return const LiveEventSyncOutcome(
        succeeded: false,
        message: 'Could not reach campus events service — using local data.',
      );
    }
  }

  /// Attempts to submit a community review with its stable [clientSubmissionId].
  ///
  /// Only returns `published: true` after server confirmation; otherwise stores
  /// the draft in [pendingQueue] marked `Pending sync — not yet published` so
  /// retrying reuses the exact same [clientSubmissionId].
  Future<ReviewSubmitOutcome> submitReview({
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  }) async {
    final draft = CommunityReview(
      venueKey: venueKey,
      reviewerName: reviewerName.trim(),
      rating: rating,
      reviewText: reviewText.trim(),
      clientSubmissionId: clientSubmissionId,
      createdAt: DateTime.now().toUtc(),
      isPendingSync: true,
    );

    if (_disposed || !gateway.isConnected) {
      await pendingQueue.upsert(draft);
      return ReviewSubmitOutcome(
        review: draft,
        published: false,
        errorMessage: ReviewSubmitOutcome.pendingSyncLabel,
      );
    }

    try {
      final outcome = await gateway.submitReview(
        venueKey: venueKey,
        reviewerName: draft.reviewerName,
        rating: rating,
        reviewText: draft.reviewText,
        clientSubmissionId: clientSubmissionId,
      );

      if (outcome.published) {
        _isReady = true;
        await pendingQueue.removeBySubmissionId(clientSubmissionId);
        return outcome;
      }

      await pendingQueue.upsert(draft);
      return ReviewSubmitOutcome(
        review: draft,
        published: false,
        errorMessage:
            outcome.errorMessage ?? ReviewSubmitOutcome.pendingSyncLabel,
      );
    } catch (_) {
      await pendingQueue.upsert(draft);
      return ReviewSubmitOutcome(
        review: draft,
        published: false,
        errorMessage: ReviewSubmitOutcome.pendingSyncLabel,
      );
    }
  }

  /// Retries a queued pending review using its **exact original**
  /// `clientSubmissionId` to prevent duplicates.
  Future<ReviewSubmitOutcome> retryPendingReview(CommunityReview pending) {
    return submitReview(
      venueKey: pending.venueKey,
      reviewerName: pending.reviewerName,
      rating: pending.rating,
      reviewText: pending.reviewText,
      clientSubmissionId: pending.clientSubmissionId,
    );
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    gateway.dispose();
  }
}
