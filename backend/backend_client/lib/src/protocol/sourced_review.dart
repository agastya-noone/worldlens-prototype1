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

abstract class SourcedReview
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SourcedReview._({
    required this.source,
    required this.author,
    required this.rating,
    required this.text,
    this.sourceUrl,
  });

  factory SourcedReview({
    required String source,
    required String author,
    required int rating,
    required String text,
    String? sourceUrl,
  }) = _SourcedReviewImpl;

  factory SourcedReview.fromJson(Map<String, dynamic> jsonSerialization) {
    return SourcedReview(
      source: jsonSerialization['source'] as String,
      author: jsonSerialization['author'] as String,
      rating: jsonSerialization['rating'] as int,
      text: jsonSerialization['text'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String?,
    );
  }

  String source;

  String author;

  int rating;

  String text;

  String? sourceUrl;

  /// Returns a shallow copy of this [SourcedReview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SourcedReview copyWith({
    String? source,
    String? author,
    int? rating,
    String? text,
    String? sourceUrl,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SourcedReview',
      'source': source,
      'author': author,
      'rating': rating,
      'text': text,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SourcedReview',
      'source': source,
      'author': author,
      'rating': rating,
      'text': text,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SourcedReviewImpl extends SourcedReview {
  _SourcedReviewImpl({
    required String source,
    required String author,
    required int rating,
    required String text,
    String? sourceUrl,
  }) : super._(
         source: source,
         author: author,
         rating: rating,
         text: text,
         sourceUrl: sourceUrl,
       );

  /// Returns a shallow copy of this [SourcedReview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SourcedReview copyWith({
    String? source,
    String? author,
    int? rating,
    String? text,
    Object? sourceUrl = _Undefined,
  }) {
    return SourcedReview(
      source: source ?? this.source,
      author: author ?? this.author,
      rating: rating ?? this.rating,
      text: text ?? this.text,
      sourceUrl: sourceUrl is String? ? sourceUrl : this.sourceUrl,
    );
  }
}
