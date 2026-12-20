import '../models/nearby_place.dart';
import '../places/geo_math.dart';

/// Verified campus or landmark identity record combining OpenStreetMap IDs
/// with official institutional metadata and known signage aliases.
class VerifiedVenueRecord {
  const VerifiedVenueRecord({
    required this.id,
    required this.osmType,
    required this.osmId,
    required this.officialName,
    required this.category,
    required this.rawCategoryLabel,
    required this.latitude,
    required this.longitude,
    required this.geofenceRadiusMeters,
    required this.aliases,
    this.linkedOsmIds = const [],
    this.website,
    this.address,
    this.description,
    this.sourceAttribution = 'OpenStreetMap & Official Venue Record',
    this.isVerified = true,
  });

  /// Canonical venue ID (e.g. `osm:way:738246507`).
  final String id;
  final String osmType;
  final int osmId;
  final String officialName;
  final NearbyPlaceCategory category;
  final String rawCategoryLabel;
  final double latitude;
  final double longitude;
  final double geofenceRadiusMeters;
  final List<String> aliases;
  final List<String> linkedOsmIds;
  final String? website;
  final String? address;
  final String? description;
  final String sourceAttribution;
  final bool isVerified;

  /// All OSM IDs (canonical + linked buildings such as auditoriums) that belong
  /// to this venue identity.
  Set<String> get allVenueIds => {id, ...linkedOsmIds};

  bool matchesVenueId(String venueId) =>
      venueId == id || linkedOsmIds.contains(venueId);

  /// Projects this verified record into a [NearbyPlace] relative to the user's
  /// real GPS coordinates.
  NearbyPlace toNearbyPlace({
    required double userLatitude,
    required double userLongitude,
  }) {
    return NearbyPlace(
      id: id,
      osmType: osmType,
      osmId: osmId,
      name: officialName,
      category: category,
      rawCategoryLabel: rawCategoryLabel,
      latitude: latitude,
      longitude: longitude,
      distanceMeters: GeoMath.distanceMeters(
        userLatitude,
        userLongitude,
        latitude,
        longitude,
      ),
      bearingDegrees: GeoMath.bearingDegrees(
        userLatitude,
        userLongitude,
        latitude,
        longitude,
      ),
      description: description,
      address: address,
      website: website,
      sourceAttribution: sourceAttribution,
      aliases: aliases,
      isVerified: isVerified,
    );
  }
}

/// Registry of verified venue identities so WorldLens can reliably recognize
/// key campuses, resolve aliases (e.g. campus & auditorium OSM ways), and avoid
/// depending exclusively on a single public Overpass mirror.
class VerifiedVenueCatalog {
  const VerifiedVenueCatalog({this.venues = defaultVerifiedVenues});

  final List<VerifiedVenueRecord> venues;

  static const String cmrtcCanonicalId = 'osm:way:738246507';
  static const String cmrtcAuditoriumId = 'osm:way:738247041';
  static const String cbitCanonicalId = 'verified:cbit-hyderabad';
  static const String jntuhCanonicalId = 'verified:jntuh-hyderabad';
  static const String vnrVjietCanonicalId = 'verified:vnrvjiet-hyderabad';
  static const String iitBombayCanonicalId = 'verified:iit-bombay';

  static const VerifiedVenueRecord cmrTechnicalCampus = VerifiedVenueRecord(
    id: cmrtcCanonicalId,
    osmType: 'way',
    osmId: 738246507,
    officialName: 'CMR Technical Campus',
    category: NearbyPlaceCategory.education,
    rawCategoryLabel: 'College',
    latitude: 17.59713,
    longitude: 78.48622,
    geofenceRadiusMeters: 220.0,
    linkedOsmIds: [cmrtcCanonicalId, cmrtcAuditoriumId],
    website: 'https://cmrtc.ac.in/',
    address: 'Kandlakoya, Medchal Road, Hyderabad, Telangana',
    description: 'Engineering college campus in Kandlakoya, Hyderabad. Verified campus identity linked with OpenStreetMap way 738246507 and auditorium way 738247041.',
    aliases: [
      'CMR Technical Campus',
      'CMRTC',
      'CMR College Technical Campus',
      'CMR College Techinical campus',
      'CMR Technical Campus Auditorium',
      "YUGMORA '26",
      'YUGMORA 26',
    ],
    sourceAttribution: 'OpenStreetMap & Official Campus Record (cmrtc.ac.in)',
  );

  static const VerifiedVenueRecord cbit = VerifiedVenueRecord(
    id: cbitCanonicalId,
    osmType: 'verified',
    osmId: 0,
    officialName: 'Chaitanya Bharathi Institute of Technology',
    category: NearbyPlaceCategory.education,
    rawCategoryLabel: 'Engineering College',
    latitude: 17.390614,
    longitude: 78.3181,
    geofenceRadiusMeters: 250.0,
    website: 'https://www.cbit.ac.in',
    address: 'Gandipet, Hyderabad, Telangana 500075, India',
    description:
        'Autonomous engineering institute located at Gandipet, Hyderabad.',
    aliases: [
      'CBIT',
      'Chaitanya Bharathi',
      'Chaitanya Bharathi Institute of Technology',
      'CBIT Hyderabad',
    ],
    sourceAttribution: 'Official Campus Record (cbit.ac.in)',
  );

