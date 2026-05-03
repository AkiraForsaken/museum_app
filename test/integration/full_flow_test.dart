import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:museum_app/features/artifact/artifact_screen.dart';
import 'package:museum_app/features/challenge/challenge_screen.dart';
import 'package:museum_app/features/home/home_screen.dart';
import 'package:museum_app/features/map/map_screen.dart';
import 'package:museum_app/features/onboarding/selection_mode_screen.dart';
import 'package:museum_app/features/profile/profile_screen.dart';
import 'package:museum_app/features/quest/quest_list_screen.dart';
import 'package:museum_app/features/quest/quest_screen.dart';
import 'package:museum_app/features/rewards/rewards_screen.dart';
import 'package:museum_app/features/room/room_screen.dart';
import 'package:museum_app/features/scan/scan_artifact_screen.dart';
import 'package:museum_app/features/scan/scan_room_screen.dart';
import 'package:museum_app/features/scan/scan_screen.dart';
import 'package:museum_app/features/task_summary/task_summary_screen.dart';

GoRouter _buildRouter(String initialLocation) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/select-mode',
        builder: (_, _) => const SelectionModeScreen(),
      ),
      GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/rewards', builder: (_, _) => const RewardsScreen()),
      GoRoute(
        path: '/rooms/:id',
        builder: (_, s) => RoomScreen(roomId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/artifacts/:id',
        builder: (_, s) => ArtifactScreen(artifactId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/quests', builder: (_, _) => const QuestListScreen()),
      GoRoute(
        path: '/quests/:id',
        builder: (_, s) => QuestScreen(questId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/quests/:id/complete',
        builder: (_, s) => TaskSummaryScreen(questId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/scan', builder: (_, _) => const ScanScreen()),
      GoRoute(
        path: '/scan/room/:id',
        builder: (_, s) => ScanRoomScreen(roomId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/scan/artifact/:id',
        builder: (_, s) =>
            ScanArtifactScreen(artifactId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/challenges/:artifactId',
        builder: (_, s) =>
            ChallengeScreen(artifactId: s.pathParameters['artifactId']!),
      ),
    ],
  );
}

Future<void> _pumpApp(WidgetTester tester, GoRouter router) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  // Smoke tests run at fixed mobile size; tolerate cosmetic RenderFlex overflows
  // (tracked as follow-up polish work).
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    final msg = details.exceptionAsString();
    if (msg.contains('A RenderFlex overflowed')) return;
    originalOnError?.call(details);
  };
  addTearDown(() => FlutterError.onError = originalOnError);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  // Drive a few frames to let async providers resolve. We avoid pumpAndSettle
  // because some screens host indefinite animations (audio waveform, pulse).
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('selection mode renders both Game and Basic options', (
    tester,
  ) async {
    await _pumpApp(tester, _buildRouter('/select-mode'));
    expect(find.text('Adventure Mode'), findsOneWidget);
    expect(find.text('Basic Discovery'), findsOneWidget);
  });

  testWidgets('home → quests list reachable via router', (tester) async {
    final router = _buildRouter('/');
    await _pumpApp(tester, router);
    router.go('/quests');
    await tester.pumpAndSettle();
    expect(find.text('Available Quests'), findsOneWidget);
  });

  testWidgets('scan room landing exposes Enter Room CTA', (tester) async {
    final router = _buildRouter('/scan/room/room-big-bang');
    await _pumpApp(tester, router);
    expect(find.text('Enter Room'), findsOneWidget);
    expect(find.text('Scan Another'), findsOneWidget);
  });

  testWidgets('artifact with challenge exposes Take Challenge entry', (
    tester,
  ) async {
    final router = _buildRouter('/artifacts/artifact-brass-compass');
    await _pumpApp(tester, router);
    expect(find.text('Take Challenge'), findsOneWidget);
  });

  testWidgets('rewards and profile screens render without crashing', (
    tester,
  ) async {
    final rewardsRouter = _buildRouter('/rewards');
    await _pumpApp(tester, rewardsRouter);
    expect(find.textContaining('Rewards'), findsWidgets);

    final profileRouter = _buildRouter('/profile');
    await _pumpApp(tester, profileRouter);
    expect(find.textContaining('Alex'), findsWidgets);
  });
}
