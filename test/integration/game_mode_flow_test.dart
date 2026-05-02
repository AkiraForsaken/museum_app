import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:museum_app/features/artifact/artifact_screen.dart';
import 'package:museum_app/features/home/home_screen.dart';
import 'package:museum_app/features/map/map_screen.dart';
import 'package:museum_app/features/quest/quest_list_screen.dart';
import 'package:museum_app/features/quest/quest_screen.dart';
import 'package:museum_app/features/room/room_screen.dart';
import 'package:museum_app/features/scan/scan_screen.dart';
import 'package:museum_app/features/task_summary/task_summary_screen.dart';

/// Test-only router. Mirrors the routes in [router] but skips the auth
/// redirect / Firebase listener so tests don't need Firebase init.
GoRouter _buildTestRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
      GoRoute(
        path: '/rooms/:id',
        builder: (_, s) => RoomScreen(roomId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/artifacts/:id',
        builder: (_, s) =>
            ArtifactScreen(artifactId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/quests', builder: (_, _) => const QuestListScreen()),
      GoRoute(
        path: '/quests/:id',
        builder: (_, s) => QuestScreen(questId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/quests/:id/complete',
        builder: (_, s) =>
            TaskSummaryScreen(questId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/scan', builder: (_, _) => const ScanScreen()),
    ],
  );
}

void main() {
  testWidgets('Game Mode flow navigates Home → Quests → Quest detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: _buildTestRouter()),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Home screen.
    final startBtn = find.text('Start Game Mode');
    expect(startBtn, findsOneWidget);

    await tester.ensureVisible(startBtn);
    await tester.pumpAndSettle();
    await tester.tap(startBtn, warnIfMissed: false);
    await tester.pumpAndSettle();

    // 2. Quest list screen.
    expect(find.text('Available Quests'), findsOneWidget);
    expect(find.text('Searching for the Origin'), findsOneWidget);

    await tester.tap(find.text('Searching for the Origin'));
    await tester.pumpAndSettle();

    // 3. Quest detail screen.
    expect(find.text('Task 01'), findsOneWidget);
    expect(find.text('Start Mission'), findsOneWidget);
    expect(find.text('View Task Hints'), findsOneWidget);
  });
}
