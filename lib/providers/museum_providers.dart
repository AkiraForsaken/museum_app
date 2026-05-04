import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_museum_data.dart';
import '../data/museum_repository.dart';
import '../models/artifact.dart';
import '../models/badge.dart';
import '../models/challenge.dart';
import '../models/mission_step.dart';
import '../models/quest.dart';
import '../models/quest_completion.dart';
import '../models/reward_item.dart';
import '../models/room.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

final museumRepositoryProvider = Provider<MuseumRepository>(
  (ref) => InMemoryMuseumRepository(
    () => AuthService.currentUser?.uid ?? 'guest',
    displayNameProvider: () =>
        AuthService.currentUser?.displayName ??
        AuthService.currentUser?.email?.split('@').first ??
        'Explorer',
  ),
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
        ref.invalidate(currentUserProvider);
        return completion;
      };
    });

final markArtifactVisitedActionProvider =
    Provider<Future<void> Function(String)>((ref) {
      return (id) async {
        await ref.read(museumRepositoryProvider).markArtifactVisited(id);
        ref.invalidate(currentUserProvider);
        ref.invalidate(activeQuestProvider);
        ref.invalidate(availableQuestsProvider);
        ref.invalidate(visitedArtifactIdsProvider);
      };
    });

final abandonQuestActionProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(museumRepositoryProvider).abandonQuest();
    ref.invalidate(activeQuestProvider);
    ref.invalidate(availableQuestsProvider);
    ref.invalidate(visitedArtifactIdsProvider);
    ref.invalidate(visitedRoomIdsProvider);
  };
});

final visitedArtifactIdsProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(museumRepositoryProvider).getVisitedArtifactIds(),
);

final visitedRoomIdsProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(museumRepositoryProvider).getVisitedRoomIds(),
);

final markRoomVisitedActionProvider =
    Provider<Future<void> Function(String)>((ref) {
      return (id) async {
        await ref.read(museumRepositoryProvider).markRoomVisited(id);
        ref.invalidate(visitedRoomIdsProvider);
      };
    });

/// Derived: ordered mission steps for the current active quest.
/// Returns null when there is no active quest.
final missionStepsProvider = FutureProvider<List<MissionStep>?>((ref) async {
  final quest = await ref.watch(activeQuestProvider.future);
  if (quest == null) return null;

  final visitedRooms = await ref.watch(visitedRoomIdsProvider.future);
  final visitedArtifacts = await ref.watch(visitedArtifactIdsProvider.future);
  final roomArtifacts = await ref.watch(
    artifactsByRoomProvider(quest.targetRoomId).future,
  );
  final targetRoom = await ref.watch(
    roomByIdProvider(quest.targetRoomId).future,
  );

  bool hasChallenge = false;
  if (quest.targetArtifactId != null) {
    final ch = await ref.watch(
      challengeForArtifactProvider(quest.targetArtifactId!).future,
    );
    hasChallenge = ch != null;
  }

  return deriveMissionSteps(
    quest: quest,
    targetRoomName: targetRoom.title,
    targetRoomArtifacts: roomArtifacts,
    visitedRoomIds: visitedRooms,
    visitedArtifactIds: visitedArtifacts,
    roomCodeMap: MockMuseumData.roomCodeMap,
    artifactCodeMap: MockMuseumData.artifactCodeMap,
    hasChallengeForArtifact: hasChallenge,
  );
});
