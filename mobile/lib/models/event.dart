import 'venue.dart';

enum EventStatus { happeningNow, upcoming }

class Organizer {
  const Organizer({
    required this.name,
    required this.role,
    required this.initials,
    required this.hostedCount,
    required this.bio,
  });

  final String name;
  final String role;
  final String initials;
  final int hostedCount;
  final String bio;
}

class WorldLensEvent {
  const WorldLensEvent({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.venueId,
    required this.category,
    required this.status,
    required this.featured,
    required this.imageAsset,
    required this.dateLabel,
    required this.timeRange,
    required this.doorsNote,
    required this.priceLabel,
    required this.priceAmount,
    required this.seatsLeft,
    required this.capacity,
    required this.description,
    required this.highlights,
    required this.organizer,
  });

  final String id;
  final String title;
  final String shortTitle;
  final String subtitle;
  final String venueId;
  final VenueCategory category;
  final EventStatus status;
  final bool featured;
  final String imageAsset;
  final String dateLabel;
  final String timeRange;
  final String doorsNote;
  final String priceLabel;
  final double priceAmount;
  final int seatsLeft;
  final int capacity;
  final String description;
  final List<String> highlights;
  final Organizer organizer;

  bool get isHappeningNow => status == EventStatus.happeningNow;
}
