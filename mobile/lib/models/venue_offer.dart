/// Reusable offer/promotion model for verified local venue offers.
///
/// Tracks [dataSource], validity period, terms, and optional redemption link
/// without fabricating discounts or unverified deals.
class VenueOffer {
  const VenueOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.venueId,
    required this.validFrom,
    required this.validUntil,
    required this.dataSource,
    this.terms,
    this.redemptionUrl,
    this.isSampleData = false,
  });

  final String id;
  final String title;
  final String description;
  final String venueId;
  final DateTime validFrom;
  final DateTime validUntil;
  final String? terms;
  final String? redemptionUrl;
  final String dataSource;
  final bool isSampleData;

  bool isActiveAt(DateTime instant) =>
      !instant.isBefore(validFrom) && !instant.isAfter(validUntil);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'venueId': venueId,
        'validFrom': validFrom.toIso8601String(),
        'validUntil': validUntil.toIso8601String(),
        'terms': terms,
        'redemptionUrl': redemptionUrl,
        'dataSource': dataSource,
        'isSampleData': isSampleData,
      };

  static VenueOffer? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final venueId = json['venueId'];
    final fromRaw = json['validFrom'];
    final untilRaw = json['validUntil'];
    final dataSource = json['dataSource'];

    if (id is! String ||
        title is! String ||
        description is! String ||
        venueId is! String ||
        fromRaw is! String ||
        untilRaw is! String ||
        dataSource is! String) {
      return null;
    }

    final from = DateTime.tryParse(fromRaw);
    final until = DateTime.tryParse(untilRaw);
    if (from == null || until == null) return null;

    return VenueOffer(
      id: id,
      title: title,
      description: description,
      venueId: venueId,
      validFrom: from,
      validUntil: until,
      terms: json['terms'] as String?,
      redemptionUrl: json['redemptionUrl'] as String?,
      dataSource: dataSource,
      isSampleData: (json['isSampleData'] as bool?) ?? false,
    );
  }
}
