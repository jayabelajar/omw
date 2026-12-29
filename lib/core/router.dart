import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../features/apps/apps_screen.dart';
import '../features/device/device_status_screen.dart';
import '../features/device/direct_watch_screen.dart';
import '../features/faces/face_editor_screen.dart';
import '../features/faces/faces_screen.dart';
import '../features/find/find_watch_screen.dart';
import '../features/health/health_screen.dart';
import '../features/health/watch_sync_screen.dart';
import '../features/home/home_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/pairing_screen.dart';
import '../features/onboarding/permissions_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/update/update_screen.dart';
import '../widgets/floating_nav_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/watch',
        builder: (context, state) {
          final device = state.extra;
          if (device is! Map || device['id'] is! String) {
            return const PairingScreen();
          }
          return DirectWatchScreen(
            key: ValueKey(device['id']),
            address: device['id'],
            name: device['name'] ?? 'META S1 Lite',
          );
        },
      ),
      GoRoute(
        path: '/watch-sync',
        builder: (context, state) => const WatchSyncScreen(),
      ),
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => const CupertinoPage(
          child: SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/pairing',
        pageBuilder: (context, state) => const CupertinoPage(
          child: PairingScreen(),
        ),
      ),
      GoRoute(
        path: '/permissions',
        pageBuilder: (context, state) => const CupertinoPage(
          child: PermissionsScreen(),
        ),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          final loc = state.matchedLocation;
          final index = switch (loc) {
            '/faces' => 1,
            '/apps' => 2,
            '/settings' => 3,
            _ => 0,
          };
          return Stack(
            children: [
              child,
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FloatingNavBar(
                  currentIndex: index,
                  onTap: (i) {
                    const targets = ['/home', '/faces', '/apps', '/settings'];
                    context.go(targets[i]);
                  },
                ),
              ),
            ],
          );
        },
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const CupertinoPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/faces',
            pageBuilder: (context, state) => const CupertinoPage(
              child: FacesScreen(),
            ),
          ),
          GoRoute(
            path: '/apps',
            pageBuilder: (context, state) => const CupertinoPage(
              child: AppsScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const CupertinoPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/device',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const CupertinoPage(
          child: DeviceStatusScreen(),
        ),
      ),
      GoRoute(
        path: '/faces/edit/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CupertinoPage(
          child: FaceEditorScreen(faceId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const CupertinoPage(
          child: NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: '/health',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const CupertinoPage(
          child: HealthScreen(),
        ),
      ),
      GoRoute(
        path: '/find',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const CupertinoPage(
          child: FindWatchScreen(),
        ),
      ),
      GoRoute(
        path: '/update',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const CupertinoPage(
          child: SoftwareUpdateScreen(),
        ),
      ),
    ],
  );
}
