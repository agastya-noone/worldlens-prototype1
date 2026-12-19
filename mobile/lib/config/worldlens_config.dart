/// Centralized non-secret application configuration.
///
/// Backend endpoints for future Serverpod deployment can be supplied via
/// `--dart-define=WORLDLENS_API_URL=...` without hardcoding endpoints or secrets
/// inside UI widgets or source files.
abstract final class WorldLensConfig {
  static const String overpassEndpoint = String.fromEnvironment(
    'WORLDLENS_OVERPASS_URL',
    defaultValue: 'https://overpass-api.de/api/interpreter',
  );

  /// Bounded list of alternative public Overpass API mirrors used sequentially
  /// if the primary endpoint times out or returns a transient server error.
  static const List<String> overpassFallbackEndpoints = [
    'https://overpass.kumi.systems/api/interpreter',
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  ];

  /// Optional Geoapify Places API key supplied at build time via
  /// `--dart-define=GEOAPIFY_API_KEY=...`. Never hardcode secrets here.
  /// When empty, WorldLens automatically uses Overpass without requiring a key.
  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
    defaultValue: '',
  );

  static const String geoapifyPlacesEndpoint = String.fromEnvironment(
    'WORLDLENS_GEOAPIFY_URL',
    defaultValue: 'https://api.geoapify.com/v2/places',
  );

  static const String serverpodApiUrl = String.fromEnvironment(
    'WORLDLENS_API_URL',
    defaultValue: 'https://worldlens-backend.api.serverpod.space/',
  );

  /// Strict maximum duration allowed for live backend venue-intelligence reads
  /// before silently falling back to local verified records.
  static const Duration backendReadTimeout = Duration(seconds: 3);

  static const int defaultSearchRadiusMeters = 1000;
  static const double defaultHorizontalFovDegrees = 64.0;
  static const String appUserAgent =
      'WorldLens/1.0 (Android; OpenStreetMap Overpass Discovery)';
}
