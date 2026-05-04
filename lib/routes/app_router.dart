import 'package:go_router/go_router.dart';

import '../features/artifact/artifact_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/challenge/challenge_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/map/map_screen.dart';
import '../features/onboarding/selection_mode_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/quest/quest_list_screen.dart';
import '../features/quest/quest_screen.dart';
import '../features/rewards/rewards_screen.dart';
import '../features/room/room_screen.dart';
import '../features/scan/scan_screen.dart';
import '../features/scan/scan_artifact_screen.dart';
import '../features/scan/scan_room_screen.dart';
import '../features/task_summary/task_summary_screen.dart';
import '../services/auth_service.dart';

final _authNotifier = AuthChangeNotifier();

final router = GoRouter(
  initialLocation: '/',
  refreshListenable: _authNotifier,
  redirect: (context, state) {
    final loggedIn = AuthService.currentUser != null;
    final loc = state.matchedLocation;
    final isAuthRoute = loc == '/login' || loc == '/register';
    final isPublicRoute =
        loc == '/' ||
        loc == '/home' ||
        loc == '/map' ||
        loc == '/quests' ||
        loc.startsWith('/quests/') ||
        loc.startsWith('/rooms/') ||
        loc.startsWith('/artifacts/');

    if (!loggedIn && !isAuthRoute && !isPublicRoute) return '/login';
    if (loggedIn && isAuthRoute) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/home',
      builder: (context, state) => const SelectionModeScreen(),
    ),
    GoRoute(
      path: '/select-mode',
      builder: (context, state) => const SelectionModeScreen(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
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
    GoRoute(
      path: '/challenges/:artifactId',
      builder: (context, state) =>
          ChallengeScreen(artifactId: state.pathParameters['artifactId']!),
    ),
    GoRoute(
      path: '/quests',
      builder: (context, state) => const QuestListScreen(),
    ),
    GoRoute(
      path: '/quests/:id',
      builder: (context, state) =>
          QuestScreen(questId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/quests/:id/complete',
      builder: (context, state) =>
          TaskSummaryScreen(questId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    GoRoute(
      path: '/scan/room/:id',
      builder: (context, state) =>
          ScanRoomScreen(roomId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/scan/artifact/:id',
      builder: (context, state) =>
          ScanArtifactScreen(artifactId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/rewards',
      builder: (context, state) => const RewardsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
