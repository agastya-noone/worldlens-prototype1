import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

/// Explicit view states for the WorldLens live camera screen.
enum CameraViewStatus {
  initializing,
  ready,
  permissionDenied,
  permissionPermanentlyDenied,
  unavailable,
  error,
}

/// Manages camera discovery, runtime permission handling, initialization guards,
/// surface-combination fallback, camera switching, friendly error reporting,
/// and app lifecycle cleanup.
///
/// Audio is always disabled (`enableAudio: false`) so microphone permission is
/// never requested.
class CameraSessionController extends ChangeNotifier {
  CameraSessionController({
    Future<List<CameraDescription>> Function()? availableCamerasProvider,
  }) : _availableCamerasProvider =
            availableCamerasProvider ?? availableCameras;

  final Future<List<CameraDescription>> Function() _availableCamerasProvider;

  List<CameraDescription> _cameras = const [];
  int _selectedCameraIndex = 0;
  CameraController? _controller;
  Future<void>? _pendingDispose;
  Future<void>? _inFlightInit;
  CameraViewStatus _status = CameraViewStatus.initializing;
  String? _errorMessage;

  bool _isInitializing = false;
  bool _disposed = false;
  int _initToken = 0;

  CameraViewStatus get status => _status;
  CameraController? get cameraController => _controller;
  String? get errorMessage => _errorMessage;
  bool get isInitializing => _isInitializing;
  bool get canSwitchCamera => _cameras.length > 1;

  CameraLensDirection? get activeLensDirection {
    if (_cameras.isEmpty || _selectedCameraIndex >= _cameras.length) {
      return null;
    }
    return _cameras[_selectedCameraIndex].lensDirection;
  }

  /// Discovers cameras (if needed) and initializes the currently selected lens.
  ///
  /// Defaults to the rear-facing camera on first launch and serializes
  /// teardown/creation so CameraX sessions never overlap.
  Future<void> initialize() {
    if (_disposed || _isInitializing) {
      return _inFlightInit ?? Future<void>.value();
    }

    final previousInit = _inFlightInit;
    _isInitializing = true;
    final token = ++_initToken;
    _status = CameraViewStatus.initializing;
    _errorMessage = null;
    _safeNotify();

    late final Future<void> runFuture;
    runFuture = _runInitialize(token, previousInit).whenComplete(() {
      if (identical(_inFlightInit, runFuture)) {
        _inFlightInit = null;
      }
    });
    _inFlightInit = runFuture;
    return runFuture;
  }

  Future<void> _runInitialize(int token, Future<void>? previousInit) async {
    try {
      // Wait for any stale in-flight init (e.g., interrupted by backgrounding)
      // and any pending controller disposal before touching CameraX again.
      if (previousInit != null) {
        try {
          await previousInit;
        } catch (_) {
          // Prior init failures are handled by that call.
        }
      }
      if (_pendingDispose != null) {
        await _waitForPendingDispose();
      }
      if (_controller != null) {
        await _releaseController(notify: false);
      }
      if (_isStale(token)) return;

      if (_cameras.isEmpty) {
        final discovered = await _availableCamerasProvider();
        if (_isStale(token)) return;

        if (discovered.isEmpty) {
          _status = CameraViewStatus.unavailable;
          _errorMessage = 'No camera was found on this device.';
          return;
        }

        _cameras = discovered;
        _selectedCameraIndex = _pickDefaultRearCameraIndex(discovered);
      }

      final selected = _cameras[_selectedCameraIndex];

      // Try high resolution first; if CameraX rejects the preview + still
      // capture surface combination on a device (observed on some Android 16
      // devices on first open), fall back once to medium resolution.
      CameraController? initialized;
      try {
        initialized = await _createAndInitController(
          selected,
          ResolutionPreset.high,
          token,
        );
      } on CameraException catch (e) {
        if (_isStale(token)) return;
        if (_isSurfaceCombinationError(e)) {
          debugPrint(
            'CameraX surface combination rejected at high preset '
            '(${e.code}): ${e.description}. Falling back to medium.',
          );
          initialized = await _createAndInitController(
            selected,
            ResolutionPreset.medium,
            token,
          );
        } else {
          rethrow;
        }
      }

      if (initialized == null || _isStale(token)) {
        await _safeDisposeController(initialized);
        return;
      }

      initialized.addListener(_handleControllerUpdate);
      _controller = initialized;
      _status = CameraViewStatus.ready;
      _errorMessage = null;
    } on CameraException catch (e) {
      if (_isStale(token)) return;
      _applyCameraException(e);
    } catch (e, st) {
      if (_isStale(token)) return;
      debugPrint('Unexpected camera error: $e\n$st');
      _status = CameraViewStatus.error;
      _errorMessage =
          'Could not start the camera preview right now. Please try again.';
    } finally {
      if (token == _initToken) {
        _isInitializing = false;
      }
      _safeNotify();
    }
  }

