import 'package:material_ui/material_ui.dart';

import '../backend/worldlens_backend_service.dart';
import '../models/nearby_place.dart';
import '../models/user_preferences.dart';
import '../data/verified_events.dart';
import '../data/verified_venues.dart';
import '../places/composite_venue_repository.dart';
import '../places/current_venue_resolver.dart';
import '../places/geo_math.dart';
import '../backend/serverpod_gateway.dart';
import '../backend/serverpod_nearby_places_repository.dart';
import '../places/nearby_places_controller.dart';
import '../places/nearby_places_repository.dart';
import '../places/overpass_nearby_places_repository.dart';
import '../places/venue_action_launcher.dart';
import '../places/venue_intelligence_repository.dart';
import '../repositories/event_repository.dart';
import '../repositories/offer_repository.dart';
import '../repositories/saved_items_repository.dart';
import '../repositories/user_preferences_repository.dart';
import '../sensors/location_session_controller.dart';

/// Shared application state composing the clean repository boundaries for
/// venues, events, offers, saved items, user preferences, and foreground GPS.
class WorldLensAppState extends ChangeNotifier {
  WorldLensAppState({
    LocationSessionController? locationController,
    NearbyPlacesRepository? nearbyPlacesRepository,
    NearbyPlacesController? nearbyPlacesController,
    EventRepository? eventRepository,
    OfferRepository? offerRepository,
    SavedItemsRepository? savedItemsRepository,
    UserPreferencesRepository? userPreferencesRepository,
    VenueIntelligenceRepository? venueIntelligenceRepository,
    VenueActionLauncher? actionLauncher,
    VerifiedVenueCatalog? venueCatalog,
    CurrentVenueResolver? currentVenueResolver,
    WorldLensBackendService? backendService,
  }) : venueCatalog = venueCatalog ?? const VerifiedVenueCatalog(),
       backendService =
           backendService ??
           WorldLensBackendService(gateway: ServerpodGateway()),
       eventRepository =
           eventRepository ??
           VerifiedCuratedEventRepository(
             venueCatalog: venueCatalog ?? const VerifiedVenueCatalog(),
           ),
       offerRepository = offerRepository ?? const UnconnectedOfferRepository(),
       savedItemsRepository =
           savedItemsRepository ?? const LocalSavedItemsRepository(),
       userPreferencesRepository =
           userPreferencesRepository ?? const LocalUserPreferencesRepository(),
       actionLauncher =
           actionLauncher ?? const UrlLauncherVenueActionLauncher() {
    this.locationController = locationController ?? LocationSessionController();
    this.currentVenueResolver =
        currentVenueResolver ??
        CurrentVenueResolver(venueCatalog: this.venueCatalog);
    final OverpassNearbyPlacesRepository? ownedOverpass;
    final NearbyPlacesRepository repo;
    if (nearbyPlacesRepository != null) {
      repo = nearbyPlacesRepository;
      ownedOverpass = null;
    } else {
      ownedOverpass = OverpassNearbyPlacesRepository(
        venueCatalog: this.venueCatalog,
      );
      final gw = this.backendService.gateway;
      final primaryRepo = gw is ServerpodGateway
          ? ServerpodNearbyPlacesRepository(searchCall: gw.searchNearby)
          : null;
      repo = CompositeVenueRepository(
        primaryRepository: primaryRepo,
        geoapifyRepository: null,
        fallbackRepository: ownedOverpass,
        venueCatalog: this.venueCatalog,
      );
    }
    _ownedOverpassRepository = ownedOverpass;
    this.nearbyPlacesRepository = repo;
    this.nearbyPlacesController =
        nearbyPlacesController ??
        NearbyPlacesController(
          locationController: this.locationController,
          repository: repo,
        );
    final localIntelligence = CompositeVenueIntelligenceRepository(
      eventRepository: this.eventRepository,
      offerRepository: this.offerRepository,
    );
    this.venueIntelligenceRepository =
        venueIntelligenceRepository ??
        FallbackVenueIntelligenceRepository(
          localRepository: localIntelligence,
          backendService: this.backendService,
        );
  }

  static const String savedVenuesStorageKey =
      LocalSavedItemsRepository.defaultStorageKey;

