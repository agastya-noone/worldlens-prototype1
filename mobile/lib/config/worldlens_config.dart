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

  static const String serverpodApiUrl = String.fromEnvironment(
    'WORLDLENS_API_URL',
    defaultValue: '',
  );

  static const int defaultSearchRadiusMeters = 1000;
  static const double defaultHorizontalFovDegrees = 64.0;
  static const String appUserAgent =
      'WorldLens/1.0 (Android; OpenStreetMap Overpass Discovery)';
}
