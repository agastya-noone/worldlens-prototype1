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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class VenueReview
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VenueReview._({
    this.id,
    required this.venueKey,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.clientSubmissionId,
    required this.createdAt,
  });

  factory VenueReview({
    int? id,
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
    required DateTime createdAt,
  }) = _VenueReviewImpl;

  factory VenueReview.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueReview(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      reviewerName: jsonSerialization['reviewerName'] as String,
      rating: jsonSerialization['rating'] as int,
      reviewText: jsonSerialization['reviewText'] as String,
      clientSubmissionId: jsonSerialization['clientSubmissionId'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String venueKey;

  String reviewerName;

  int rating;

  String reviewText;

  String clientSubmissionId;

  DateTime createdAt;

  /// Returns a shallow copy of this [VenueReview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VenueReview copyWith({
    int? id,
    String? venueKey,
    String? reviewerName,
    int? rating,
    String? reviewText,
    String? clientSubmissionId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueReview',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'reviewerName': reviewerName,
      'rating': rating,
      'reviewText': reviewText,
      'clientSubmissionId': clientSubmissionId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueReview',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'reviewerName': reviewerName,
      'rating': rating,
      'reviewText': reviewText,
      'clientSubmissionId': clientSubmissionId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueReviewImpl extends VenueReview {
  _VenueReviewImpl({
    int? id,
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         reviewerName: reviewerName,
         rating: rating,
         reviewText: reviewText,
         clientSubmissionId: clientSubmissionId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [VenueReview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VenueReview copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? reviewerName,
    int? rating,
    String? reviewText,
    String? clientSubmissionId,
    DateTime? createdAt,
  }) {
    return VenueReview(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      reviewerName: reviewerName ?? this.reviewerName,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      clientSubmissionId: clientSubmissionId ?? this.clientSubmissionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
