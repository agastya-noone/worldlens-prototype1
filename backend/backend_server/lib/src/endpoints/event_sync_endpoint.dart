import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../venues/campus_event_scraper_service.dart';

/// Public endpoint for explicitly triggering live official-campus webpage
/// scrapes into PostgreSQL `VenueEvent`.
///
/// Kept strictly separate from `VenueEndpoint.getIntelligence()` so camera
/// scans remain fast and read only from PostgreSQL.
class EventSyncEndpoint extends Endpoint {
  /// Scrapes official events/notices for a single canonical [venueKey] and
  /// upserts them idempotently without modifying `isVerified == true` records.
  Future<VenueEventSyncResult> syncVenueEvents(
    Session session,
    String venueKey,
  ) async {
    final service = CampusEventScraperService();
    try {
      return await service.syncVenue(session, venueKey);
    } finally {
      service.dispose();
    }
  }

  /// Scrapes all four canonical campus websites independently and returns an
  /// honest per-venue summary.
  Future<CampusEventsSyncSummary> syncAllCampusEvents(
    Session session,
  ) async {
    final service = CampusEventScraperService();
    try {
      return await service.syncAll(session);
    } finally {
      service.dispose();
    }
  }
}
