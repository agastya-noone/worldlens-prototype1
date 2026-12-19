import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../camera/camera_session_controller.dart';
import '../config/worldlens_config.dart';
import '../data/app_state.dart';
import '../places/current_venue_resolver.dart';
import '../places/directional_engine.dart';
import '../places/geo_math.dart';
import '../places/nearby_places_controller.dart';
import '../repositories/event_repository.dart';
import '../sensors/compass_session_controller.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/camera_directional_overlay.dart';
import '../widgets/camera_sensor_hud.dart';
import '../widgets/camera_venue_banner.dart';
import '../widgets/camera_viewfinder_overlay.dart';
import '../widgets/nearby_place_sheet.dart';

/// Live native Android camera preview screen for WorldLens.
///
/// Displays the real hardware camera stream alongside a compact foreground
/// GPS + compass telemetry HUD without fake AR overlays or fabricated place
/// recognition results.
class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    required this.onClose,
    this.sessionController,
    this.locationController,
    this.compassController,
    this.nearbyPlacesController,
  });

  final VoidCallback onClose;

  /// Optional injected controllers for widget testing without hardware.
  final CameraSessionController? sessionController;
  final LocationSessionController? locationController;
  final CompassSessionController? compassController;
  final NearbyPlacesController? nearbyPlacesController;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  late final CameraSessionController _session;
  late LocationSessionController _location;
  late final CompassSessionController _compass;
  NearbyPlacesController? _nearbyPlaces;
  CurrentVenueResolver _currentVenueResolver = const CurrentVenueResolver();
  EventRepository _eventRepository = const UnconnectedEventRepository();
  double _horizontalFov = WorldLensConfig.defaultHorizontalFovDegrees;
  late final bool _ownsSession;
  bool _ownsLocation = false;
  late final bool _ownsCompass;
  bool _dependenciesInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsSession = widget.sessionController == null;
    _ownsCompass = widget.compassController == null;

    _session = widget.sessionController ?? CameraSessionController();
    _compass = widget.compassController ?? CompassSessionController();

    _session.addListener(_onSessionChanged);
    if (_ownsSession) {
      _session.initialize();
    }
    if (_ownsCompass) {
      _compass.start();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dependenciesInitialized) return;
    _dependenciesInitialized = true;

    final sharedScope = WorldLensStateScope.maybeOf(context);
    var shouldStartLocation = false;
    if (widget.locationController != null) {
      _location = widget.locationController!;
      _ownsLocation = false;
    } else if (sharedScope != null) {
      _location = sharedScope.locationController;
      _ownsLocation = false;
      shouldStartLocation = !_location.isTracking &&
          _location.status == LocationStatus.idle;
    } else {
      _location = LocationSessionController();
      _ownsLocation = true;
      shouldStartLocation = true;
    }

    _nearbyPlaces =
        widget.nearbyPlacesController ?? sharedScope?.nearbyPlacesController;
    _currentVenueResolver =
        sharedScope?.currentVenueResolver ?? const CurrentVenueResolver();
    _eventRepository =
        sharedScope?.eventRepository ?? const UnconnectedEventRepository();
    _horizontalFov = sharedScope?.preferences.directionalFovDegrees ??
        WorldLensConfig.defaultHorizontalFovDegrees;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (shouldStartLocation) {
        _location.start();
      }
      _nearbyPlaces?.ensureLoaded();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _session.handleLifecycleChange(state);
    if (_ownsLocation) {
      _location.handleLifecycleChange(state);
    }
    _compass.handleLifecycleChange(state);
  }

  void _onSessionChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    if (_ownsSession) {
      _session.dispose();
    }
    if (_ownsLocation) {
      _location.dispose();
    }
    if (_ownsCompass) {
      _compass.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeController = _session.cameraController;
    final showPreview = _session.status == CameraViewStatus.ready &&
        activeController != null &&
        activeController.value.isInitialized;

    return Scaffold(
      backgroundColor: WorldLensColors.cameraBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live camera stream or dark atmospheric fallback behind state cards
          if (showPreview)
            _FullScreenCameraPreview(controller: activeController)
          else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.85,
                  colors: [
                    Color(0xFF151812),
                    WorldLensColors.cameraBlack,
                  ],
                ),
              ),
            ),

          // Measured top/bottom scrims for crisp HUD legibility
          if (showPreview)
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xB8080907),
                      Colors.transparent,
                      Colors.transparent,
                      Color(0xCC080907),
                    ],
                    stops: [0.0, 0.22, 0.72, 1.0],
                  ),
                ),
              ),
            ),

          // Subtle viewfinder corner brackets respecting safe areas
          const IgnorePointer(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: ViewfinderCornerBrackets(),
              ),
            ),
          ),

          // Top bar, state card (when not live), and bottom control dock
          SafeArea(
            child: Column(
              children: [
                // Minimal top HUD bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CameraHudButton(
                        icon: LucideIcons.x,
                        tooltip: 'Close camera',
                        onTap: widget.onClose,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const BrandMark(size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'WorldLens',
                            style: WorldLensTypography.display(
                              size: 15,
                              weight: FontWeight.w600,
                              letterSpacing: -0.01,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),

                // Isolated GPS + Compass HUD pill (rebuilds independently of CameraPreview)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Center(
                    child: CameraSensorHud(
                      locationController: _location,
                      compassController: _compass,
                    ),
                  ),
                ),

                // Current recognized venue banner (geofence fallback or
                // confirmed on-device signage match) + active verified event
                if (showPreview)
                  CameraVenueBanner(
                    locationController: _location,
                    currentVenueResolver: _currentVenueResolver,
                    eventRepository: _eventRepository,
                    onTapVenue: (match) {
                      final pos = _location.position;
                      if (pos == null) return;
                      showNearbyPlaceDetailSheet(
                        context,
                        match.venue.toNearbyPlace(
                          userLatitude: pos.latitude,
                          userLongitude: pos.longitude,
                        ),
                      );
                    },
                  ),

                if (showPreview &&
                    _nearbyPlaces != null &&
                    _session.activeLensDirection !=
                        CameraLensDirection.front) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Compass-bearing markers · Not visual recognition',
                    textAlign: TextAlign.center,
                    style: WorldLensTypography.body(
                      size: 10,
                      color: WorldLensColors.softText.withValues(alpha: 0.78),
                    ),
                  ),
                  Expanded(
                    child: CameraDirectionalOverlay(
                      locationController: _location,
                      compassController: _compass,
                      nearbyPlacesController: _nearbyPlaces!,
                      engine: DirectionalEngine(
                        config: DirectionalConfig(
                          horizontalFovDegrees: _horizontalFov,
                        ),
                      ),
                      onSelectPlace: (place) =>
                          showNearbyPlaceDetailSheet(context, place),
                    ),
                  ),
                ] else ...[
                  const Spacer(),
                  if (showPreview &&
                      _session.activeLensDirection ==
                          CameraLensDirection.front)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Switch to rear camera for directional markers',
                        textAlign: TextAlign.center,
                        style: WorldLensTypography.body(
                          size: 12,
                          color: WorldLensColors.softText,
                        ),
                      ),
                    ),
                  if (!showPreview)
                    Flexible(
                      flex: 8,
                      child: Center(child: _buildStateCard()),
                    ),
                  const Spacer(),
                ],

                // Bottom control area
                if (showPreview)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: WorldLensColors.obsidian
                                .withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: WorldLensColors.borderGlass,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: WorldLensColors.limePulse,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: _nearbyPlaces == null
                                          ? Text(
                                              'Live camera',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: WorldLensTypography.mono(
                                                size: 12,
                                                weight: FontWeight.w500,
                                                color:
                                                    WorldLensColors.warmWhite,
                                              ),
                                            )
                                          : ListenableBuilder(
                                              listenable: _nearbyPlaces!,
                                              builder: (context, _) {
                                                final count = _nearbyPlaces!
                                                    .allPlaces.length;
                                                final radius =
                                                    GeoMath.formatRadius(
                                                  _nearbyPlaces!.radiusMeters,
                                                );
                                                final text = _nearbyPlaces!
                                                            .status ==
                                                        NearbyPlacesStatus
                                                            .loaded
                                                    ? 'Live camera · $count within $radius'
                                                    : 'Live camera';
                                                return Text(
                                                  text,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      WorldLensTypography.mono(
                                                    size: 12,
                                                    weight: FontWeight.w500,
                                                    color: WorldLensColors
                                                        .warmWhite,
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_session.canSwitchCamera)
                                CameraHudButton(
                                  icon: LucideIcons.refreshCw,
                                  tooltip: 'Switch camera',
                                  onTap: _session.switchCamera,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateCard() {
    switch (_session.status) {
      case CameraViewStatus.initializing:
        return CameraStateCard(
          icon: const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: WorldLensColors.limePulse,
            ),
          ),
          title: 'Starting camera',
          message: 'Preparing your live WorldLens viewfinder...',
        );

      case CameraViewStatus.permissionDenied:
        return CameraStateCard(
          icon: _stateIconBox(LucideIcons.cameraOff),
          title: 'Camera Access Needed',
          message: _session.errorMessage ??
              'WorldLens needs camera access to display the live viewfinder.',
          primaryLabel: 'Allow Camera Access',
          onPrimaryTap: _session.retry,
          secondaryLabel: 'Back to Home',
          onSecondaryTap: widget.onClose,
        );

      case CameraViewStatus.permissionPermanentlyDenied:
        return CameraStateCard(
          icon: _stateIconBox(LucideIcons.shieldAlert),
          title: 'Enable Camera in Settings',
          message: _session.errorMessage ??
              'Camera access is turned off for WorldLens.',
          steps: 'Android Settings → Apps → worldlens → Permissions → Camera → Allow',
          primaryLabel: 'Try Again',
          onPrimaryTap: _session.retry,
          secondaryLabel: 'Back to Home',
          onSecondaryTap: widget.onClose,
        );

      case CameraViewStatus.unavailable:
        return CameraStateCard(
          icon: _stateIconBox(LucideIcons.videoOff),
          title: 'Camera Unavailable',
          message: _session.errorMessage ??
              'No usable camera was detected on this device.',
          primaryLabel: 'Back to Home',
          onPrimaryTap: widget.onClose,
        );

      case CameraViewStatus.error:
      case CameraViewStatus.ready:
        return CameraStateCard(
          icon: _stateIconBox(LucideIcons.triangleAlert),
          title: 'Camera Error',
          message: _session.errorMessage ??
              'Something interrupted the camera preview. Please try again.',
          primaryLabel: 'Retry',
          onPrimaryTap: _session.retry,
          secondaryLabel: 'Back to Home',
          onSecondaryTap: widget.onClose,
        );
    }
  }

  Widget _stateIconBox(IconData icon) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: WorldLensColors.limeDim,
        shape: BoxShape.circle,
        border: Border.all(
          color: WorldLensColors.limePulse.withValues(alpha: 0.35),
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 26,
        color: WorldLensColors.limePulse,
      ),
    );
  }
}

/// Scales the native camera texture to fill the screen cleanly without
/// distortion across portrait Android aspect ratios.
class _FullScreenCameraPreview extends StatelessWidget {
  const _FullScreenCameraPreview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null) {
      return CameraPreview(controller);
    }

    // Android camera previewSize is reported in landscape (width > height);
    // invert dimensions when rendering in portrait so BoxFit.cover stays true.
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final width = isPortrait ? previewSize.height : previewSize.width;
    final height = isPortrait ? previewSize.width : previewSize.height;

    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: width,
            height: height,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }
}
