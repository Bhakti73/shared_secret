import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/screens.dart';
import '../widgets/bottom_nav_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => BottomNavShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/files',
            builder: (context, state) => const FilesScreen(),
          ),
          GoRoute(
            path: '/view',
            builder: (context, state) => const ViewSecretScreen(),
          ),
          GoRoute(
            path: '/view/:fileId',
            builder: (context, state) => ViewSecretScreen(
              fileId: state.pathParameters['fileId'],
            ),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CreateSecretScreen(),
      ),
      GoRoute(
        path: '/create/configure',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ConfigureSplitScreen(),
      ),
      GoRoute(
        path: '/create/distribute',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DistributeScreen(),
      ),
      GoRoute(
        path: '/nearby',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NearbyDevicesScreen(),
      ),
      GoRoute(
        path: '/settings/trusted',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TrustedDevicesScreen(),
      ),
    ],
  );
}
