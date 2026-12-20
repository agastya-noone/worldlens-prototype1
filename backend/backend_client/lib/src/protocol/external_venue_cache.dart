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

abstract class ExternalVenueCache
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ExternalVenueCache._({
    this.id,
    required this.queryKey,
    required this.venueKey,
    required this.provider,
    this.externalId,
    required this.refreshedAt,
  });

  factory ExternalVenueCache({
    int? id,
    required String queryKey,
    required String venueKey,
    required String provider,
    String? externalId,
    required DateTime refreshedAt,
  }) = _ExternalVenueCacheImpl;

  factory ExternalVenueCache.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExternalVenueCache(
      id: jsonSerialization['id'] as int?,
      queryKey: jsonSerialization['queryKey'] as String,
      venueKey: jsonSerialization['venueKey'] as String,
      provider: jsonSerialization['provider'] as String,
      externalId: jsonSerialization['externalId'] as String?,
      refreshedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['refreshedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String queryKey;

  String venueKey;

  String provider;

  String? externalId;

  DateTime refreshedAt;

  /// Returns a shallow copy of this [ExternalVenueCache]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExternalVenueCache copyWith({
    int? id,
    String? queryKey,
    String? venueKey,
    String? provider,
    String? externalId,
    DateTime? refreshedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExternalVenueCache',
      if (id != null) 'id': id,
      'queryKey': queryKey,
      'venueKey': venueKey,
      'provider': provider,
      if (externalId != null) 'externalId': externalId,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExternalVenueCache',
      if (id != null) 'id': id,
      'queryKey': queryKey,
      'venueKey': venueKey,
      'provider': provider,
      if (externalId != null) 'externalId': externalId,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExternalVenueCacheImpl extends ExternalVenueCache {
  _ExternalVenueCacheImpl({
    int? id,
    required String queryKey,
    required String venueKey,
    required String provider,
    String? externalId,
    required DateTime refreshedAt,
  }) : super._(
         id: id,
         queryKey: queryKey,
         venueKey: venueKey,
         provider: provider,
         externalId: externalId,
         refreshedAt: refreshedAt,
       );

  /// Returns a shallow copy of this [ExternalVenueCache]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExternalVenueCache copyWith({
    Object? id = _Undefined,
    String? queryKey,
    String? venueKey,
    String? provider,
    Object? externalId = _Undefined,
    DateTime? refreshedAt,
  }) {
    return ExternalVenueCache(
      id: id is int? ? id : this.id,
      queryKey: queryKey ?? this.queryKey,
      venueKey: venueKey ?? this.venueKey,
      provider: provider ?? this.provider,
      externalId: externalId is String? ? externalId : this.externalId,
      refreshedAt: refreshedAt ?? this.refreshedAt,
    );
  }
}
