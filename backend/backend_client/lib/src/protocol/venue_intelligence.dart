/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:backend_client/src/protocol/protocol.dart' as _i4cn93tr;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'sourced_review.dart' as _ihz4oik8;
import 'venue.dart' as _in4rmfby;
import 'venue_event.dart' as _i40f1a7v;
import 'venue_offer.dart' as _iiebe2f9;
import 'venue_review.dart' as _i9igsiio;

abstract class VenueIntelligence
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VenueIntelligence._({
    this.venue,
    required this.events,
    required this.offers,
    required this.reviewCount,
    this.averageRating,
    required this.recentReviews,
    required this.reviewLabel,
    this.googleRating,
    this.googleReviewCount,
    this.sourcedReviews,
  });

  factory VenueIntelligence({
    _in4rmfby.Venue? venue,
    required List<_i40f1a7v.VenueEvent> events,
    required List<_iiebe2f9.VenueOffer> offers,
    required int reviewCount,
    double? averageRating,
    required List<_i9igsiio.VenueReview> recentReviews,
    required String reviewLabel,
    double? googleRating,
    int? googleReviewCount,
    List<_ihz4oik8.SourcedReview>? sourcedReviews,
  }) = _VenueIntelligenceImpl;

  factory VenueIntelligence.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueIntelligence(
      venue: jsonSerialization['venue'] == null
          ? null
          : _i4cn93tr.Protocol().deserialize<_in4rmfby.Venue>(
              jsonSerialization['venue'],
            ),
      events: _i4cn93tr.Protocol().deserialize<List<_i40f1a7v.VenueEvent>>(
        jsonSerialization['events'],
      ),
      offers: _i4cn93tr.Protocol().deserialize<List<_iiebe2f9.VenueOffer>>(
        jsonSerialization['offers'],
      ),
      reviewCount: jsonSerialization['reviewCount'] as int,
      averageRating: (jsonSerialization['averageRating'] as num?)?.toDouble(),
      recentReviews: _i4cn93tr.Protocol()
          .deserialize<List<_i9igsiio.VenueReview>>(
            jsonSerialization['recentReviews'],
          ),
      reviewLabel: jsonSerialization['reviewLabel'] as String,
      googleRating: (jsonSerialization['googleRating'] as num?)?.toDouble(),
      googleReviewCount: jsonSerialization['googleReviewCount'] as int?,
      sourcedReviews: jsonSerialization['sourcedReviews'] == null
          ? null
          : _i4cn93tr.Protocol().deserialize<List<_ihz4oik8.SourcedReview>>(
              jsonSerialization['sourcedReviews'],
            ),
    );
  }

  _in4rmfby.Venue? venue;

  List<_i40f1a7v.VenueEvent> events;

  List<_iiebe2f9.VenueOffer> offers;

  int reviewCount;

  double? averageRating;

  List<_i9igsiio.VenueReview> recentReviews;

  String reviewLabel;

  double? googleRating;

  int? googleReviewCount;

  List<_ihz4oik8.SourcedReview>? sourcedReviews;

  /// Returns a shallow copy of this [VenueIntelligence]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VenueIntelligence copyWith({
    _in4rmfby.Venue? venue = const _UndefinedVenueIntelligence$venue(),
    List<_i40f1a7v.VenueEvent>? events,
    List<_iiebe2f9.VenueOffer>? offers,
    int? reviewCount,
    double? averageRating,
    List<_i9igsiio.VenueReview>? recentReviews,
    String? reviewLabel,
    double? googleRating,
    int? googleReviewCount,
    List<_ihz4oik8.SourcedReview>? sourcedReviews =
        const _isc.$UndefinedList<_ihz4oik8.SourcedReview>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueIntelligence',
      if (venue != null) 'venue': venue?.toJson(),
      'events': events.toJson(valueToJson: (v) => v.toJson()),
      'offers': offers.toJson(valueToJson: (v) => v.toJson()),
      'reviewCount': reviewCount,
      if (averageRating != null) 'averageRating': averageRating,
      'recentReviews': recentReviews.toJson(valueToJson: (v) => v.toJson()),
      'reviewLabel': reviewLabel,
      if (googleRating != null) 'googleRating': googleRating,
      if (googleReviewCount != null) 'googleReviewCount': googleReviewCount,
      if (sourcedReviews != null)
        'sourcedReviews': sourcedReviews?.toJson(
          valueToJson: (v) => v.toJson(),
        ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueIntelligence',
      if (venue != null) 'venue': venue?.toJsonForProtocol(),
      'events': events.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'offers': offers.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'reviewCount': reviewCount,
      if (averageRating != null) 'averageRating': averageRating,
      'recentReviews': recentReviews.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'reviewLabel': reviewLabel,
      if (googleRating != null) 'googleRating': googleRating,
      if (googleReviewCount != null) 'googleReviewCount': googleReviewCount,
      if (sourcedReviews != null)
        'sourcedReviews': sourcedReviews?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedVenueIntelligence$venue extends _isc.UndefinedSentinel
    implements _in4rmfby.Venue {
  const _UndefinedVenueIntelligence$venue();
}

class _VenueIntelligenceImpl extends VenueIntelligence {
  _VenueIntelligenceImpl({
    _in4rmfby.Venue? venue,
    required List<_i40f1a7v.VenueEvent> events,
    required List<_iiebe2f9.VenueOffer> offers,
    required int reviewCount,
    double? averageRating,
    required List<_i9igsiio.VenueReview> recentReviews,
    required String reviewLabel,
    double? googleRating,
    int? googleReviewCount,
    List<_ihz4oik8.SourcedReview>? sourcedReviews,
  }) : super._(
         venue: venue,
         events: events,
         offers: offers,
         reviewCount: reviewCount,
         averageRating: averageRating,
         recentReviews: recentReviews,
         reviewLabel: reviewLabel,
         googleRating: googleRating,
         googleReviewCount: googleReviewCount,
         sourcedReviews: sourcedReviews,
       );

  /// Returns a shallow copy of this [VenueIntelligence]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VenueIntelligence copyWith({
    _in4rmfby.Venue? venue = const _UndefinedVenueIntelligence$venue(),
    List<_i40f1a7v.VenueEvent>? events,
    List<_iiebe2f9.VenueOffer>? offers,
    int? reviewCount,
    Object? averageRating = _Undefined,
    List<_i9igsiio.VenueReview>? recentReviews,
    String? reviewLabel,
    Object? googleRating = _Undefined,
    Object? googleReviewCount = _Undefined,
    List<_ihz4oik8.SourcedReview>? sourcedReviews =
        const _isc.$UndefinedList<_ihz4oik8.SourcedReview>(),
  }) {
    return VenueIntelligence(
      venue: venue is _isc.UndefinedSentinel ? this.venue?.copyWith() : venue,
      events: events ?? this.events.map((e0) => e0.copyWith()).toList(),
      offers: offers ?? this.offers.map((e0) => e0.copyWith()).toList(),
      reviewCount: reviewCount ?? this.reviewCount,
      averageRating: averageRating is double?
          ? averageRating
          : this.averageRating,
      recentReviews:
          recentReviews ??
          this.recentReviews.map((e0) => e0.copyWith()).toList(),
      reviewLabel: reviewLabel ?? this.reviewLabel,
      googleRating: googleRating is double? ? googleRating : this.googleRating,
      googleReviewCount: googleReviewCount is int?
          ? googleReviewCount
          : this.googleReviewCount,
      sourcedReviews: sourcedReviews is _isc.UndefinedSentinel
          ? this.sourcedReviews?.map((e0) => e0.copyWith()).toList()
          : sourcedReviews,
    );
  }
}
