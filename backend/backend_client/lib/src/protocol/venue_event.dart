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

abstract class VenueEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VenueEvent._({
    this.id,
    required this.venueKey,
    this.identityKey,
    required this.sourceType,
    required this.hasVerifiedDate,
    required this.title,
    required this.description,
    required this.startAt,
    required this.endAt,
    this.sourceUrl,
    this.registrationUrl,
    required this.isVerified,
    required this.createdAt,
  });

  factory VenueEvent({
    int? id,
    required String venueKey,
    String? identityKey,
    required String sourceType,
    required bool hasVerifiedDate,
    required String title,
    required String description,
    required DateTime startAt,
    required DateTime endAt,
    String? sourceUrl,
    String? registrationUrl,
    required bool isVerified,
    required DateTime createdAt,
  }) = _VenueEventImpl;

  factory VenueEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueEvent(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      identityKey: jsonSerialization['identityKey'] as String?,
      sourceType: jsonSerialization['sourceType'] as String,
      hasVerifiedDate: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasVerifiedDate'],
      ),
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      startAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['startAt'],
      ),
      endAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      sourceUrl: jsonSerialization['sourceUrl'] as String?,
      registrationUrl: jsonSerialization['registrationUrl'] as String?,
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

  String? identityKey;

  String sourceType;

  bool hasVerifiedDate;

  String title;

  String description;

  DateTime startAt;

  DateTime endAt;

  String? sourceUrl;

  String? registrationUrl;

  bool isVerified;

  DateTime createdAt;

  /// Returns a shallow copy of this [VenueEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VenueEvent copyWith({
    int? id,
    String? venueKey,
    String? identityKey,
    String? sourceType,
    bool? hasVerifiedDate,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? sourceUrl,
    String? registrationUrl,
    bool? isVerified,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueEvent',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      if (identityKey != null) 'identityKey': identityKey,
      'sourceType': sourceType,
      'hasVerifiedDate': hasVerifiedDate,
      'title': title,
      'description': description,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (registrationUrl != null) 'registrationUrl': registrationUrl,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueEvent',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      if (identityKey != null) 'identityKey': identityKey,
      'sourceType': sourceType,
      'hasVerifiedDate': hasVerifiedDate,
      'title': title,
      'description': description,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (registrationUrl != null) 'registrationUrl': registrationUrl,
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

class _VenueEventImpl extends VenueEvent {
  _VenueEventImpl({
    int? id,
    required String venueKey,
    String? identityKey,
    required String sourceType,
    required bool hasVerifiedDate,
    required String title,
    required String description,
    required DateTime startAt,
    required DateTime endAt,
    String? sourceUrl,
    String? registrationUrl,
    required bool isVerified,
    required DateTime createdAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         identityKey: identityKey,
         sourceType: sourceType,
         hasVerifiedDate: hasVerifiedDate,
         title: title,
         description: description,
         startAt: startAt,
         endAt: endAt,
         sourceUrl: sourceUrl,
         registrationUrl: registrationUrl,
         isVerified: isVerified,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [VenueEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VenueEvent copyWith({
    Object? id = _Undefined,
    String? venueKey,
    Object? identityKey = _Undefined,
    String? sourceType,
    bool? hasVerifiedDate,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    Object? sourceUrl = _Undefined,
    Object? registrationUrl = _Undefined,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return VenueEvent(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      identityKey: identityKey is String? ? identityKey : this.identityKey,
      sourceType: sourceType ?? this.sourceType,
      hasVerifiedDate: hasVerifiedDate ?? this.hasVerifiedDate,
      title: title ?? this.title,
      description: description ?? this.description,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      sourceUrl: sourceUrl is String? ? sourceUrl : this.sourceUrl,
      registrationUrl: registrationUrl is String?
          ? registrationUrl
          : this.registrationUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
