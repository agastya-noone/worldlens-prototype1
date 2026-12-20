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

abstract class OnlineReview
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OnlineReview._({
    required this.authorName,
    this.authorPhotoUrl,
    this.authorUri,
    required this.rating,
    required this.text,
    this.relativePublishTime,
    this.publishTime,
    this.googleMapsUri,
  });

  factory OnlineReview({
    required String authorName,
    String? authorPhotoUrl,
    String? authorUri,
    required int rating,
    required String text,
    String? relativePublishTime,
    DateTime? publishTime,
    String? googleMapsUri,
  }) = _OnlineReviewImpl;

  factory OnlineReview.fromJson(Map<String, dynamic> jsonSerialization) {
    return OnlineReview(
      authorName: jsonSerialization['authorName'] as String,
      authorPhotoUrl: jsonSerialization['authorPhotoUrl'] as String?,
      authorUri: jsonSerialization['authorUri'] as String?,
      rating: jsonSerialization['rating'] as int,
      text: jsonSerialization['text'] as String,
      relativePublishTime: jsonSerialization['relativePublishTime'] as String?,
      publishTime: jsonSerialization['publishTime'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['publishTime'],
            ),
      googleMapsUri: jsonSerialization['googleMapsUri'] as String?,
    );
  }

  String authorName;

  String? authorPhotoUrl;

  String? authorUri;

  int rating;

  String text;

  String? relativePublishTime;

  DateTime? publishTime;

  String? googleMapsUri;

  /// Returns a shallow copy of this [OnlineReview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OnlineReview copyWith({
    String? authorName,
    String? authorPhotoUrl,
    String? authorUri,
    int? rating,
    String? text,
    String? relativePublishTime,
    DateTime? publishTime = const _isc.$UndefinedDateTime(),
    String? googleMapsUri,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OnlineReview',
      'authorName': authorName,
      if (authorPhotoUrl != null) 'authorPhotoUrl': authorPhotoUrl,
      if (authorUri != null) 'authorUri': authorUri,
      'rating': rating,
      'text': text,
      if (relativePublishTime != null)
        'relativePublishTime': relativePublishTime,
      if (publishTime != null) 'publishTime': publishTime?.toJson(),
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OnlineReview',
      'authorName': authorName,
      if (authorPhotoUrl != null) 'authorPhotoUrl': authorPhotoUrl,
      if (authorUri != null) 'authorUri': authorUri,
      'rating': rating,
      'text': text,
      if (relativePublishTime != null)
        'relativePublishTime': relativePublishTime,
      if (publishTime != null) 'publishTime': publishTime?.toJson(),
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OnlineReviewImpl extends OnlineReview {
  _OnlineReviewImpl({
    required String authorName,
    String? authorPhotoUrl,
    String? authorUri,
    required int rating,
    required String text,
    String? relativePublishTime,
    DateTime? publishTime,
    String? googleMapsUri,
  }) : super._(
         authorName: authorName,
         authorPhotoUrl: authorPhotoUrl,
         authorUri: authorUri,
         rating: rating,
         text: text,
         relativePublishTime: relativePublishTime,
         publishTime: publishTime,
         googleMapsUri: googleMapsUri,
       );

  /// Returns a shallow copy of this [OnlineReview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OnlineReview copyWith({
    String? authorName,
    Object? authorPhotoUrl = _Undefined,
    Object? authorUri = _Undefined,
    int? rating,
    String? text,
    Object? relativePublishTime = _Undefined,
    DateTime? publishTime = const _isc.$UndefinedDateTime(),
    Object? googleMapsUri = _Undefined,
  }) {
    return OnlineReview(
      authorName: authorName ?? this.authorName,
      authorPhotoUrl: authorPhotoUrl is String?
          ? authorPhotoUrl
          : this.authorPhotoUrl,
      authorUri: authorUri is String? ? authorUri : this.authorUri,
      rating: rating ?? this.rating,
      text: text ?? this.text,
      relativePublishTime: relativePublishTime is String?
          ? relativePublishTime
          : this.relativePublishTime,
      publishTime: publishTime is _isc.UndefinedSentinel
          ? this.publishTime
          : publishTime,
      googleMapsUri: googleMapsUri is String?
          ? googleMapsUri
          : this.googleMapsUri,
    );
  }
}
