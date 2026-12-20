import 'package:material_ui/material_ui.dart';

import '../config/worldlens_config.dart';
import '../models/nearby_place.dart';
import '../sensors/location_session_controller.dart';
import 'geo_math.dart';
import 'nearby_places_repository.dart';

/// UI lifecycle states for nearby-places discovery.
enum NearbyPlacesStatus {
  idle,
  waitingForLocation,
  loading,
  loaded,
  empty,
  error,
}

/// Coordinates live nearby-place queries with the shared
/// [LocationSessionController] and an injectable [NearbyPlacesRepository].
///
/// Queries only on demand or after meaningful user displacement (`>= 200 m`),
/// avoiding duplicate GPS streams and unnecessary API traffic.
class NearbyPlacesController extends ChangeNotifier {
  NearbyPlacesController({
    required this._locationController,
    required this._repository,
    int initialRadiusMeters = WorldLensConfig.defaultSearchRadiusMeters,
    this.autoRefreshDistanceMeters = 200,
  }) : _radiusMeters = initialRadiusMeters {
    _locationController.addListener(_onLocationChanged);
  }

  final LocationSessionController _locationController;
  final NearbyPlacesRepository _repository;
  final double autoRefreshDistanceMeters;

  static const List<int> availableRadiiMeters = [
    500,
    1000,
    2000,
    5000,
    10000,
    25000,
    50000,
  ];

  NearbyPlacesStatus _status = NearbyPlacesStatus.idle;
  List<NearbyPlace> _allPlaces = const [];
  NearbyPlaceCategory _selectedCategory = NearbyPlaceCategory.all;
  int _radiusMeters;
  String? _errorMessage;
  String _attribution = 'Data © OpenStreetMap contributors';
  bool _fromCache = false;
  DateTime? _lastUpdated;

  double? _lastQueryLat;
  double? _lastQueryLng;
  int? _lastQueryRadius;
  NearbyPlaceCategory? _lastQueryCategory;
  bool _hasActiveSubscriber = false;
  bool _isFetching = false;
  bool _disposed = false;
  int _fetchToken = 0;

  LocationSessionController get locationController => _locationController;
  NearbyPlacesRepository get repository => _repository;
  NearbyPlacesStatus get status => _status;
  List<NearbyPlace> get allPlaces => List.unmodifiable(
    _allPlaces.where((p) => p.distanceMeters <= _radiusMeters),
  );
  NearbyPlaceCategory get selectedCategory => _selectedCategory;
  int get radiusMeters => _radiusMeters;
  String? get errorMessage => _errorMessage;
  String get attribution => _attribution;
  bool get fromCache => _fromCache;
  DateTime? get lastUpdated => _lastUpdated;

  List<NearbyPlace> get filteredPlaces {
    final withinRadius = _allPlaces.where(
      (p) => p.distanceMeters <= _radiusMeters,
    );
    if (_selectedCategory == NearbyPlaceCategory.all) {
      return List.unmodifiable(withinRadius);
    }
    return List.unmodifiable(
      withinRadius.where((p) => p.category == _selectedCategory),
    );
  }

  /// Ensures nearby places are fetched once a real GPS position is ready.
  Future<void> ensureLoaded() async {
    if (_disposed) return;
    _hasActiveSubscriber = true;

    if (_locationController.status == LocationStatus.idle) {
      await _locationController.ensureStarted();
      if (_disposed) return;
    }

    final snapshot = _locationController.position;
    if (snapshot == null) {
      if (_status == NearbyPlacesStatus.idle ||
          _status == NearbyPlacesStatus.waitingForLocation) {
        _status = NearbyPlacesStatus.waitingForLocation;
        _safeNotify();
      }
      return;
    }

    if (_lastQueryLat != null &&
        _lastQueryLng != null &&
        _allPlaces.isNotEmpty) {
      final moved = GeoMath.distanceMeters(
        _lastQueryLat!,
        _lastQueryLng!,
        snapshot.latitude,
        snapshot.longitude,
      );
      if (moved < autoRefreshDistanceMeters &&
          _lastQueryRadius == _radiusMeters &&
          _lastQueryCategory == _selectedCategory &&
          _status == NearbyPlacesStatus.loaded) {
        return;
      }
    }

    if (_status == NearbyPlacesStatus.idle ||
        _status == NearbyPlacesStatus.waitingForLocation ||
        _status == NearbyPlacesStatus.error) {
      await _fetchForPosition(snapshot, forceRefresh: false);
    }
  }

