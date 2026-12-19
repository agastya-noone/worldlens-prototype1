import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/camera_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/saved_screen.dart';
import '../widgets/bottom_nav_bar.dart';

abstract final class WorldLensRoutes {
  static const String home = '/';
  static const String explore = '/explore';
  static const String saved = '/saved';
  static const String profile = '/profile';
  static const String camera = '/camera';
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Declarative router with a persistent 4-tab shell and a full-screen
/// WorldLens camera route pushed above the bottom navigation bar.
GoRouter createWorldLensRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: WorldLensRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _WorldLensShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: WorldLensRoutes.home,
                builder: (context, state) => HomeScreen(
                  onOpenCamera: () => context.push(WorldLensRoutes.camera),
                  onOpenExplore: () => context.go(WorldLensRoutes.explore),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: WorldLensRoutes.explore,
                builder: (context, state) => ExploreScreen(
                  onOpenCamera: () => context.push(WorldLensRoutes.camera),
                  onGoHome: () => context.go(WorldLensRoutes.home),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: WorldLensRoutes.saved,
                builder: (context, state) => SavedScreen(
                  onBrowseHome: () => context.go(WorldLensRoutes.home),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: WorldLensRoutes.profile,
                builder: (context, state) => ProfileScreen(
                  onOpenCamera: () => context.push(WorldLensRoutes.camera),
                  onOpenExplore: () => context.go(WorldLensRoutes.explore),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: WorldLensRoutes.camera,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final disableAnimations = MediaQuery.disableAnimationsOf(context);
          if (disableAnimations) {
            return NoTransitionPage<void>(
              key: state.pageKey,
              child: CameraScreen(
                onClose: () => _closeCamera(context),
              ),
            );
          }

          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 260),
            reverseTransitionDuration: const Duration(milliseconds: 220),
            child: CameraScreen(
              onClose: () => _closeCamera(context),
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: const Cubic(0.16, 1.0, 0.3, 1.0),
              );
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
          );
        },
      ),
    ],
  );
}

void _closeCamera(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(WorldLensRoutes.home);
  }
}

class _WorldLensShell extends StatelessWidget {
  const _WorldLensShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: WorldLensBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onSelectTab: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        onOpenCamera: () => context.push(WorldLensRoutes.camera),
      ),
    );
  }
}
