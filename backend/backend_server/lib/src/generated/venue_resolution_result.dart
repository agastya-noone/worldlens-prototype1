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
import 'package:backend_server/src/generated/protocol.dart' as _ij04tvhs;
import 'package:serverpod/serverpod.dart' as _is;
import 'venue.dart' as _in4rmfby;

abstract class VenueResolutionResult
    implements _is.SerializableModel, _is.ProtocolSerialization {
  VenueResolutionResult._({
    required this.status,
    this.venue,
    this.matchedAlias,
    this.message,
    this.source,
  });

  factory VenueResolutionResult({
    required String status,
    _in4rmfby.Venue? venue,
    String? matchedAlias,
    String? message,
    String? source,
  }) = _VenueResolutionResultImpl;

  factory VenueResolutionResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return VenueResolutionResult(
      status: jsonSerialization['status'] as String,
      venue: jsonSerialization['venue'] == null
          ? null
          : _ij04tvhs.Protocol().deserialize<_in4rmfby.Venue>(
              jsonSerialization['venue'],
            ),
      matchedAlias: jsonSerialization['matchedAlias'] as String?,
      message: jsonSerialization['message'] as String?,
      source: jsonSerialization['source'] as String?,
    );
  }

  String status;

  _in4rmfby.Venue? venue;

  String? matchedAlias;

  String? message;

  String? source;

  /// Returns a shallow copy of this [VenueResolutionResult]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  VenueResolutionResult copyWith({
    String? status,
    _in4rmfby.Venue? venue = const _UndefinedVenueResolutionResult$venue(),
    String? matchedAlias,
    String? message,
    String? source,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueResolutionResult',
      'status': status,
      if (venue != null) 'venue': venue?.toJson(),
      if (matchedAlias != null) 'matchedAlias': matchedAlias,
      if (message != null) 'message': message,
      if (source != null) 'source': source,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueResolutionResult',
      'status': status,
      if (venue != null) 'venue': venue?.toJsonForProtocol(),
      if (matchedAlias != null) 'matchedAlias': matchedAlias,
      if (message != null) 'message': message,
      if (source != null) 'source': source,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedVenueResolutionResult$venue extends _is.UndefinedSentinel
    implements _in4rmfby.Venue {
  const _UndefinedVenueResolutionResult$venue();
}

class _VenueResolutionResultImpl extends VenueResolutionResult {
  _VenueResolutionResultImpl({
    required String status,
    _in4rmfby.Venue? venue,
    String? matchedAlias,
    String? message,
    String? source,
  }) : super._(
         status: status,
         venue: venue,
         matchedAlias: matchedAlias,
         message: message,
         source: source,
       );

  /// Returns a shallow copy of this [VenueResolutionResult]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  VenueResolutionResult copyWith({
    String? status,
    _in4rmfby.Venue? venue = const _UndefinedVenueResolutionResult$venue(),
    Object? matchedAlias = _Undefined,
    Object? message = _Undefined,
    Object? source = _Undefined,
  }) {
    return VenueResolutionResult(
      status: status ?? this.status,
      venue: venue is _is.UndefinedSentinel ? this.venue?.copyWith() : venue,
      matchedAlias: matchedAlias is String? ? matchedAlias : this.matchedAlias,
      message: message is String? ? message : this.message,
      source: source is String? ? source : this.source,
    );
  }
}
