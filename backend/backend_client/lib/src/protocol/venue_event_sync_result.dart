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

abstract class VenueEventSyncResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VenueEventSyncResult._({
    required this.venueKey,
    required this.sourceUrl,
    required this.status,
    required this.eventsFound,
    required this.eventsAdded,
    required this.eventsUpdated,
    required this.eventsSkippedVerified,
    this.errorMessage,
    required this.syncedAt,
  });

  factory VenueEventSyncResult({
    required String venueKey,
    required String sourceUrl,
    required String status,
    required int eventsFound,
    required int eventsAdded,
    required int eventsUpdated,
    required int eventsSkippedVerified,
    String? errorMessage,
    required DateTime syncedAt,
  }) = _VenueEventSyncResultImpl;

  factory VenueEventSyncResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return VenueEventSyncResult(
      venueKey: jsonSerialization['venueKey'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      status: jsonSerialization['status'] as String,
      eventsFound: jsonSerialization['eventsFound'] as int,
      eventsAdded: jsonSerialization['eventsAdded'] as int,
      eventsUpdated: jsonSerialization['eventsUpdated'] as int,
      eventsSkippedVerified: jsonSerialization['eventsSkippedVerified'] as int,
      errorMessage: jsonSerialization['errorMessage'] as String?,
      syncedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['syncedAt'],
      ),
    );
  }

  String venueKey;

  String sourceUrl;

  String status;

  int eventsFound;

  int eventsAdded;

  int eventsUpdated;

  int eventsSkippedVerified;

  String? errorMessage;

  DateTime syncedAt;

  /// Returns a shallow copy of this [VenueEventSyncResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VenueEventSyncResult copyWith({
    String? venueKey,
    String? sourceUrl,
    String? status,
    int? eventsFound,
    int? eventsAdded,
    int? eventsUpdated,
    int? eventsSkippedVerified,
    String? errorMessage,
    DateTime? syncedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueEventSyncResult',
      'venueKey': venueKey,
      'sourceUrl': sourceUrl,
      'status': status,
      'eventsFound': eventsFound,
      'eventsAdded': eventsAdded,
      'eventsUpdated': eventsUpdated,
      'eventsSkippedVerified': eventsSkippedVerified,
      if (errorMessage != null) 'errorMessage': errorMessage,
      'syncedAt': syncedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueEventSyncResult',
      'venueKey': venueKey,
      'sourceUrl': sourceUrl,
      'status': status,
      'eventsFound': eventsFound,
      'eventsAdded': eventsAdded,
      'eventsUpdated': eventsUpdated,
      'eventsSkippedVerified': eventsSkippedVerified,
      if (errorMessage != null) 'errorMessage': errorMessage,
      'syncedAt': syncedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueEventSyncResultImpl extends VenueEventSyncResult {
  _VenueEventSyncResultImpl({
    required String venueKey,
    required String sourceUrl,
    required String status,
    required int eventsFound,
    required int eventsAdded,
    required int eventsUpdated,
    required int eventsSkippedVerified,
    String? errorMessage,
    required DateTime syncedAt,
  }) : super._(
         venueKey: venueKey,
         sourceUrl: sourceUrl,
         status: status,
         eventsFound: eventsFound,
         eventsAdded: eventsAdded,
         eventsUpdated: eventsUpdated,
         eventsSkippedVerified: eventsSkippedVerified,
         errorMessage: errorMessage,
         syncedAt: syncedAt,
       );

  /// Returns a shallow copy of this [VenueEventSyncResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VenueEventSyncResult copyWith({
    String? venueKey,
    String? sourceUrl,
    String? status,
    int? eventsFound,
    int? eventsAdded,
    int? eventsUpdated,
    int? eventsSkippedVerified,
    Object? errorMessage = _Undefined,
    DateTime? syncedAt,
  }) {
    return VenueEventSyncResult(
      venueKey: venueKey ?? this.venueKey,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      status: status ?? this.status,
      eventsFound: eventsFound ?? this.eventsFound,
      eventsAdded: eventsAdded ?? this.eventsAdded,
      eventsUpdated: eventsUpdated ?? this.eventsUpdated,
      eventsSkippedVerified:
          eventsSkippedVerified ?? this.eventsSkippedVerified,
      errorMessage: errorMessage is String? ? errorMessage : this.errorMessage,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }
}
