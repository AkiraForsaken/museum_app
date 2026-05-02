import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/artifact/artifact_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/map/map_screen.dart';
import '../features/room/room_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/rewards/rewards_screen.dart';
import '../features/scan/scan_screen.dart';
import '../services/auth_service.dart';

final _authNotifier = AuthChangeNotifier();

final router = GoRouter(
  initialLocation: '/',
  refreshListenable: _authNotifier,
  redirect: (context, state) {
    final loggedIn = AuthService.currentUser != null;
    final isAuthRoute =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    final isPublicRoute =
        state.matchedLocation == '/' ||
        state.matchedLocation == '/map' ||
        state.matchedLocation.startsWith('/rooms/') ||
        state.matchedLocation.startsWith('/artifacts/');

    if (!loggedIn && !isAuthRoute && !isPublicRoute) return '/login';
    if (loggedIn && isAuthRoute) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    // GoRoute(path: '/selection', builder: (context, state) => const SelectionScreen()),
    GoRoute(path: '/map', builder: (context, state) => const MapScreen()),
    GoRoute(
      path: '/rooms/:id',
      builder: (context, state) =>
          RoomScreen(roomId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/artifacts/:id',
      builder: (context, state) =>
          ArtifactScreen(artifactId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    GoRoute(
      path: '/rewards',
      builder: (context, state) => const RewardsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    // ── Task flow ───────────────────────────────────────────────────────
    // GoRoute(path: '/current-task', builder: (context, state) => const TaskScreen()),
    // GoRoute(path: '/task-summary', builder: (context, state) => const TaskSummaryScreen()),
  ],
);