  Future<CameraController?> _createAndInitController(
    CameraDescription description,
    ResolutionPreset preset,
    int token,
  ) async {
    final controller = CameraController(
      description,
      preset,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (_isStale(token)) {
        await _safeDisposeController(controller);
        return null;
      }
      return controller;
    } catch (_) {
      await _safeDisposeController(controller);
      rethrow;
    }
  }

  bool _isSurfaceCombinationError(CameraException exception) {
    final text = '${exception.code} ${exception.description ?? ''}'
        .toLowerCase();
    return text.contains('no supported surface combination') ||
        text.contains('surface combination');
  }

  /// Switches to the next available camera (e.g., rear <-> front).
  Future<void> switchCamera() async {
    if (_disposed || _isInitializing || !canSwitchCamera) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await initialize();
  }

  /// Retries camera initialization after a permission denial or transient error.
  Future<void> retry() async {
    if (_disposed || _isInitializing) return;
    await initialize();
  }

  /// Responds to Android app lifecycle transitions to release the camera when
  /// backgrounded and reacquire it cleanly when resumed.
  ///
  /// Transient `inactive` events (such as Android's runtime permission dialog)
  /// do not cancel an in-flight initialization so first-launch permission
  /// grants complete without aborting CameraX setup.
  Future<void> handleLifecycleChange(AppLifecycleState state) async {
    if (_disposed) return;

    switch (state) {
      case AppLifecycleState.inactive:
        // Do not tear down while Android shows the runtime permission prompt.
        if (_isInitializing) return;
        return;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _initToken++;
        _isInitializing = false;
        await _releaseController(notify: true);
      case AppLifecycleState.resumed:
        if (_controller == null &&
            !_isInitializing &&
            _status != CameraViewStatus.permissionPermanentlyDenied &&
            _status != CameraViewStatus.unavailable) {
          await initialize();
        }
    }
  }

  int _pickDefaultRearCameraIndex(List<CameraDescription> cameras) {
    final backIndex = cameras.indexWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
    );
    return backIndex >= 0 ? backIndex : 0;
  }

  void _handleControllerUpdate() {
    if (_disposed) return;
    final active = _controller;
    if (active == null) return;

    if (active.value.hasError) {
      debugPrint(
        'Active camera reported error: ${active.value.errorDescription}',
      );
      _status = CameraViewStatus.error;
      _errorMessage =
          'The camera preview was interrupted. Tap Retry to reconnect.';
      _safeNotify();
    }
  }

  void _applyCameraException(CameraException exception) {
    final code = exception.code;
    debugPrint('CameraException($code): ${exception.description}');

    if (code == 'CameraAccessDenied' || code == 'permissionDenied') {
      _status = CameraViewStatus.permissionDenied;
      _errorMessage =
          'Camera permission is required to display the live WorldLens viewfinder.';
      return;
    }

    if (code == 'CameraAccessDeniedWithoutPrompt' ||
        code == 'CameraAccessRestricted' ||
        code == 'permissionPermanentlyDenied') {
      _status = CameraViewStatus.permissionPermanentlyDenied;
      _errorMessage =
          'Camera permission is disabled for WorldLens. Enable it in Android Settings to use the live viewfinder.';
      return;
    }

    if (_isSurfaceCombinationError(exception)) {
      _status = CameraViewStatus.error;
      _errorMessage =
          'This camera mode could not be configured right now. Tap Retry to try again.';
      return;
    }

    _status = CameraViewStatus.error;
    _errorMessage = friendlyErrorMessage(code);
  }

  /// Maps raw platform error codes to concise, user-friendly text.
  /// Never returns raw Java stack traces or internal exception dumps.
  @visibleForTesting
  static String friendlyErrorMessage(String code) {
    switch (code) {
      case 'cameraNotReadable':
      case 'CameraInUse':
        return 'The camera is currently in use by another app. Close it and tap Retry.';
      case 'cameraDisconnected':
        return 'The camera disconnected unexpectedly. Tap Retry to reconnect.';
      default:
        return 'Could not start the camera preview. Please try again.';
    }
  }

  Future<void> _waitForPendingDispose() async {
    final pending = _pendingDispose;
    if (pending != null) {
      await pending;
    }
  }

  Future<void> _safeDisposeController(CameraController? controller) async {
    if (controller == null) return;
    try {
      await controller.dispose();
    } catch (_) {
      // Never mask an earlier CameraException during cleanup.
    }
  }

  Future<void> _releaseController({required bool notify}) async {
    final previous = _controller;
    if (previous == null) return;

    _controller = null;
    previous.removeListener(_handleControllerUpdate);
    if (notify) {
      _safeNotify();
    }

    final disposeFuture = _safeDisposeController(previous);
    _pendingDispose = disposeFuture;
    try {
      await disposeFuture;
    } finally {
      if (_pendingDispose == disposeFuture) {
        _pendingDispose = null;
      }
    }
  }

  bool _isStale(int token) => _disposed || token != _initToken;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _initToken++;
    final previous = _controller;
    _controller = null;
    if (previous != null) {
      previous.removeListener(_handleControllerUpdate);
      _safeDisposeController(previous);
    }
    super.dispose();
  }
}
