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

abstract class ExternalEventCache
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ExternalEventCache._({
    this.id,
    required this.venueKey,
    required this.payload,
    required this.refreshedAt,
  });

  factory ExternalEventCache({
    int? id,
    required String venueKey,
    required String payload,
    required DateTime refreshedAt,
  }) = _ExternalEventCacheImpl;

  factory ExternalEventCache.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExternalEventCache(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      payload: jsonSerialization['payload'] as String,
      refreshedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['refreshedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String venueKey;

  String payload;

  DateTime refreshedAt;

  /// Returns a shallow copy of this [ExternalEventCache]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExternalEventCache copyWith({
    int? id,
    String? venueKey,
    String? payload,
    DateTime? refreshedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExternalEventCache',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'payload': payload,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExternalEventCache',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'payload': payload,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExternalEventCacheImpl extends ExternalEventCache {
  _ExternalEventCacheImpl({
    int? id,
    required String venueKey,
    required String payload,
    required DateTime refreshedAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         payload: payload,
         refreshedAt: refreshedAt,
       );

  /// Returns a shallow copy of this [ExternalEventCache]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExternalEventCache copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? payload,
    DateTime? refreshedAt,
  }) {
    return ExternalEventCache(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      payload: payload ?? this.payload,
      refreshedAt: refreshedAt ?? this.refreshedAt,
    );
  }
}
