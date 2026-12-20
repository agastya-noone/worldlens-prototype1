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

abstract class Venue
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Venue._({
    this.id,
    required this.venueKey,
    required this.canonicalName,
    required this.aliases,
    required this.category,
    this.address,
    required this.latitude,
    required this.longitude,
    this.website,
    this.description,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Venue({
    int? id,
    required String venueKey,
    required String canonicalName,
    required List<String> aliases,
    required String category,
    String? address,
    required double latitude,
    required double longitude,
    String? website,
    String? description,
    required bool isVerified,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _VenueImpl;

  factory Venue.fromJson(Map<String, dynamic> jsonSerialization) {
    return Venue(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      canonicalName: jsonSerialization['canonicalName'] as String,
      aliases: _i4cn93tr.Protocol().deserialize<List<String>>(
        jsonSerialization['aliases'],
      ),
      category: jsonSerialization['category'] as String,
      address: jsonSerialization['address'] as String?,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      website: jsonSerialization['website'] as String?,
      description: jsonSerialization['description'] as String?,
      isVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isVerified'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String venueKey;

  String canonicalName;

  List<String> aliases;

  String category;

  String? address;

  double latitude;

  double longitude;

  String? website;

  String? description;

  bool isVerified;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Venue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Venue copyWith({
    int? id,
    String? venueKey,
    String? canonicalName,
    List<String>? aliases,
    String? category,
    String? address,
    double? latitude,
    double? longitude,
    String? website,
    String? description,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Venue',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'canonicalName': canonicalName,
      'aliases': aliases.toJson(),
      'category': category,
      if (address != null) 'address': address,
      'latitude': latitude,
      'longitude': longitude,
      if (website != null) 'website': website,
      if (description != null) 'description': description,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Venue',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'canonicalName': canonicalName,
      'aliases': aliases.toJson(),
      'category': category,
      if (address != null) 'address': address,
      'latitude': latitude,
      'longitude': longitude,
      if (website != null) 'website': website,
      if (description != null) 'description': description,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueImpl extends Venue {
  _VenueImpl({
    int? id,
    required String venueKey,
    required String canonicalName,
    required List<String> aliases,
    required String category,
    String? address,
    required double latitude,
    required double longitude,
    String? website,
    String? description,
    required bool isVerified,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         canonicalName: canonicalName,
         aliases: aliases,
         category: category,
         address: address,
         latitude: latitude,
         longitude: longitude,
         website: website,
         description: description,
         isVerified: isVerified,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Venue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Venue copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? canonicalName,
    List<String>? aliases,
    String? category,
    Object? address = _Undefined,
    double? latitude,
    double? longitude,
    Object? website = _Undefined,
    Object? description = _Undefined,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Venue(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      canonicalName: canonicalName ?? this.canonicalName,
      aliases: aliases ?? this.aliases.map((e0) => e0).toList(),
      category: category ?? this.category,
      address: address is String? ? address : this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      website: website is String? ? website : this.website,
      description: description is String? ? description : this.description,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
