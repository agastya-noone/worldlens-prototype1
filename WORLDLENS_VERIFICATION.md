# WorldLens verification and deployment notes

## Verification

Backend, in `backend/backend_server`

- `dart pub get` — Got dependencies.
- `serverpod generate` — generated protocol and client successfully.
- `serverpod create-migration` — created `20261220001716675` with two new cache tables. No force flag was used.
- `dart analyze` — No issues found!
- `dart test` — +22: All tests passed!

Mobile, in `mobile`

- `flutter analyze` — No issues found!
- `flutter test -r expanded` — +128: All tests passed!
- `flutter build apk --debug` — succeeded.

Final output summaries

```text
Analyzing backend_server...
No issues found!
+22: All tests passed!
Analyzing mobile...
No issues found! (ran in 2.9s)
+128: All tests passed!
Running Gradle task 'assembleDebug'... 116.3s
√ Built build\app\outputs\flutter-apk\app-debug.apk
Exit codes: analyze=0 test=0 build=0
```

Full verification logs are in `backend/backend_server/.dart_tool/verification-analyze.log`, `backend/backend_server/.dart_tool/verification-test.log`, and `mobile/build/verification-{analyze-final,tests-final,build-final}.log`. These generated logs are ignored by Git.

The initial Flutter build encountered a stale connectivity plugin registration after dependency refresh failed on a read-only Linux plugin symlink directory. The ignored Android registration was refreshed locally. A subsequent `--no-pub` build succeeded. Flutter also warns that camera_android_camerax uses the Kotlin Gradle Plugin.

No deployment was run. Live providers and a physical device were not tested. Google review content is fetched on demand. PostgreSQL caches place IDs and resolution mappings for 12 hours and event results for 3 hours. Google restricts storage of Places content. Review [Google Places policies](https://developers.google.com/maps/documentation/places/web-service/policies) before production use.

## Configure secrets

From `backend/backend_server`, use the linked Serverpod Cloud project or supply its ID. Put each key in a private local file and replace the example paths.

```powershell
scloud password set googlePlacesApiKey --from-file=C:\secure\google-places-key.txt --project=YOUR_PROJECT_ID
scloud password set eventsApiKey --from-file=C:\secure\ticketmaster-key.txt --project=YOUR_PROJECT_ID
```

The events key is optional and uses Ticketmaster Discovery. Enable Places API (New) for the Google key. The [Serverpod password command](https://docs.serverpod.dev/cloud/reference/cli/commands/password) supplies values through Serverpod passwords.

For local development, open the ignored file with `notepad config/passwords.yaml` and add these entries to the existing `shared` section without removing other entries.

```yaml
shared:
  googlePlacesApiKey: "YOUR_GOOGLE_PLACES_KEY"
  eventsApiKey: "YOUR_TICKETMASTER_KEY"
```

Environment fallbacks are `GOOGLE_PLACES_API_KEY` and `EVENTS_API_KEY`. Keep the file and key values out of Git. No keys belong in Flutter.

## Exact changed files

- backend/backend_client/lib/src/protocol/client.dart
- backend/backend_client/lib/src/protocol/external_event_cache.dart
- backend/backend_client/lib/src/protocol/external_venue_cache.dart
- backend/backend_client/lib/src/protocol/protocol.dart
- backend/backend_client/lib/src/protocol/sourced_review.dart
- backend/backend_client/lib/src/protocol/venue_intelligence.dart
- backend/backend_client/lib/src/protocol/venue_resolution_result.dart
- backend/backend_server/lib/src/endpoints/venue_endpoint.dart
- backend/backend_server/lib/src/generated/endpoints.dart
- backend/backend_server/lib/src/generated/external_event_cache.dart
- backend/backend_server/lib/src/generated/external_venue_cache.dart
- backend/backend_server/lib/src/generated/protocol.dart
- backend/backend_server/lib/src/generated/protocol.yaml
- backend/backend_server/lib/src/generated/sourced_review.dart
- backend/backend_server/lib/src/generated/venue_intelligence.dart
- backend/backend_server/lib/src/generated/venue_resolution_result.dart
- backend/backend_server/lib/src/models/external_event_cache.spy.yaml
- backend/backend_server/lib/src/models/external_venue_cache.spy.yaml
- backend/backend_server/lib/src/models/sourced_review.spy.yaml
- backend/backend_server/lib/src/models/venue_intelligence.spy.yaml
- backend/backend_server/lib/src/models/venue_resolution_result.spy.yaml
- backend/backend_server/lib/src/venues/campus_event_scraper_service.dart
- backend/backend_server/lib/src/venues/universal_venue_resolver.dart
- backend/backend_server/lib/src/venues/venue_events_service.dart
- backend/backend_server/migrations/20261220001716675/definition_project.json
- backend/backend_server/migrations/20261220001716675/definition.json
- backend/backend_server/migrations/20261220001716675/definition.sql
- backend/backend_server/migrations/20261220001716675/migration.json
- backend/backend_server/migrations/20261220001716675/migration.sql
- backend/backend_server/migrations/migration_registry.txt
- backend/backend_server/test/integration/test_tools/serverpod_test_tools.dart
- backend/backend_server/test/integration/universal_resolver_test.dart
- backend/backend_server/test/unit/universal_places_test.dart
- mobile/lib/backend/serverpod_gateway.dart
- mobile/lib/backend/worldlens_backend_service.dart
- mobile/lib/camera/auto_scan_controller.dart
- mobile/lib/camera/venue_signage_recognizer.dart
- mobile/lib/config/worldlens_config.dart
- mobile/lib/data/app_state.dart
- mobile/lib/data/verified_venues.dart
- mobile/lib/places/geoapify_nearby_places_repository.dart
- mobile/lib/places/nearby_places_controller.dart
- mobile/lib/places/overpass_nearby_places_repository.dart
- mobile/lib/places/venue_intelligence_repository.dart
- mobile/lib/screens/camera_screen.dart
- mobile/lib/screens/venue_details_screen.dart
- mobile/lib/widgets/camera_recognized_venue_card.dart
- mobile/lib/widgets/external_reviews_section.dart
- mobile/pubspec.lock
- mobile/pubspec.yaml
- mobile/test/backend_integration_test.dart
- mobile/test/backend_readiness_and_ux_test.dart
- mobile/test/nearby_places_test.dart
- WORLDLENS_VERIFICATION.md
