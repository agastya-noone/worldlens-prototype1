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
import 'online_review.dart' as _i7dqquud;

abstract class OnlineReviewsResponse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OnlineReviewsResponse._({
    this.placeId,
    this.displayName,
    this.rating,
    this.userRatingCount,
    required this.reviews,
    this.googleMapsUri,
    required this.attribution,
    required this.status,
    this.errorMessage,
  });

  factory OnlineReviewsResponse({
    String? placeId,
    String? displayName,
    double? rating,
    int? userRatingCount,
    required List<_i7dqquud.OnlineReview> reviews,
    String? googleMapsUri,
    required String attribution,
    required String status,
    String? errorMessage,
  }) = _OnlineReviewsResponseImpl;

  factory OnlineReviewsResponse.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OnlineReviewsResponse(
      placeId: jsonSerialization['placeId'] as String?,
      displayName: jsonSerialization['displayName'] as String?,
      rating: (jsonSerialization['rating'] as num?)?.toDouble(),
      userRatingCount: jsonSerialization['userRatingCount'] as int?,
      reviews: _i4cn93tr.Protocol().deserialize<List<_i7dqquud.OnlineReview>>(
        jsonSerialization['reviews'],
      ),
      googleMapsUri: jsonSerialization['googleMapsUri'] as String?,
      attribution: jsonSerialization['attribution'] as String,
      status: jsonSerialization['status'] as String,
      errorMessage: jsonSerialization['errorMessage'] as String?,
    );
  }

  String? placeId;

  String? displayName;

  double? rating;

  int? userRatingCount;

  List<_i7dqquud.OnlineReview> reviews;

  String? googleMapsUri;

  String attribution;

  String status;

  String? errorMessage;

  /// Returns a shallow copy of this [OnlineReviewsResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OnlineReviewsResponse copyWith({
    String? placeId,
    String? displayName,
    double? rating,
    int? userRatingCount,
    List<_i7dqquud.OnlineReview>? reviews,
    String? googleMapsUri,
    String? attribution,
    String? status,
    String? errorMessage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OnlineReviewsResponse',
      if (placeId != null) 'placeId': placeId,
      if (displayName != null) 'displayName': displayName,
      if (rating != null) 'rating': rating,
      if (userRatingCount != null) 'userRatingCount': userRatingCount,
      'reviews': reviews.toJson(valueToJson: (v) => v.toJson()),
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
      'attribution': attribution,
      'status': status,
      if (errorMessage != null) 'errorMessage': errorMessage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OnlineReviewsResponse',
      if (placeId != null) 'placeId': placeId,
      if (displayName != null) 'displayName': displayName,
      if (rating != null) 'rating': rating,
      if (userRatingCount != null) 'userRatingCount': userRatingCount,
      'reviews': reviews.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
      'attribution': attribution,
      'status': status,
      if (errorMessage != null) 'errorMessage': errorMessage,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OnlineReviewsResponseImpl extends OnlineReviewsResponse {
  _OnlineReviewsResponseImpl({
    String? placeId,
    String? displayName,
    double? rating,
    int? userRatingCount,
    required List<_i7dqquud.OnlineReview> reviews,
    String? googleMapsUri,
    required String attribution,
    required String status,
    String? errorMessage,
  }) : super._(
         placeId: placeId,
         displayName: displayName,
         rating: rating,
         userRatingCount: userRatingCount,
         reviews: reviews,
         googleMapsUri: googleMapsUri,
         attribution: attribution,
         status: status,
         errorMessage: errorMessage,
       );

  /// Returns a shallow copy of this [OnlineReviewsResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OnlineReviewsResponse copyWith({
    Object? placeId = _Undefined,
    Object? displayName = _Undefined,
    Object? rating = _Undefined,
    Object? userRatingCount = _Undefined,
    List<_i7dqquud.OnlineReview>? reviews,
    Object? googleMapsUri = _Undefined,
    String? attribution,
    String? status,
    Object? errorMessage = _Undefined,
  }) {
    return OnlineReviewsResponse(
      placeId: placeId is String? ? placeId : this.placeId,
      displayName: displayName is String? ? displayName : this.displayName,
      rating: rating is double? ? rating : this.rating,
      userRatingCount: userRatingCount is int?
          ? userRatingCount
          : this.userRatingCount,
      reviews: reviews ?? this.reviews.map((e0) => e0.copyWith()).toList(),
      googleMapsUri: googleMapsUri is String?
          ? googleMapsUri
          : this.googleMapsUri,
      attribution: attribution ?? this.attribution,
      status: status ?? this.status,
      errorMessage: errorMessage is String? ? errorMessage : this.errorMessage,
    );
  }
}
