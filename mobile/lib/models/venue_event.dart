/// Reusable event model for verified local venue events and backend feeds.
///
/// Clearly records [dataSource] and [isSampleData] so UI layers can distinguish
/// real backend/provider events from sample prototype entries.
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
    this.registrationUrl,
    this.imageUrl,
    this.isSampleData = false,
  });

  final String id;
  final String title;
  final String description;
  final String venueId;
  final DateTime startTime;
  final DateTime endTime;
  final String category;
  final String? registrationUrl;
  final String? imageUrl;
  final String dataSource;
  final bool isSampleData;

  bool isHappeningAt(DateTime instant) =>
      !instant.isBefore(startTime) && !instant.isAfter(endTime);

  bool isUpcomingAt(DateTime instant) => instant.isBefore(startTime);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'venueId': venueId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'category': category,
        'registrationUrl': registrationUrl,
        'imageUrl': imageUrl,
        'dataSource': dataSource,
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
      startTime: start,
      endTime: end,
      category: category,
      registrationUrl: json['registrationUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      dataSource: dataSource,
      isSampleData: (json['isSampleData'] as bool?) ?? false,
    );
  }
}
