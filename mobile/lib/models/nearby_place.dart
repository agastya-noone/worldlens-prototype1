/// Normalized discovery categories mapped strictly from OpenStreetMap tags
/// (or future backend categories).
enum NearbyPlaceCategory {
  all('All'),
  cafe('Cafes'),
  restaurant('Restaurants'),
  shopping('Shopping'),
  convenience('Convenience'),
  mall('Malls'),
  cinema('Cinema'),
  entertainment('Entertainment'),
  park('Parks'),
  attraction('Attractions'),
  education('Education'),
  other('Other');

  const NearbyPlaceCategory(this.label);

  final String label;

  static NearbyPlaceCategory fromName(String? value) {
    if (value == null) return NearbyPlaceCategory.other;
    for (final item in NearbyPlaceCategory.values) {
      if (item.name == value) return item;
    }
    return NearbyPlaceCategory.other;
  }
}

/// Real-world nearby place discovered from a live provider (initially
/// OpenStreetMap via the Overpass API).
///
/// Missing fields stay `null` rather than being invented or mocked.
class NearbyPlace {
  const NearbyPlace({
    required this.id,
    required this.osmType,
    this.osmId,
    required this.name,
    required this.category,
    required this.rawCategoryLabel,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    required this.bearingDegrees,
    this.description,
    this.address,
    this.openingHours,
    this.cuisine,
    this.website,
    this.phone,
    this.wheelchair,
    this.sourceAttribution = 'OpenStreetMap',
    this.aliases = const [],
    this.isVerified = false,
    this.rating,
    this.userRatingCount,
    this.googleMapsUri,
    this.provider = 'osm',
    this.providerPlaceId,
  });

  final String id;
  final String osmType;
  final int? osmId;
  final String name;
  final NearbyPlaceCategory category;
  final String rawCategoryLabel;
  final double latitude;
  final double longitude;
  final double distanceMeters;
  final double bearingDegrees;
  final String? description;
  final String? address;
  final String? openingHours;
  final String? cuisine;
  final String? website;
  final String? phone;
  final String? wheelchair;
  final String sourceAttribution;
  final List<String> aliases;
  final bool isVerified;
  final double? rating;
  final int? userRatingCount;
  final String? googleMapsUri;
  final String provider;
  final String? providerPlaceId;

  bool get hasVerifiedDetails =>
      description != null ||
      address != null ||
      openingHours != null ||
      cuisine != null ||
      website != null ||
      phone != null;

  NearbyPlace copyWith({
    double? distanceMeters,
    double? bearingDegrees,
    String? name,
    String? description,
    String? address,
    String? website,
    String? sourceAttribution,
    List<String>? aliases,
    bool? isVerified,
    double? rating,
    int? userRatingCount,
    String? googleMapsUri,
  }) {
    return NearbyPlace(
      id: id,
      osmType: osmType,
      osmId: osmId,
      name: name ?? this.name,
      category: category,
      rawCategoryLabel: rawCategoryLabel,
      latitude: latitude,
      longitude: longitude,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      bearingDegrees: bearingDegrees ?? this.bearingDegrees,
      description: description ?? this.description,
      address: address ?? this.address,
      openingHours: openingHours,
      cuisine: cuisine,
      website: website ?? this.website,
      phone: phone,
      wheelchair: wheelchair,
      sourceAttribution: sourceAttribution ?? this.sourceAttribution,
      aliases: aliases ?? this.aliases,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      userRatingCount: userRatingCount ?? this.userRatingCount,
      googleMapsUri: googleMapsUri ?? this.googleMapsUri,
      provider: provider,
      providerPlaceId: providerPlaceId,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'osmType': osmType,
      'osmId': osmId,
      'name': name,
      'category': category.name,
      'rawCategoryLabel': rawCategoryLabel,
      'latitude': latitude,
      'longitude': longitude,
      'distanceMeters': distanceMeters,
      'bearingDegrees': bearingDegrees,
      'description': description,
      'address': address,
      'openingHours': openingHours,
      'cuisine': cuisine,
      'website': website,
      'phone': phone,
      'wheelchair': wheelchair,
      'sourceAttribution': sourceAttribution,
      'aliases': aliases,
      'isVerified': isVerified,
      'rating': rating,
      'userRatingCount': userRatingCount,
      'googleMapsUri': googleMapsUri,
      'provider': provider,
      'providerPlaceId': providerPlaceId,
    };
  }

  static NearbyPlace? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final osmType = json['osmType'];
    final osmId = json['osmId'];
    final name = json['name'];
    final lat = json['latitude'];
    final lon = json['longitude'];

    if (id is! String ||
        osmType is! String ||
        name is! String ||
        lat is! num ||
        lon is! num) {
      return null;
    }

    return NearbyPlace(
      id: id,
      osmType: osmType,
      osmId: osmId is int ? osmId : null,
      name: name,
      category: NearbyPlaceCategory.fromName(json['category'] as String?),
      rawCategoryLabel: (json['rawCategoryLabel'] as String?) ?? 'Venue',
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble() ?? 0.0,
      bearingDegrees: (json['bearingDegrees'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String?,
      address: json['address'] as String?,
      openingHours: json['openingHours'] as String?,
      cuisine: json['cuisine'] as String?,
      website: json['website'] as String?,
      phone: json['phone'] as String?,
      wheelchair: json['wheelchair'] as String?,
      sourceAttribution:
          (json['sourceAttribution'] as String?) ?? 'OpenStreetMap',
      aliases: (json['aliases'] is List)
          ? (json['aliases'] as List).whereType<String>().toList()
          : const [],
      isVerified: (json['isVerified'] as bool?) ?? false,
      rating: (json['rating'] as num?)?.toDouble(),
      userRatingCount: (json['userRatingCount'] as num?)?.toInt(),
      googleMapsUri: json['googleMapsUri'] as String?,
      provider: (json['provider'] as String?) ??
          (osmType == 'node' || osmType == 'way' || osmType == 'relation'
              ? 'osm'
              : osmType),
      providerPlaceId: json['providerPlaceId'] as String?,
    );
  }
}
