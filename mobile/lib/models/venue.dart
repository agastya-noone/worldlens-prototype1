enum VenueCategory {
  all('All'),
  cafe('Cafe'),
  cinema('Cinema'),
  mall('Mall'),
  campus('Campus'),
  office('Office');

  const VenueCategory(this.label);

  final String label;
}

enum CameraDepth { near, mid, far }

class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.neighborhood,
    required this.distanceMeters,
    required this.walkMinutes,
    required this.hours,
    required this.mapX,
    required this.mapY,
    required this.activeEventsCount,
    required this.vibeNote,
    this.cameraX,
    this.cameraY,
    this.cameraDepth,
  });

  final String id;
  final String name;
  final VenueCategory category;
  final String address;
  final String neighborhood;
  final int distanceMeters;
  final int walkMinutes;
  final String hours;
  final double mapX;
  final double mapY;
  final double? cameraX;
  final double? cameraY;
  final CameraDepth? cameraDepth;
  final int activeEventsCount;
  final String vibeNote;
}