  static const VerifiedVenueRecord jntuh = VerifiedVenueRecord(
    id: jntuhCanonicalId,
    osmType: 'verified',
    osmId: 0,
    officialName: 'Jawaharlal Nehru Technological University Hyderabad',
    category: NearbyPlaceCategory.education,
    rawCategoryLabel: 'University',
    latitude: 17.49665,
    longitude: 78.39252,
    geofenceRadiusMeters: 300.0,
    website: 'https://jntuh.ac.in',
    address: 'Kukatpally, Hyderabad, Telangana 500085, India',
    description:
        'Public technological university campus in Kukatpally, Hyderabad.',
    aliases: [
      'JNTUH',
      'JNTU Hyderabad',
      'Jawaharlal Nehru Technological University Hyderabad',
      'JNTU',
    ],
    sourceAttribution: 'Official Campus Record (jntuh.ac.in)',
  );

  static const VerifiedVenueRecord vnrVjiet = VerifiedVenueRecord(
    id: vnrVjietCanonicalId,
    osmType: 'verified',
    osmId: 0,
    officialName: 'VNR Vignana Jyothi Institute of Engineering and Technology',
    category: NearbyPlaceCategory.education,
    rawCategoryLabel: 'Engineering College',
    latitude: 17.5384,
    longitude: 78.3850,
    geofenceRadiusMeters: 250.0,
    website: 'https://www.vnrvjiet.ac.in',
    address: 'Vignana Jyothi Nagar, Pragathi Nagar, Nizampet (S.O.), Bachupally, Hyderabad, Telangana 500090, India',
    description:
        'Autonomous engineering institute located in Bachupally, Hyderabad.',
    aliases: [
      'VNR',
      'VNRVJIET',
      'VNR VJIET',
      'Vignana Jyothi Institute of Engineering and Technology',
    ],
    sourceAttribution: 'Official Campus Record (vnrvjiet.ac.in)',
  );

  static const VerifiedVenueRecord iitBombay = VerifiedVenueRecord(
    id: iitBombayCanonicalId,
    osmType: 'verified',
    osmId: 0,
    officialName: 'Indian Institute of Technology Bombay',
    category: NearbyPlaceCategory.education,
    rawCategoryLabel: 'Institute',
    latitude: 19.1316,
    longitude: 72.9176,
    geofenceRadiusMeters: 500.0,
    website: 'https://www.iitb.ac.in',
    address: 'Powai, Mumbai, Maharashtra, India',
    description: 'Public research university and institute of technology in Powai, Mumbai.',
    aliases: ['IITB', 'IIT Bombay', 'Indian Institute of Technology Bombay'],
    sourceAttribution: 'Official Campus Record (iitb.ac.in)',
  );

  static const List<VerifiedVenueRecord> defaultVerifiedVenues = [
    cmrTechnicalCampus,
    cbit,
    jntuh,
    vnrVjiet,
    iitBombay,
  ];

  /// Maps a linked OSM ID (such as the auditorium) or exact alias name to its
  /// canonical [VerifiedVenueRecord], if known.
  VerifiedVenueRecord? findById(String venueId) {
    for (final venue in venues) {
      if (venue.matchesVenueId(venueId)) {
        return venue;
      }
    }
    return null;
  }

  /// Resolves a linked venue ID (e.g. `osm:way:738247041`) to its canonical
  /// campus ID (`osm:way:738246507`). Returns [venueId] unchanged if unknown.
  String resolveCanonicalVenueId(String venueId) {
    return findById(venueId)?.id ?? venueId;
  }

  /// Finds a verified venue whose official name or aliases match [name].
  VerifiedVenueRecord? findByExactNameOrAlias(String name) {
    final normalized = normalizeText(name);
    if (normalized.isEmpty) return null;

    for (final venue in venues) {
      if (normalizeText(venue.officialName) == normalized) {
        return venue;
      }
      for (final alias in venue.aliases) {
        if (normalizeText(alias) == normalized) {
          return venue;
        }
      }
    }
    return null;
  }

  /// Enriches a discovered OSM [NearbyPlace] with verified campus metadata
  /// while preserving its original OSM identity (`id`, `osmType`, `osmId`),
  /// coordinates, and attribution tags.
  NearbyPlace enrichPlace(NearbyPlace place) {
    final match = findById(place.id) ?? findByExactNameOrAlias(place.name);
    if (match == null) return place;

    final isCanonical = place.id == match.id;
    return place.copyWith(
      name: isCanonical ? match.officialName : place.name,
      description: place.description ?? match.description,
      address: place.address ?? match.address,
      website: place.website ?? match.website,
      aliases: match.aliases,
      isVerified: true,
      sourceAttribution: place.sourceAttribution.contains('Official')
          ? place.sourceAttribution
          : match.sourceAttribution,
    );
  }

  /// Merges verified venues within [maxRadiusMeters] into a list of discovered
  /// places (preserving live OSM records when already present) and strictly
  /// enforces `distanceMeters <= maxRadiusMeters`.
  List<NearbyPlace> mergeIntoPlaces(
    List<NearbyPlace> discovered, {
    required double userLatitude,
    required double userLongitude,
    required int maxRadiusMeters,
  }) {
    final enriched = <NearbyPlace>[];
    final presentIds = <String>{};

    for (final raw in discovered) {
      final place = enrichPlace(raw);
      if (place.distanceMeters <= maxRadiusMeters) {
        enriched.add(place);
        presentIds.add(place.id);
      }
    }

    for (final record in venues) {
      if (presentIds.contains(record.id)) continue;
      final projected = record.toNearbyPlace(
        userLatitude: userLatitude,
        userLongitude: userLongitude,
      );
      if (projected.distanceMeters <= maxRadiusMeters) {
        enriched.add(projected);
        presentIds.add(record.id);
      }
    }

    enriched.sort((a, b) {
      final distCompare = a.distanceMeters.compareTo(b.distanceMeters);
      if (distCompare != 0) return distCompare;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return enriched;
  }

  static String normalizeText(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
