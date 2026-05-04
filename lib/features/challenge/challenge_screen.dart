import '../../widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/challenge.dart';
import '../../models/challenge_attempt.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/info_chip.dart';
import '../../widgets/tip_card.dart';
import 'widgets/challenge_result_sheet.dart';
import 'widgets/option_tile.dart';
import 'widgets/question_progress.dart';

class ChallengeState {
  const ChallengeState({
    required this.currentIndex,
    required this.selectedAnswers,
    required this.submitted,
    required this.result,
  });

  final int currentIndex;
  final List<int?> selectedAnswers;
  final bool submitted;
  final ChallengeAttempt? result;

  ChallengeState copyWith({
    int? currentIndex,
    List<int?>? selectedAnswers,
    bool? submitted,
    Object? result = _sentinel,
  }) {
    return ChallengeState(
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      submitted: submitted ?? this.submitted,
      result: identical(result, _sentinel)
          ? this.result
          : result as ChallengeAttempt?,
    );
  }
}

const Object _sentinel = Object();

class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({super.key, required this.artifactId});

  final String artifactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artifactAsync = ref.watch(artifactByIdProvider(artifactId));
    final challengeAsync = ref.watch(challengeForArtifactProvider(artifactId));

    return FloatingScaffold(
      activeTab: null,
      backgroundColor: AppColors.surface,
      body: artifactAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (artifact) => challengeAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (challenge) {
            if (challenge == null) {
              // Defer pop + snackbar until after the current build frame so we
              // don't mutate Navigator state during build. Render a transient
              // spinner in the meantime.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'No challenge for this artifact — points already credited from your visit.',
                    ),
                  ),
                );
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/artifacts/$artifactId');
                }
              });
              return const Center(child: CircularProgressIndicator());
            }
            return _ChallengeContent(
              artifactId: artifactId,
              artifactName: artifact.name,
              artifactImageUrl: artifact.heroImageUrl,
              challenge: challenge,
            );
          },
        ),
      ),
    );
  }
}

class _ChallengeContent extends ConsumerStatefulWidget {
  const _ChallengeContent({
    required this.artifactId,
    required this.artifactName,
    required this.artifactImageUrl,
    required this.challenge,
  });

  final String artifactId;
  final String artifactName;
  final String artifactImageUrl;
  final Challenge challenge;

  @override
  ConsumerState<_ChallengeContent> createState() => _ChallengeContentState();
}

class _ChallengeContentState extends ConsumerState<_ChallengeContent> {
  late ChallengeState _state = ChallengeState(
    currentIndex: 0,
    selectedAnswers: List<int?>.filled(widget.challenge.questions.length, null),
    submitted: false,
    result: null,
  );

  void _selectAnswer(int index) {
    final answers = [..._state.selectedAnswers];
    answers[_state.currentIndex] = index;
    setState(() {
      _state = _state.copyWith(selectedAnswers: answers);
    });
  }

  Future<ChallengeAttempt?> _submit() async {
    final selected = _state.selectedAnswers[_state.currentIndex];
    if (selected == null) {
      return null;
    }

    if (_state.currentIndex < widget.challenge.questions.length - 1) {
      setState(() {
        _state = _state.copyWith(currentIndex: _state.currentIndex + 1);
      });
      return null;
    }

    final normalized = _state.selectedAnswers
        .map((value) => value ?? 0)
        .toList();
    final result = await ref
        .read(museumRepositoryProvider)
        .submitChallengeAnswer(widget.challenge.id, normalized);
    ref.invalidate(currentUserProvider);
    setState(() {
      _state = _state.copyWith(submitted: true, result: result);
    });
    return result;
  }

  void _reset() {
    setState(() {
      _state = ChallengeState(
        currentIndex: 0,
        selectedAnswers: List<int?>.filled(
          widget.challenge.questions.length,
          null,
        ),
        submitted: false,
        result: null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.challenge.questions[_state.currentIndex];
    final selected = _state.selectedAnswers[_state.currentIndex];

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 330,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(
                path: widget.artifactImageUrl,
                fit: BoxFit.cover,
                placeholder: (context, _) =>
                    Container(color: AppColors.surfaceAlt),
                errorWidget: (context, _, error) => Container(
                  color: AppColors.surfaceAlt,
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.brand,
                    size: 56,
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color.fromRGBO(0, 0, 0, 0.8)],
                    stops: [0.28, 1],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        Material(
                          color: Colors.white.withValues(alpha: 0.75),
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.pop(),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InfoChip(label: 'Challenge'),
                    const SizedBox(height: 14),
                    Text(
                      widget.artifactName,
                      style: AppText.pageTitle.copyWith(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -24),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F2C2F33),
                  blurRadius: 20,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Challenge',
                  style: AppText.sectionHeader.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.artifactName,
                  style: AppText.secondary.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 20),
                QuestionProgress(
                  current: _state.currentIndex + 1,
                  total: widget.challenge.questions.length,
                ),
                const SizedBox(height: 24),
                Text(
                  question.prompt,
                  style: AppText.pageTitle.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < question.options.length; i++) ...[
                  OptionTile(
                    label: question.options[i],
                    selected: selected == i,
                    onTap: () => _selectAnswer(i),
                  ),
                  if (i != question.options.length - 1)
                    const SizedBox(height: 12),
                ],
                const SizedBox(height: 18),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    title: Text(
                      'Hint',
                      style: AppText.button.copyWith(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    children: [
                      TipCard(
                        body:
                            question.hint ??
                            'Review the artifact details carefully.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selected == null
                        ? null
                        : () async {
                            final result = await _submit();
                            if (result == null || !context.mounted) return;
                            final activeQuest = ref
                                .read(activeQuestProvider)
                                .maybeWhen(
                                  data: (q) => q,
                                  orElse: () => null,
                                );
                            final isMissionTarget =
                                activeQuest?.targetArtifactId ==
                                widget.artifactId;
                            await showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => ChallengeResultSheet(
                                result: result,
                                isMissionTarget: isMissionTarget,
                                onCompleteMission: isMissionTarget
                                    ? () {
                                        Navigator.of(context).pop();
                                        context.go(
                                          '/quests/${activeQuest!.id}/complete',
                                        );
                                      }
                                    : null,
                                onDone: () {
                                  Navigator.of(context).pop();
                                  context.pop();
                                },
                                onTryAgain: () {
                                  _reset();
                                  Navigator.of(context).pop();
                                },
                              ),
                            );
                          },
                    child: Text(
                      _state.currentIndex ==
                              widget.challenge.questions.length - 1
                          ? 'Submit Answer'
                          : 'Next Question',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () =>
                      context.push('/scan/artifact/${widget.artifactId}'),
                  child: const Text('Back to Scan Artifact'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
