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
import 'review_aggregate.dart' as _iyppa3e6;
import 'venue_review.dart' as _i9igsiio;

abstract class ReviewSubmissionResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReviewSubmissionResult._({
    required this.review,
    required this.aggregate,
    required this.wasDuplicate,
  });

  factory ReviewSubmissionResult({
    required _i9igsiio.VenueReview review,
    required _iyppa3e6.ReviewAggregate aggregate,
    required bool wasDuplicate,
  }) = _ReviewSubmissionResultImpl;

  factory ReviewSubmissionResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ReviewSubmissionResult(
      review: _i4cn93tr.Protocol().deserialize<_i9igsiio.VenueReview>(
        jsonSerialization['review'],
      ),
      aggregate: _i4cn93tr.Protocol().deserialize<_iyppa3e6.ReviewAggregate>(
        jsonSerialization['aggregate'],
      ),
      wasDuplicate: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['wasDuplicate'],
      ),
    );
  }

  _i9igsiio.VenueReview review;

  _iyppa3e6.ReviewAggregate aggregate;

  bool wasDuplicate;

  /// Returns a shallow copy of this [ReviewSubmissionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReviewSubmissionResult copyWith({
    _i9igsiio.VenueReview? review,
    _iyppa3e6.ReviewAggregate? aggregate,
    bool? wasDuplicate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewSubmissionResult',
      'review': review.toJson(),
      'aggregate': aggregate.toJson(),
      'wasDuplicate': wasDuplicate,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewSubmissionResult',
      'review': review.toJsonForProtocol(),
      'aggregate': aggregate.toJsonForProtocol(),
      'wasDuplicate': wasDuplicate,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ReviewSubmissionResultImpl extends ReviewSubmissionResult {
  _ReviewSubmissionResultImpl({
    required _i9igsiio.VenueReview review,
    required _iyppa3e6.ReviewAggregate aggregate,
    required bool wasDuplicate,
  }) : super._(
         review: review,
         aggregate: aggregate,
         wasDuplicate: wasDuplicate,
       );

  /// Returns a shallow copy of this [ReviewSubmissionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReviewSubmissionResult copyWith({
    _i9igsiio.VenueReview? review,
    _iyppa3e6.ReviewAggregate? aggregate,
    bool? wasDuplicate,
  }) {
    return ReviewSubmissionResult(
      review: review ?? this.review.copyWith(),
      aggregate: aggregate ?? this.aggregate.copyWith(),
      wasDuplicate: wasDuplicate ?? this.wasDuplicate,
    );
  }
}
