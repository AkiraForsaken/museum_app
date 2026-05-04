import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/audio_guide_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AudioPlayerCard extends ConsumerStatefulWidget {
  const AudioPlayerCard({
    super.key,
    required this.assetPath,
    this.label = 'Audio Guide',
    this.fallbackDuration = const Duration(minutes: 3, seconds: 45),
  });

  final String assetPath;
  final String label;

  /// Shown only until the player reports the real total duration.
  final Duration fallbackDuration;

  @override
  ConsumerState<AudioPlayerCard> createState() => _AudioPlayerCardState();
}

class _AudioPlayerCardState extends ConsumerState<AudioPlayerCard> {
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  PlayerState _state = PlayerState.stopped;

  @override
  void initState() {
    super.initState();
    final player = ref.read(audioGuideServiceProvider).player;
    player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _state = s);
    });
    player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _position = Duration.zero);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _state == PlayerState.playing;
    final total = _duration.inMilliseconds > 0
        ? _duration
        : widget.fallbackDuration;
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0050D5), Color(0xFF0045BC)],
        ),
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 80, 213, 0.25),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Material(
                color: Colors.white.withValues(alpha: 0.18),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => ref
                    .read(audioGuideServiceProvider)
                    .toggle(widget.assetPath),
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.surface,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.label,
                  style: AppText.subheader.copyWith(
                    color: AppColors.surface,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${_fmt(_position)} / ${_fmt(total)}',
                style: AppText.button.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.85),
                  fontSize: 13,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: AppColors.surface,
              inactiveTrackColor: AppColors.surface.withValues(alpha: 0.3),
              thumbColor: AppColors.surface,
              overlayColor: AppColors.surface.withValues(alpha: 0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: progress,
              onChanged: total.inMilliseconds == 0
                  ? null
                  : (value) {
                      final newPos = Duration(
                        milliseconds: (total.inMilliseconds * value).round(),
                      );
                      setState(() => _position = newPos);
                    },
              onChangeEnd: total.inMilliseconds == 0
                  ? null
                  : (value) {
                      final newPos = Duration(
                        milliseconds: (total.inMilliseconds * value).round(),
                      );
                      ref.read(audioGuideServiceProvider).seek(newPos);
                    },
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
