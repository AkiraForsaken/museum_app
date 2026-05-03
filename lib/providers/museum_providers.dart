import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/museum_repository.dart';
import '../models/artifact.dart';
import '../models/badge.dart';
import '../models/challenge.dart';
import '../models/quest.dart';
import '../models/quest_completion.dart';
import '../models/reward_item.dart';
import '../models/room.dart';
import '../models/user_profile.dart';

final museumRepositoryProvider = Provider<MuseumRepository>(
  (ref) => InMemoryMuseumRepository(),
);

final allRoomsProvider = FutureProvider<List<Room>>(
  (ref) => ref.watch(museumRepositoryProvider).getAllRooms(),
);

final roomByIdProvider = FutureProvider.family<Room, String>(
  (ref, id) => ref.watch(museumRepositoryProvider).getRoomById(id),
);

final artifactByIdProvider = FutureProvider.family<Artifact, String>(
  (ref, id) => ref.watch(museumRepositoryProvider).getArtifactById(id),
);

final artifactsByRoomProvider = FutureProvider.family<List<Artifact>, String>(
  (ref, roomId) =>
      ref.watch(museumRepositoryProvider).getArtifactsByRoom(roomId),
);

final availableQuestsProvider = FutureProvider<List<Quest>>(
  (ref) => ref.watch(museumRepositoryProvider).getAvailableQuests(),
);

final questByIdProvider = FutureProvider.family<Quest, String>(
  (ref, id) => ref.watch(museumRepositoryProvider).getQuestById(id),
);

final activeQuestProvider = FutureProvider<Quest?>(
  (ref) => ref.watch(museumRepositoryProvider).getActiveQuest(),
);

final selectedFloorProvider = NotifierProvider<SelectedFloorNotifier, int>(
  SelectedFloorNotifier.new,
);

final currentUserProvider = FutureProvider<UserProfile>(
  (ref) => ref.watch(museumRepositoryProvider).getCurrentUser(),
);

final badgesProvider = FutureProvider<List<Badge>>(
  (ref) => ref.watch(museumRepositoryProvider).getBadges(),
);

final rewardCatalogProvider = FutureProvider<List<RewardItem>>(
  (ref) => ref.watch(museumRepositoryProvider).getRewardCatalog(),
);

final challengeForArtifactProvider = FutureProvider.family<Challenge?, String>(
  (ref, artifactId) =>
      ref.watch(museumRepositoryProvider).getChallengeForArtifact(artifactId),
);

class SelectedFloorNotifier extends Notifier<int> {
  @override
  int build() => 2;

  void select(int floor) {
    state = floor;
  }
}

final rewardFilterProvider =
    NotifierProvider<RewardFilterNotifier, RewardType?>(
      RewardFilterNotifier.new,
    );

class RewardFilterNotifier extends Notifier<RewardType?> {
  @override
  RewardType? build() => null;

  void setFilter(RewardType? value) {
    state = value;
  }
}

/// Action: accept a quest. Invalidates [activeQuestProvider] +
/// [availableQuestsProvider] so any listening UI re-fetches.
final acceptQuestProvider = Provider<Future<void> Function(String questId)>((
  ref,
) {
  return (questId) async {
    await ref.read(museumRepositoryProvider).acceptQuest(questId);
    ref.invalidate(activeQuestProvider);
    ref.invalidate(availableQuestsProvider);
    ref.invalidate(questByIdProvider(questId));
  };
});

/// Action: complete a quest and return the resulting [QuestCompletion].
final completeQuestActionProvider =
    Provider<Future<QuestCompletion> Function(String questId)>((ref) {
      return (questId) async {
        final completion = await ref
            .read(museumRepositoryProvider)
            .completeQuest(questId);
        ref.invalidate(activeQuestProvider);
        ref.invalidate(availableQuestsProvider);
        ref.invalidate(questByIdProvider(questId));
        return completion;
      };
    });
