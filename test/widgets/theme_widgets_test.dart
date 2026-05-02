import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_app/theme/app_colors.dart';
import 'package:museum_app/theme/app_theme.dart';
import 'package:museum_app/widgets/audio_player_card.dart';
import 'package:museum_app/widgets/info_chip.dart';
import 'package:museum_app/widgets/section_header.dart';
import 'package:museum_app/widgets/tip_card.dart';

void main() {
  testWidgets('AppTheme.light exposes the shared color system', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: SizedBox()),
      ),
    );

    final theme = Theme.of(
      tester.element(find.byType(Scaffold)),
    );

    expect(theme.scaffoldBackgroundColor, AppColors.surface);
    expect(theme.colorScheme.primary, AppColors.brand);
    expect(theme.colorScheme.surface, AppColors.surface);
  });

  testWidgets('InfoChip renders label across variants', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              InfoChip(label: 'POPULAR'),
              InfoChip(label: '45 MIN TOUR', variant: InfoChipVariant.outlined),
            ],
          ),
        ),
      ),
    );

    expect(find.text('POPULAR'), findsOneWidget);
    expect(find.text('45 MIN TOUR'), findsOneWidget);
  });

  testWidgets('shared informational widgets render expected copy', (
    tester,
  ) async {
    var tapCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              const SectionHeader(
                title: 'Overview of the Room',
                eyebrow: 'Featured Section',
              ),
              AudioPlayerCard(
                duration: const Duration(minutes: 3, seconds: 45),
                onPressed: () {
                  tapCount += 1;
                },
              ),
              const TipCard(
                body:
                    'Look through the eyepiece at exactly 2 PM to see the '
                    'simulated constellation alignment.',
              ),
              const TipCard(
                variant: TipCardVariant.didYouKnow,
                body: 'The earliest steam engine designs were centuries early.',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('FEATURED SECTION'), findsOneWidget);
    expect(find.text('Overview of the Room'), findsOneWidget);
    expect(find.text('Audio Guide'), findsOneWidget);
    expect(find.text('03:45'), findsOneWidget);
    expect(find.text('EXPLORER\'S TIP'), findsOneWidget);
    expect(find.text('DID YOU KNOW?'), findsOneWidget);

    await tester.tap(find.text('Audio Guide'));
    await tester.pump();

    expect(tapCount, 1);
  });
}
