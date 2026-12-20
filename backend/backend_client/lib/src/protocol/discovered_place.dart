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

abstract class DiscoveredPlace
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DiscoveredPlace._({
    required this.id,
    required this.name,
    required this.category,
    required this.rawCategoryLabel,
    required this.latitude,
    required this.longitude,
    this.address,
    this.website,
    this.googleMapsUri,
    this.rating,
    this.userRatingCount,
    required this.source,
    required this.isVerified,
  });

  factory DiscoveredPlace({
    required String id,
    required String name,
    required String category,
    required String rawCategoryLabel,
    required double latitude,
    required double longitude,
    String? address,
    String? website,
    String? googleMapsUri,
    double? rating,
    int? userRatingCount,
    required String source,
    required bool isVerified,
  }) = _DiscoveredPlaceImpl;

  factory DiscoveredPlace.fromJson(Map<String, dynamic> jsonSerialization) {
    return DiscoveredPlace(
      id: jsonSerialization['id'] as String,
      name: jsonSerialization['name'] as String,
      category: jsonSerialization['category'] as String,
      rawCategoryLabel: jsonSerialization['rawCategoryLabel'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      address: jsonSerialization['address'] as String?,
      website: jsonSerialization['website'] as String?,
      googleMapsUri: jsonSerialization['googleMapsUri'] as String?,
      rating: (jsonSerialization['rating'] as num?)?.toDouble(),
      userRatingCount: jsonSerialization['userRatingCount'] as int?,
      source: jsonSerialization['source'] as String,
      isVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isVerified'],
      ),
    );
  }

  String id;

  String name;

  String category;

  String rawCategoryLabel;

  double latitude;

  double longitude;

  String? address;

  String? website;

  String? googleMapsUri;

  double? rating;

  int? userRatingCount;

  String source;

  bool isVerified;

  /// Returns a shallow copy of this [DiscoveredPlace]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DiscoveredPlace copyWith({
    String? id,
    String? name,
    String? category,
    String? rawCategoryLabel,
    double? latitude,
    double? longitude,
    String? address,
    String? website,
    String? googleMapsUri,
    double? rating,
    int? userRatingCount,
    String? source,
    bool? isVerified,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiscoveredPlace',
      'id': id,
      'name': name,
      'category': category,
      'rawCategoryLabel': rawCategoryLabel,
      'latitude': latitude,
      'longitude': longitude,
      if (address != null) 'address': address,
      if (website != null) 'website': website,
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
      if (rating != null) 'rating': rating,
      if (userRatingCount != null) 'userRatingCount': userRatingCount,
      'source': source,
      'isVerified': isVerified,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DiscoveredPlace',
      'id': id,
      'name': name,
      'category': category,
      'rawCategoryLabel': rawCategoryLabel,
      'latitude': latitude,
      'longitude': longitude,
      if (address != null) 'address': address,
      if (website != null) 'website': website,
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
      if (rating != null) 'rating': rating,
      if (userRatingCount != null) 'userRatingCount': userRatingCount,
      'source': source,
      'isVerified': isVerified,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DiscoveredPlaceImpl extends DiscoveredPlace {
  _DiscoveredPlaceImpl({
    required String id,
    required String name,
    required String category,
    required String rawCategoryLabel,
    required double latitude,
    required double longitude,
    String? address,
    String? website,
    String? googleMapsUri,
    double? rating,
    int? userRatingCount,
    required String source,
    required bool isVerified,
  }) : super._(
         id: id,
         name: name,
         category: category,
         rawCategoryLabel: rawCategoryLabel,
         latitude: latitude,
         longitude: longitude,
         address: address,
         website: website,
         googleMapsUri: googleMapsUri,
         rating: rating,
         userRatingCount: userRatingCount,
         source: source,
         isVerified: isVerified,
       );

  /// Returns a shallow copy of this [DiscoveredPlace]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DiscoveredPlace copyWith({
    String? id,
    String? name,
    String? category,
    String? rawCategoryLabel,
    double? latitude,
    double? longitude,
    Object? address = _Undefined,
    Object? website = _Undefined,
    Object? googleMapsUri = _Undefined,
    Object? rating = _Undefined,
    Object? userRatingCount = _Undefined,
    String? source,
    bool? isVerified,
  }) {
    return DiscoveredPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      rawCategoryLabel: rawCategoryLabel ?? this.rawCategoryLabel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address is String? ? address : this.address,
      website: website is String? ? website : this.website,
      googleMapsUri: googleMapsUri is String?
          ? googleMapsUri
          : this.googleMapsUri,
      rating: rating is double? ? rating : this.rating,
      userRatingCount: userRatingCount is int?
          ? userRatingCount
          : this.userRatingCount,
      source: source ?? this.source,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
