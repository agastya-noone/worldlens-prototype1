import '../config/worldlens_config.dart';

/// Locally persisted user preferences (migrates to Serverpod user profile later).
class UserPreferences {
  const UserPreferences({
    this.displayName = defaultDisplayName,
    this.defaultRadiusMeters = WorldLensConfig.defaultSearchRadiusMeters,
    this.directionalFovDegrees = WorldLensConfig.defaultHorizontalFovDegrees,
  });

  static const String defaultDisplayName = 'WorldLens Explorer';

  final String displayName;
  final int defaultRadiusMeters;
  final double directionalFovDegrees;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'WL';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserPreferences copyWith({
    String? displayName,
    int? defaultRadiusMeters,
    double? directionalFovDegrees,
  }) {
    return UserPreferences(
      displayName: displayName ?? this.displayName,
      defaultRadiusMeters: defaultRadiusMeters ?? this.defaultRadiusMeters,
      directionalFovDegrees:
          directionalFovDegrees ?? this.directionalFovDegrees,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'displayName': displayName,
        'defaultRadiusMeters': defaultRadiusMeters,
        'directionalFovDegrees': directionalFovDegrees,
      };

  static UserPreferences fromJson(Map<String, dynamic> json) {
    final rawName = (json['displayName'] as String?)?.trim();
    final rawRadius = json['defaultRadiusMeters'];
    final rawFov = json['directionalFovDegrees'];

    return UserPreferences(
      displayName: rawName != null && rawName.isNotEmpty
          ? rawName
          : defaultDisplayName,
      defaultRadiusMeters:
          rawRadius is int ? rawRadius.clamp(250, 50000) : WorldLensConfig.defaultSearchRadiusMeters,
      directionalFovDegrees: rawFov is num
          ? rawFov.toDouble().clamp(30.0, 110.0)
          : WorldLensConfig.defaultHorizontalFovDegrees,
    );
  }
}