  /// Explicitly refreshes nearby places from the repository.
  Future<void> refresh({bool forceRefresh = true}) async {
    if (_disposed) return;
    _hasActiveSubscriber = true;

    if (_locationController.position == null) {
      await _locationController.start(force: true);
      if (_disposed) return;
    }

    final snapshot = _locationController.position;
    if (snapshot == null) {
      _status = NearbyPlacesStatus.waitingForLocation;
      _safeNotify();
      return;
    }

    await _fetchForPosition(snapshot, forceRefresh: forceRefresh);
  }

  /// Updates the search radius (e.g. 500 m, 1 km, 2 km) and queries immediately.
  Future<void> setRadius(int radiusMeters) async {
    if (_disposed || _radiusMeters == radiusMeters) return;
    _radiusMeters = radiusMeters;
    _safeNotify();

    final snapshot = _locationController.position;
    if (snapshot != null) {
      await _fetchForPosition(snapshot, forceRefresh: false);
    }
  }

  /// Updates the active category filter and queries the repository so
  /// category-specific providers (e.g. Google Places Nearby Search) return
  /// matching restaurants, cafes, shops, etc.
  void setCategory(NearbyPlaceCategory category) {
    if (_disposed || _selectedCategory == category) return;
    _selectedCategory = category;
    _safeNotify();

    final snapshot = _locationController.position;
    if (snapshot != null) {
      _fetchForPosition(
        snapshot,
        forceRefresh: false,
        showLoading: filteredPlaces.isEmpty,
      );
    }
  }

  void _onLocationChanged() {
    if (_disposed || !_hasActiveSubscriber) return;
    final snapshot = _locationController.position;

    if (snapshot == null) {
      if (_status == NearbyPlacesStatus.idle) {
        _status = NearbyPlacesStatus.waitingForLocation;
        _safeNotify();
      }
      return;
    }

    if (_isFetching) return;

    // Auto-fetch on first fix while waiting, or after >= 200 m movement.
    if (_lastQueryLat == null || _lastQueryLng == null) {
      if (_status == NearbyPlacesStatus.waitingForLocation ||
          _status == NearbyPlacesStatus.idle) {
        _fetchForPosition(snapshot, forceRefresh: false);
      }
      return;
    }

    final moved = GeoMath.distanceMeters(
      _lastQueryLat!,
      _lastQueryLng!,
      snapshot.latitude,
      snapshot.longitude,
    );
    if (moved >= autoRefreshDistanceMeters) {
      _fetchForPosition(snapshot, forceRefresh: false);
    }
  }

  Future<void> _fetchForPosition(
    LocationSnapshot snapshot, {
    required bool forceRefresh,
    bool showLoading = true,
  }) async {
    if (_disposed) return;

    final token = ++_fetchToken;
    _isFetching = true;
    if (showLoading) {
      _status = NearbyPlacesStatus.loading;
    }
    _errorMessage = null;
    _safeNotify();

    try {
      final result = await _repository.fetchNearby(
        latitude: snapshot.latitude,
        longitude: snapshot.longitude,
        radiusMeters: _radiusMeters,
        category: _selectedCategory.name,
        forceRefresh: forceRefresh,
      );

      if (_disposed || token != _fetchToken) return;

      _lastQueryLat = snapshot.latitude;
      _lastQueryLng = snapshot.longitude;
      _lastQueryRadius = _radiusMeters;
      _lastQueryCategory = _selectedCategory;
      _allPlaces = result.places;
      _attribution = result.attribution;
      _fromCache = result.fromCache;
      _lastUpdated = result.fetchedAt;
      _errorMessage = null;
      _status = result.places.isEmpty
          ? NearbyPlacesStatus.empty
          : NearbyPlacesStatus.loaded;
    } on NearbyPlacesException catch (e) {
      if (_disposed || token != _fetchToken) return;
      _status = NearbyPlacesStatus.error;
      _errorMessage = e.message;
    } catch (_) {
      if (_disposed || token != _fetchToken) return;
      _status = NearbyPlacesStatus.error;
      _errorMessage = 'Could not load nearby places right now. Tap Retry.';
    } finally {
      if (token == _fetchToken) {
        _isFetching = false;
      }
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _fetchToken++;
    _locationController.removeListener(_onLocationChanged);
    super.dispose();
  }
}