  late final LocationSessionController locationController;
  final VerifiedVenueCatalog venueCatalog;
  final WorldLensBackendService backendService;
  late final CurrentVenueResolver currentVenueResolver;
  late final NearbyPlacesRepository nearbyPlacesRepository;
  late final NearbyPlacesController nearbyPlacesController;
  final EventRepository eventRepository;
  final OfferRepository offerRepository;
  final SavedItemsRepository savedItemsRepository;
  final UserPreferencesRepository userPreferencesRepository;
  late final VenueIntelligenceRepository venueIntelligenceRepository;
  final VenueActionLauncher actionLauncher;
  OverpassNearbyPlacesRepository? _ownedOverpassRepository;

  List<NearbyPlace> _savedVenues = const [];
  UserPreferences _preferences = const UserPreferences();
  bool _loaded = false;

  UserPreferences get preferences => _preferences;
  bool get isLoaded => _loaded;
  int get savedCount => _savedVenues.length;
  Set<String> get savedVenueIds => _savedVenues.map((v) => v.id).toSet();

  List<NearbyPlace> get savedVenues {
    final pos = locationController.position;
    if (pos == null) return List.unmodifiable(_savedVenues);

    return List.unmodifiable(
      _savedVenues.map(
        (venue) => venue.copyWith(
          distanceMeters: GeoMath.distanceMeters(
            pos.latitude,
            pos.longitude,
            venue.latitude,
            venue.longitude,
          ),
          bearingDegrees: GeoMath.bearingDegrees(
            pos.latitude,
            pos.longitude,
            venue.latitude,
            venue.longitude,
          ),
        ),
      ),
    );
  }

  bool isVenueSaved(String venueId) =>
      _savedVenues.any((venue) => venue.id == venueId);

  /// Loads persisted saved venues and user preferences from local repositories.
  Future<void> load() async {
    try {
      final results = await Future.wait([
        savedItemsRepository.loadSavedVenues(),
        userPreferencesRepository.loadPreferences(),
      ]);
      _savedVenues = results[0] as List<NearbyPlace>;
      _preferences = results[1] as UserPreferences;
      if (_preferences.defaultRadiusMeters !=
          nearbyPlacesController.radiusMeters) {
        await nearbyPlacesController.setRadius(
          _preferences.defaultRadiusMeters,
        );
      }
    } catch (_) {
      // Keep clean defaults if local storage fails.
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> toggleSaveVenue(NearbyPlace venue) async {
    if (isVenueSaved(venue.id)) {
      _savedVenues = _savedVenues.where((item) => item.id != venue.id).toList();
    } else {
      _savedVenues = [venue, ..._savedVenues];
    }
    notifyListeners();
    await savedItemsRepository.saveAllVenues(_savedVenues);
  }

  Future<void> removeSavedVenue(String venueId) async {
    if (!isVenueSaved(venueId)) return;
    _savedVenues = _savedVenues.where((item) => item.id != venueId).toList();
    notifyListeners();
    await savedItemsRepository.saveAllVenues(_savedVenues);
  }

  Future<void> clearSavedVenues() async {
    _savedVenues = const [];
    notifyListeners();
    await savedItemsRepository.clearAll();
  }

  Future<void> updatePreferences(UserPreferences next) async {
    _preferences = next;
    notifyListeners();
    await userPreferencesRepository.savePreferences(next);
    if (next.defaultRadiusMeters != nearbyPlacesController.radiusMeters) {
      await nearbyPlacesController.setRadius(next.defaultRadiusMeters);
    }
  }

  void clearDiscoveryCache() {
    nearbyPlacesRepository.clearCache();
  }

  /// Starts a single non-blocking backend warmup without delaying UI or camera.
  void warmupBackend() {
    backendService.startWarmupInBackground();
  }

  @override
  void dispose() {
    nearbyPlacesController.dispose();

    _ownedOverpassRepository?.dispose();
    backendService.dispose();
    locationController.dispose();
    super.dispose();
  }
}

/// InheritedNotifier scope exposing [WorldLensAppState] to the widget tree.
class WorldLensStateScope extends InheritedNotifier<WorldLensAppState> {
  const WorldLensStateScope({
    super.key,
    required WorldLensAppState state,
    required super.child,
  }) : super(notifier: state);

  static WorldLensAppState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<WorldLensStateScope>();
    assert(scope != null, 'No WorldLensStateScope found in widget tree.');
    return scope!.notifier!;
  }

  static WorldLensAppState? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<WorldLensStateScope>()
        ?.notifier;
  }
}
