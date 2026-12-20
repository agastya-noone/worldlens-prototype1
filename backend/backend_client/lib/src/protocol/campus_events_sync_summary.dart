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
import 'venue_event_sync_result.dart' as _irph9jvr;

abstract class CampusEventsSyncSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusEventsSyncSummary._({
    required this.venuesAttempted,
    required this.venuesSucceeded,
    required this.totalAdded,
    required this.totalUpdated,
    required this.results,
    required this.syncedAt,
  });

  factory CampusEventsSyncSummary({
    required int venuesAttempted,
    required int venuesSucceeded,
    required int totalAdded,
    required int totalUpdated,
    required List<_irph9jvr.VenueEventSyncResult> results,
    required DateTime syncedAt,
  }) = _CampusEventsSyncSummaryImpl;

  factory CampusEventsSyncSummary.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CampusEventsSyncSummary(
      venuesAttempted: jsonSerialization['venuesAttempted'] as int,
      venuesSucceeded: jsonSerialization['venuesSucceeded'] as int,
      totalAdded: jsonSerialization['totalAdded'] as int,
      totalUpdated: jsonSerialization['totalUpdated'] as int,
      results: _i4cn93tr.Protocol()
          .deserialize<List<_irph9jvr.VenueEventSyncResult>>(
            jsonSerialization['results'],
          ),
      syncedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['syncedAt'],
      ),
    );
  }

  int venuesAttempted;

  int venuesSucceeded;

  int totalAdded;

  int totalUpdated;

  List<_irph9jvr.VenueEventSyncResult> results;

  DateTime syncedAt;

  /// Returns a shallow copy of this [CampusEventsSyncSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusEventsSyncSummary copyWith({
    int? venuesAttempted,
    int? venuesSucceeded,
    int? totalAdded,
    int? totalUpdated,
    List<_irph9jvr.VenueEventSyncResult>? results,
    DateTime? syncedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusEventsSyncSummary',
      'venuesAttempted': venuesAttempted,
      'venuesSucceeded': venuesSucceeded,
      'totalAdded': totalAdded,
      'totalUpdated': totalUpdated,
      'results': results.toJson(valueToJson: (v) => v.toJson()),
      'syncedAt': syncedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusEventsSyncSummary',
      'venuesAttempted': venuesAttempted,
      'venuesSucceeded': venuesSucceeded,
      'totalAdded': totalAdded,
      'totalUpdated': totalUpdated,
      'results': results.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'syncedAt': syncedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CampusEventsSyncSummaryImpl extends CampusEventsSyncSummary {
  _CampusEventsSyncSummaryImpl({
    required int venuesAttempted,
    required int venuesSucceeded,
    required int totalAdded,
    required int totalUpdated,
    required List<_irph9jvr.VenueEventSyncResult> results,
    required DateTime syncedAt,
  }) : super._(
         venuesAttempted: venuesAttempted,
         venuesSucceeded: venuesSucceeded,
         totalAdded: totalAdded,
         totalUpdated: totalUpdated,
         results: results,
         syncedAt: syncedAt,
       );

  /// Returns a shallow copy of this [CampusEventsSyncSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusEventsSyncSummary copyWith({
    int? venuesAttempted,
    int? venuesSucceeded,
    int? totalAdded,
    int? totalUpdated,
    List<_irph9jvr.VenueEventSyncResult>? results,
    DateTime? syncedAt,
  }) {
    return CampusEventsSyncSummary(
      venuesAttempted: venuesAttempted ?? this.venuesAttempted,
      venuesSucceeded: venuesSucceeded ?? this.venuesSucceeded,
      totalAdded: totalAdded ?? this.totalAdded,
      totalUpdated: totalUpdated ?? this.totalUpdated,
      results: results ?? this.results.map((e0) => e0.copyWith()).toList(),
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }
}
