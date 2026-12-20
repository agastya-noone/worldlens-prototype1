/// Lifecycle status of a [VenueEvent] evaluated against a point in time.
enum EventStatus {
  upcoming('Upcoming'),
  active('Happening now'),
  ended('Ended');

  const EventStatus(this.label);

  final String label;
}

/// Reusable event model for verified local venue events and backend feeds.
///
/// Clearly records [dataSource], [sourceUrl], [isVerified], and [isSampleData]
/// so UI layers can distinguish organizer-verified events from sample entries.
class VenueEvent {
  const VenueEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.venueId,
    required this.startTime,
    required this.endTime,
    required this.category,
    required this.dataSource,
    this.venueName,
    this.sourceUrl,
    this.registrationUrl,
    this.imageUrl,
    this.timeLabel,
    this.scheduleNotes = const [],
    this.isVerified = false,
    this.isSampleData = false,
  });

  final String id;
  final String title;
  final String description;
  final String venueId;
  final String? venueName;
  final DateTime startTime;
  final DateTime endTime;
  final String category;
  final String? sourceUrl;
  final String? registrationUrl;
  final String? imageUrl;
  final String? timeLabel;
  final List<String> scheduleNotes;
  final String dataSource;
  final bool isVerified;
  final bool isSampleData;

  /// True for seeded demonstration records that must be visibly labeled
  /// `DEMO PREVIEW` and never presented as officially verified.
  bool get isDemoPreview => isSampleData && !isVerified;

  bool isHappeningAt(DateTime instant) =>
      !instant.isBefore(startTime) && !instant.isAfter(endTime);

  bool isUpcomingAt(DateTime instant) => instant.isBefore(startTime);

  bool isEndedAt(DateTime instant) => instant.isAfter(endTime);

  EventStatus statusAt(DateTime instant) {
    if (isUpcomingAt(instant)) return EventStatus.upcoming;
    if (isEndedAt(instant)) return EventStatus.ended;
    return EventStatus.active;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'venueId': venueId,
        'venueName': venueName,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'category': category,
        'sourceUrl': sourceUrl,
        'registrationUrl': registrationUrl,
        'imageUrl': imageUrl,
        'timeLabel': timeLabel,
        'scheduleNotes': scheduleNotes,
        'dataSource': dataSource,
        'isVerified': isVerified,
        'isSampleData': isSampleData,
      };

  static VenueEvent? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final venueId = json['venueId'];
    final startRaw = json['startTime'];
    final endRaw = json['endTime'];
    final category = json['category'];
    final dataSource = json['dataSource'];

    if (id is! String ||
        title is! String ||
        description is! String ||
        venueId is! String ||
        startRaw is! String ||
        endRaw is! String ||
        category is! String ||
        dataSource is! String) {
      return null;
    }

    final start = DateTime.tryParse(startRaw);
    final end = DateTime.tryParse(endRaw);
    if (start == null || end == null) return null;

    return VenueEvent(
      id: id,
      title: title,
      description: description,
      venueId: venueId,
      venueName: json['venueName'] as String?,
      startTime: start,
      endTime: end,
      category: category,
      sourceUrl: json['sourceUrl'] as String?,
      registrationUrl: json['registrationUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      timeLabel: json['timeLabel'] as String?,
      scheduleNotes: (json['scheduleNotes'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      dataSource: dataSource,
      isVerified: (json['isVerified'] as bool?) ?? false,
      isSampleData: (json['isSampleData'] as bool?) ?? false,
    );
  }
}
