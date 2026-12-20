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

abstract class VenueOffer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VenueOffer._({
    this.id,
    required this.venueKey,
    required this.title,
    required this.description,
    required this.validFrom,
    required this.validUntil,
    this.terms,
    this.redemptionUrl,
    required this.isVerified,
    required this.createdAt,
  });

  factory VenueOffer({
    int? id,
    required String venueKey,
    required String title,
    required String description,
    required DateTime validFrom,
    required DateTime validUntil,
    String? terms,
    String? redemptionUrl,
    required bool isVerified,
    required DateTime createdAt,
  }) = _VenueOfferImpl;

  factory VenueOffer.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueOffer(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      validFrom: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['validFrom'],
      ),
      validUntil: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['validUntil'],
      ),
      terms: jsonSerialization['terms'] as String?,
      redemptionUrl: jsonSerialization['redemptionUrl'] as String?,
      isVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isVerified'],
      ),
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

  String title;

  String description;

  DateTime validFrom;

  DateTime validUntil;

  String? terms;

  String? redemptionUrl;

  bool isVerified;

  DateTime createdAt;

  /// Returns a shallow copy of this [VenueOffer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VenueOffer copyWith({
    int? id,
    String? venueKey,
    String? title,
    String? description,
    DateTime? validFrom,
    DateTime? validUntil,
    String? terms,
    String? redemptionUrl,
    bool? isVerified,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueOffer',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'title': title,
      'description': description,
      'validFrom': validFrom.toJson(),
      'validUntil': validUntil.toJson(),
      if (terms != null) 'terms': terms,
      if (redemptionUrl != null) 'redemptionUrl': redemptionUrl,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueOffer',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'title': title,
      'description': description,
      'validFrom': validFrom.toJson(),
      'validUntil': validUntil.toJson(),
      if (terms != null) 'terms': terms,
      if (redemptionUrl != null) 'redemptionUrl': redemptionUrl,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueOfferImpl extends VenueOffer {
  _VenueOfferImpl({
    int? id,
    required String venueKey,
    required String title,
    required String description,
    required DateTime validFrom,
    required DateTime validUntil,
    String? terms,
    String? redemptionUrl,
    required bool isVerified,
    required DateTime createdAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         title: title,
         description: description,
         validFrom: validFrom,
         validUntil: validUntil,
         terms: terms,
         redemptionUrl: redemptionUrl,
         isVerified: isVerified,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [VenueOffer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VenueOffer copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? title,
    String? description,
    DateTime? validFrom,
    DateTime? validUntil,
    Object? terms = _Undefined,
    Object? redemptionUrl = _Undefined,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return VenueOffer(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      title: title ?? this.title,
      description: description ?? this.description,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      terms: terms is String? ? terms : this.terms,
      redemptionUrl: redemptionUrl is String?
          ? redemptionUrl
          : this.redemptionUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
