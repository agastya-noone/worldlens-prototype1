import 'dart:ui';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:camera/camera.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../camera/auto_scan_controller.dart';
import '../camera/camera_session_controller.dart';
import '../camera/mlkit_text_recognition_backend.dart';
import '../camera/venue_signage_recognizer.dart';
import '../config/worldlens_config.dart';
import '../data/app_state.dart';
import '../data/verified_venues.dart';
import '../places/current_venue_resolver.dart';
import '../places/directional_engine.dart';
import '../places/nearby_places_controller.dart';
import '../places/venue_intelligence_repository.dart';
import '../repositories/event_repository.dart';
import '../repositories/offer_repository.dart';
import '../sensors/compass_session_controller.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/camera_directional_overlay.dart';
import '../widgets/camera_recognized_venue_card.dart';
import '../widgets/camera_sensor_hud.dart';
import '../widgets/camera_venue_banner.dart';
import '../widgets/camera_viewfinder_overlay.dart';
import '../widgets/nearby_place_sheet.dart';

/// Live native Android camera preview screen for WorldLens.
///
/// Displays the real hardware camera stream alongside a compact foreground
/// GPS + compass telemetry HUD, geofence campus fallback banner, and on-device
/// `Scan Building` OCR recognition.
class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    required this.onClose,
    this.sessionController,
    this.locationController,
    this.compassController,
    this.nearbyPlacesController,
    this.signageScanner,
    this.captureImagePath,
    this.intelligenceRepository,
    this.venueCatalog,
    this.currentVenueResolver,
    this.eventRepository,
    this.previewOverride,
    this.autoScanTimerFactory,
    this.initialAutoScanEnabled = true,
    this.isScreenActive = true,
  });

  final VoidCallback onClose;

  /// Optional injected controllers and hooks for widget testing without hardware.
  final CameraSessionController? sessionController;
  final LocationSessionController? locationController;
  final CompassSessionController? compassController;
  final NearbyPlacesController? nearbyPlacesController;
  final ThrottledSignageScanner? signageScanner;
  final Future<String?> Function()? captureImagePath;
  final VenueIntelligenceRepository? intelligenceRepository;
  final VerifiedVenueCatalog? venueCatalog;
  final CurrentVenueResolver? currentVenueResolver;
  final EventRepository? eventRepository;
  final Widget? previewOverride;
  final ScanTimerFactory? autoScanTimerFactory;
  final bool initialAutoScanEnabled;
  final bool isScreenActive;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  late final CameraSessionController _session;
  late LocationSessionController _location;
  late final CompassSessionController _compass;
  NearbyPlacesController? _nearbyPlaces;
  VerifiedVenueCatalog _venueCatalog = const VerifiedVenueCatalog();
  CurrentVenueResolver _currentVenueResolver = const CurrentVenueResolver();
  EventRepository _eventRepository = const UnconnectedEventRepository();
  VenueIntelligenceRepository _intelligenceRepository =
      const UnconnectedVenueIntelligenceRepository();
  late final ThrottledSignageScanner _scanner;
  late final bool _ownsScanner;
  late final AutoScanController _autoScan;

  double _horizontalFov = WorldLensConfig.defaultHorizontalFovDegrees;
  late final bool _ownsSession;
  bool _ownsLocation = false;
  late final bool _ownsCompass;
  bool _dependenciesInitialized = false;
  WorldLensAppState? _sharedScope;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsSession = widget.sessionController == null;
    _ownsCompass = widget.compassController == null;
    _ownsScanner = widget.signageScanner == null;

    _session = widget.sessionController ?? CameraSessionController();
    _compass = widget.compassController ?? CompassSessionController();
    _scanner =
        widget.signageScanner ??
        ThrottledSignageScanner(
          backend: MlKitTextRecognitionBackend(),
          matcher: VenueSignageMatcher(
            venueCatalog: widget.venueCatalog ?? const VerifiedVenueCatalog(),
          ),
        );
    _autoScan = AutoScanController(
      performScan: _captureAndRecognizeOnce,
      initialAutoScanEnabled: widget.initialAutoScanEnabled,
      initialScreenActive: widget.isScreenActive,
      timerFactory: widget.autoScanTimerFactory,
    );

    _session.addListener(_onSessionChanged);
    _autoScan.addListener(_onAutoScanChanged);
    if (_ownsSession) {
      _session.initialize();
    }
    if (_ownsCompass) {
      _compass.start();
    }
  }

  @override
  void didUpdateWidget(covariant CameraScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isScreenActive != widget.isScreenActive) {
      _autoScan.setScreenActive(widget.isScreenActive);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dependenciesInitialized) return;
    _dependenciesInitialized = true;

    final sharedScope = WorldLensStateScope.maybeOf(context);
    _sharedScope = sharedScope;
    var shouldStartLocation = false;
    if (widget.locationController != null) {
      _location = widget.locationController!;
      _ownsLocation = false;
    } else if (sharedScope != null) {
      _location = sharedScope.locationController;
      _ownsLocation = false;
      shouldStartLocation =
          !_location.isTracking && _location.status == LocationStatus.idle;
    } else {
      _location = LocationSessionController();
      _ownsLocation = true;
      shouldStartLocation = true;
    }

    _nearbyPlaces =
        widget.nearbyPlacesController ?? sharedScope?.nearbyPlacesController;
    _venueCatalog =
        widget.venueCatalog ??
        sharedScope?.venueCatalog ??
        const VerifiedVenueCatalog();
    _currentVenueResolver =
        widget.currentVenueResolver ??
        sharedScope?.currentVenueResolver ??
        CurrentVenueResolver(venueCatalog: _venueCatalog);
    _eventRepository =
        widget.eventRepository ??
        sharedScope?.eventRepository ??
        const UnconnectedEventRepository();
    _intelligenceRepository =
        widget.intelligenceRepository ??
        sharedScope?.venueIntelligenceRepository ??
        CompositeVenueIntelligenceRepository(
          eventRepository: _eventRepository,
          offerRepository: const UnconnectedOfferRepository(),
        );
    _horizontalFov =
        sharedScope?.preferences.directionalFovDegrees ??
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
    _autoScan.handleAppLifecycleState(state);
    _session.handleLifecycleChange(state);
    if (_ownsLocation) {
      _location.handleLifecycleChange(state);
    }
    _compass.handleLifecycleChange(state);
  }

  void _onSessionChanged() {
    final activeController = _session.cameraController;
    final hasLiveController =
        _session.status == CameraViewStatus.ready &&
        activeController != null &&
        activeController.value.isInitialized;
    _autoScan.setCameraReady(
      hasLiveController || widget.previewOverride != null,
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _onAutoScanChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    _autoScan.removeListener(_onAutoScanChanged);
    _autoScan.dispose();
    if (_ownsSession) {
      _session.dispose();
    }
    if (_ownsLocation) {
      _location.dispose();
    }
    if (_ownsCompass) {
      _compass.dispose();
    }
    if (_ownsScanner) {
      _scanner.dispose();
    }
    super.dispose();
  }

  /// Safe single-frame capture + on-device OCR pass (`takePicture()` only —
  /// never `startImageStream`).
  Future<SignageRecognitionResult?> _captureAndRecognizeOnce() async {
    final customCapture = widget.captureImagePath;
    final activeController = _session.cameraController;
    if (customCapture == null &&
        (activeController == null || !activeController.value.isInitialized)) {
      throw StateError('Camera not ready');
    }

    final String? imagePath;
    if (customCapture != null) {
      imagePath = await customCapture();
    } else {
      final file = await activeController!.takePicture();
      imagePath = file.path;
    }

    if (imagePath == null || imagePath.trim().isEmpty) {
      throw StateError('Empty capture path');
    }

    // GPS snapshot is passed strictly as optional post-match distance context.
    final local = await _scanner.scanFile(
      filePath: imagePath,
      location: _location.position,
      bypassThrottle: true,
    );
    final text = _scanner.lastText ?? '';
    final position = _location.position;
    final result =
        local ??
        (text.isEmpty
            ? null
            : await _sharedScope?.backendService.resolveOcr(
                text,
                position?.latitude,
                position?.longitude,
              ));
    if (kDebugMode) {
      final normalized = text
          .toLowerCase()
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      debugPrint(
        'WorldLens OCR "$normalized" source=${result?.source ?? 'no_match'}',
      );
    }
    return result;
  }

  Future<void> _handleScanBuilding() async {
    await _autoScan.triggerManualScan();
  }

  void _clearVisualMatch() {
    _autoScan.clearLock();
  }

  void _openVisualVenueDetails(SignageRecognitionResult match) {
    final pos = _location.position;
    final place = match.venue.toNearbyPlace(
      userLatitude: pos?.latitude ?? match.venue.latitude,
      userLongitude: pos?.longitude ?? match.venue.longitude,
    );
    showNearbyPlaceDetailSheet(
      context,
      place,
      intelligenceRepository: _intelligenceRepository,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeController = _session.cameraController;
    final hasLiveController =
        _session.status == CameraViewStatus.ready &&
        activeController != null &&
        activeController.value.isInitialized;
    final showPreview = hasLiveController || widget.previewOverride != null;
    if (_autoScan.isCameraReady != showPreview) {
      _autoScan.setCameraReady(showPreview);
    }
    final visualMatch = _autoScan.lockedMatch;
    final isScanning = _autoScan.isScanning;
    final feedbackMessage = _autoScan.feedbackMessage;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final transitionDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Scaffold(
      backgroundColor: WorldLensColors.cameraBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live camera stream or dark atmospheric fallback behind state cards
          if (hasLiveController)
            _FullScreenCameraPreview(controller: activeController)
          else if (widget.previewOverride != null)
            widget.previewOverride!
          else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.85,
                  colors: [Color(0xFF151812), WorldLensColors.cameraBlack],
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
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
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
                        ),
                      ),
                      const SizedBox(width: 8),
                      _AutoScanToggleChip(
                        enabled: _autoScan.autoScanEnabled,
                        locked: visualMatch != null,
                        onToggle: () => _autoScan.setAutoScanEnabled(
                          !_autoScan.autoScanEnabled,
                        ),
                      ),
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

                // Separate visual recognition priority over geofence fallback.
                // 1. Visual recognition success card (hides conflicting GPS markers)
                // 2. Geofence venue banner (when no visual venue is selected)
                if (showPreview)
                  AnimatedSwitcher(
                    duration: transitionDuration,
                    child: isScanning
                        ? const Padding(
                            key: ValueKey('scanning-pill'),
                            padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: _ScanningStatusPill(),
                          )
                        : (feedbackMessage != null
                              ? Padding(
                                  key: ValueKey(
                                    'feedback-pill-$feedbackMessage',
                                  ),
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    10,
                                    20,
                                    0,
                                  ),
                                  child: _ScanFeedbackPill(
                                    message: feedbackMessage,
                                    onRescan: isScanning
                                        ? null
                                        : _handleScanBuilding,
                                    onDismiss: _autoScan.dismissFeedback,
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('no-status-pill'),
                                )),
                  ),

                if (showPreview && visualMatch != null) ...[
                  const Spacer(),
                  Flexible(
                    flex: 9,
                    child: AnimatedSwitcher(
                      duration: transitionDuration,
                      child: CameraRecognizedVenueCard(
                        key: ValueKey(visualMatch.venue.id),
                        result: visualMatch,
                        intelligenceRepository: _intelligenceRepository,
                        actionLauncher: WorldLensStateScope.maybeOf(context)
                            ?.actionLauncher,
                        isScanning: isScanning,
                        onViewDetails: () =>
                            _openVisualVenueDetails(visualMatch),
                        onClear: _clearVisualMatch,
                        onRescan: _handleScanBuilding,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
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
                          intelligenceRepository: _intelligenceRepository,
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
                        onSelectPlace: (place) => showNearbyPlaceDetailSheet(
                          context,
                          place,
                          intelligenceRepository: _intelligenceRepository,
                        ),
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
                ],

                // Bottom control area with explicit Scan Building trigger
                if (showPreview)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: WorldLensColors.obsidian.withValues(
                              alpha: 0.78,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: WorldLensColors.borderGlass,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isScanning
                                      ? null
                                      : _handleScanBuilding,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: WorldLensColors.limePulse,
                                    foregroundColor: WorldLensColors.obsidian,
                                    disabledBackgroundColor:
                                        WorldLensColors.limeDim,
                                    disabledForegroundColor:
                                        WorldLensColors.limePulse,
                                    minimumSize: const Size(0, 46),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  icon: isScanning
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: WorldLensColors.limePulse,
                                          ),
                                        )
                                      : const Icon(
                                          LucideIcons.scanText,
                                          size: 18,
                                        ),
                                  label: Text(
                                    isScanning
                                        ? 'Reading building sign...'
                                        : (visualMatch != null
                                              ? 'Rescan Building'
                                              : 'Scan Building'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              if (_session.canSwitchCamera) ...[
                                const SizedBox(width: 10),
                                CameraHudButton(
                                  icon: LucideIcons.refreshCw,
                                  tooltip: 'Switch camera',
                                  onTap: _session.switchCamera,
                                ),
                              ],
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
          message:
              _session.errorMessage ??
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
          message:
              _session.errorMessage ??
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
          message:
              _session.errorMessage ??
              'No usable camera was detected on this device.',
          primaryLabel: 'Back to Home',
          onPrimaryTap: widget.onClose,
        );

      case CameraViewStatus.error:
      case CameraViewStatus.ready:
        return CameraStateCard(
          icon: _stateIconBox(LucideIcons.triangleAlert),
          title: 'Camera Error',
          message:
              _session.errorMessage ??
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
      child: Icon(icon, size: 26, color: WorldLensColors.limePulse),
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

class _AutoScanToggleChip extends StatelessWidget {
  const _AutoScanToggleChip({
    required this.enabled,
    required this.locked,
    required this.onToggle,
  });

  final bool enabled;
  final bool locked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final activeColor = enabled
        ? (locked ? WorldLensColors.softText : WorldLensColors.limePulse)
        : WorldLensColors.muted;

    return Semantics(
      button: true,
      toggled: enabled,
      label: 'Auto-Scan ${enabled ? 'on' : 'off'}',
      child: Material(
        color: enabled
            ? WorldLensColors.limeDim
            : WorldLensColors.obsidian.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(99),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: enabled
                    ? WorldLensColors.limePulse.withValues(alpha: 0.5)
                    : WorldLensColors.borderControl,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'Auto-Scan',
                  style: WorldLensTypography.mono(
                    size: 10,
                    weight: FontWeight.w600,
                    color: enabled
                        ? WorldLensColors.warmWhite
                        : WorldLensColors.stone,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanningStatusPill extends StatelessWidget {
  const _ScanningStatusPill();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: WorldLensColors.obsidian.withValues(alpha: 0.84),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: WorldLensColors.limePulse.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: WorldLensColors.limePulse,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Reading building sign...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WorldLensTypography.mono(
                      size: 11,
                      weight: FontWeight.w500,
                      color: WorldLensColors.warmWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanFeedbackPill extends StatelessWidget {
  const _ScanFeedbackPill({
    required this.message,
    required this.onDismiss,
    this.onRescan,
  });

  final String message;
  final VoidCallback onDismiss;
  final VoidCallback? onRescan;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: WorldLensColors.obsidian.withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: WorldLensColors.borderElevated),
          ),
          child: Row(
            children: [
              const Icon(
                LucideIcons.scanSearch,
                size: 15,
                color: WorldLensColors.stone,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.body(
                    size: 12,
                    weight: FontWeight.w500,
                    color: WorldLensColors.warmWhite,
                  ),
                ),
              ),
              if (onRescan != null) ...[
                const SizedBox(width: 6),
                TextButton(
                  onPressed: onRescan,
                  style: TextButton.styleFrom(
                    foregroundColor: WorldLensColors.limePulse,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Rescan',
                    style: WorldLensTypography.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: WorldLensColors.limePulse,
                    ),
                  ),
                ),
              ],
              IconButton(
                onPressed: onDismiss,
                tooltip: 'Dismiss scan feedback',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(
                  LucideIcons.x,
                  size: 14,
                  color: WorldLensColors.stone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
