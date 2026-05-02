import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:museum_app/features/room/room_screen.dart';
import 'package:museum_app/theme/app_theme.dart';

void main() {
  Widget buildTestApp() {
    return ProviderScope(
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: GoRouter(
          initialLocation: '/rooms/room-universe-stars',
          routes: [
            GoRoute(
              path: '/rooms/:id',
              builder: (context, state) =>
                  RoomScreen(roomId: state.pathParameters['id']!),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('renders mock room details and featured artifacts', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Universe & The Stars'), findsOneWidget);
    expect(find.text('Overview of the\nRoom'), findsOneWidget);
    expect(find.text('Featured Artifacts'), findsOneWidget);
    expect(find.text('Galilean Telescope'), findsOneWidget);
    expect(find.text('Solar System Model'), findsOneWidget);
    expect(find.text('EXPLORER\'S TIP'), findsOneWidget);
  });

  testWidgets('loading state is shown before room data resolves', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
