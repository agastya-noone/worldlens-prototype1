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
import 'venue_review.dart' as _i9igsiio;

abstract class ReviewAggregate
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReviewAggregate._({
    required this.venueKey,
    required this.reviewCount,
    this.averageRating,
    required this.reviews,
    required this.reviewLabel,
  });

  factory ReviewAggregate({
    required String venueKey,
    required int reviewCount,
    double? averageRating,
    required List<_i9igsiio.VenueReview> reviews,
    required String reviewLabel,
  }) = _ReviewAggregateImpl;

  factory ReviewAggregate.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReviewAggregate(
      venueKey: jsonSerialization['venueKey'] as String,
      reviewCount: jsonSerialization['reviewCount'] as int,
      averageRating: (jsonSerialization['averageRating'] as num?)?.toDouble(),
      reviews: _i4cn93tr.Protocol().deserialize<List<_i9igsiio.VenueReview>>(
        jsonSerialization['reviews'],
      ),
      reviewLabel: jsonSerialization['reviewLabel'] as String,
    );
  }

  String venueKey;

  int reviewCount;

  double? averageRating;

  List<_i9igsiio.VenueReview> reviews;

  String reviewLabel;

  /// Returns a shallow copy of this [ReviewAggregate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReviewAggregate copyWith({
    String? venueKey,
    int? reviewCount,
    double? averageRating,
    List<_i9igsiio.VenueReview>? reviews,
    String? reviewLabel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewAggregate',
      'venueKey': venueKey,
      'reviewCount': reviewCount,
      if (averageRating != null) 'averageRating': averageRating,
      'reviews': reviews.toJson(valueToJson: (v) => v.toJson()),
      'reviewLabel': reviewLabel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewAggregate',
      'venueKey': venueKey,
      'reviewCount': reviewCount,
      if (averageRating != null) 'averageRating': averageRating,
      'reviews': reviews.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'reviewLabel': reviewLabel,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReviewAggregateImpl extends ReviewAggregate {
  _ReviewAggregateImpl({
    required String venueKey,
    required int reviewCount,
    double? averageRating,
    required List<_i9igsiio.VenueReview> reviews,
    required String reviewLabel,
  }) : super._(
         venueKey: venueKey,
         reviewCount: reviewCount,
         averageRating: averageRating,
         reviews: reviews,
         reviewLabel: reviewLabel,
       );

  /// Returns a shallow copy of this [ReviewAggregate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReviewAggregate copyWith({
    String? venueKey,
    int? reviewCount,
    Object? averageRating = _Undefined,
    List<_i9igsiio.VenueReview>? reviews,
    String? reviewLabel,
  }) {
    return ReviewAggregate(
      venueKey: venueKey ?? this.venueKey,
      reviewCount: reviewCount ?? this.reviewCount,
      averageRating: averageRating is double?
          ? averageRating
          : this.averageRating,
      reviews: reviews ?? this.reviews.map((e0) => e0.copyWith()).toList(),
      reviewLabel: reviewLabel ?? this.reviewLabel,
    );
  }
}
