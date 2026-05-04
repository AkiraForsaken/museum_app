import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const defaultAudioAssetPath = 'audio/bigbang.mp3';

class AudioGuideService {
  final AudioPlayer player = AudioPlayer();

  String? _currentAsset;

  Future<void> toggle(String assetPath) async {
    if (assetPath.trim().isEmpty) {
      return;
    }
    debugPrint('[AudioGuideService] toggle asset: $assetPath');
    if (_currentAsset != assetPath) {
      await player.stop();
      _currentAsset = assetPath;
      await player.play(AssetSource(assetPath));
      return;
    }
    switch (player.state) {
      case PlayerState.playing:
        await player.pause();
      case PlayerState.paused:
        await player.resume();
      case PlayerState.stopped:
      case PlayerState.completed:
      case PlayerState.disposed:
        await player.play(AssetSource(assetPath));
    }
  }

  Future<void> seek(Duration position) => player.seek(position);

  Future<void> stop() async {
    await player.stop();
    _currentAsset = null;
  }

  void dispose() => player.dispose();
}

final audioGuideServiceProvider = Provider<AudioGuideService>((ref) {
  final service = AudioGuideService();
  ref.onDispose(service.dispose);
  return service;
});
