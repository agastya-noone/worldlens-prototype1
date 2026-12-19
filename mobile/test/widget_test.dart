import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/app.dart';
import 'package:worldlens/camera/camera_session_controller.dart';
import 'package:worldlens/screens/camera_screen.dart';
import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/theme/worldlens_theme.dart';

void main() {
  testWidgets('Home renders and opens camera screen with working back nav', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WorldLensApp());
    // Avoid pumpAndSettle(): HomeScreen displays an indeterminate loading
    // indicator while location lookup is in flight.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('WorldLens'), findsWidgets);
    expect(
      find.text('Point your camera. Discover nearby places.'),
      findsOneWidget,
    );
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Open Lens'));
    // Avoid pumpAndSettle(): CameraScreen displays an indeterminate loading
    // indicator while camera initialization is in flight.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CameraScreen), findsOneWidget);
    expect(find.byTooltip('Close camera'), findsOneWidget);
    expect(
      find.text('Starting camera').evaluate().isNotEmpty ||
          find.text('Camera Error').evaluate().isNotEmpty,
      isTrue,
    );

    await tester.tap(find.byTooltip('Close camera'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CameraScreen), findsNothing);
    expect(
      find.text('Point your camera. Discover nearby places.'),
      findsOneWidget,
    );
  });

  testWidgets('CameraScreen renders permission denied state cleanly', (
    WidgetTester tester,
  ) async {
    final controller = CameraSessionController(
      availableCamerasProvider: () async => throw CameraException(
        'CameraAccessDenied',
        'Permission denied by user.',
      ),
    );
    addTearDown(controller.dispose);

    await controller.initialize();

    final location = LocationSessionController();
    addTearDown(location.dispose);
    final compass = CompassSessionController(
      backend: const _UnavailableCompassBackend(),
    );
    addTearDown(compass.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: WorldLensTheme.dark,
        home: CameraScreen(
          sessionController: controller,
          locationController: location,
          compassController: compass,
          onClose: () {},
        ),
      ),
    );

    expect(find.text('Camera Access Needed'), findsOneWidget);
    expect(find.text('Allow Camera Access'), findsOneWidget);
  });

  test('CameraSessionController maps unavailable and permanently denied states',
      () async {
    final unavailable = CameraSessionController(
      availableCamerasProvider: () async => const [],
    );
    addTearDown(unavailable.dispose);
    await unavailable.initialize();
    expect(unavailable.status, CameraViewStatus.unavailable);

    final deniedForever = CameraSessionController(
      availableCamerasProvider: () async => throw CameraException(
        'CameraAccessDeniedWithoutPrompt',
        'Disabled in settings.',
      ),
    );
    addTearDown(deniedForever.dispose);
    await deniedForever.initialize();
    expect(deniedForever.status, CameraViewStatus.permissionPermanentlyDenied);
  });
}

class _UnavailableCompassBackend implements CompassBackend {
  const _UnavailableCompassBackend();

  @override
  Stream<double?>? get headingStream => null;
}
