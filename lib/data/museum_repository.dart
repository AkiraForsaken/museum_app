import '../models/artifact.dart';
import '../models/badge.dart';
import '../models/challenge.dart';
import '../models/challenge_attempt.dart';
import '../models/quest.dart';
import '../models/quest_completion.dart';
import '../models/reward_item.dart';
import '../models/room.dart';
import '../models/user_profile.dart';
import 'mock_museum_data.dart';

abstract class MuseumRepository {
  Future<List<Room>> getAllRooms();
  Future<Room> getRoomById(String id);
  Future<Artifact> getArtifactById(String id);
  Future<List<Artifact>> getArtifactsByRoom(String roomId);
  Future<List<Quest>> getAvailableQuests();
  Future<Quest> getQuestById(String id);
  Future<Quest?> getActiveQuest();
  Future<void> acceptQuest(String questId);
  Future<QuestCompletion> completeQuest(String questId);
  Future<UserProfile> getCurrentUser();
  Future<List<Badge>> getBadges();
  Future<List<RewardItem>> getRewardCatalog();
  Future<Challenge?> getChallengeForArtifact(String artifactId);
  Future<ChallengeAttempt> submitChallengeAnswer(
    String challengeId,
    List<int> selectedIndexes,
  );
  Future<void> redeemReward(String rewardItemId);
}

class InsufficientPointsException implements Exception {
  InsufficientPointsException(this.requiredPoints, this.availablePoints);

  final int requiredPoints;
  final int availablePoints;

  @override
  String toString() {
    return 'InsufficientPointsException(required: $requiredPoints, available: $availablePoints)';
  }
}

class InMemoryMuseumRepository implements MuseumRepository {
  InMemoryMuseumRepository()
    : _rooms = {for (final room in MockMuseumData.rooms) room.id: room},
      _artifacts = {
        for (final artifact in MockMuseumData.artifacts) artifact.id: artifact,
      },
      _quests = {for (final quest in MockMuseumData.quests) quest.id: quest},
      _badges = {for (final badge in MockMuseumData.badges) badge.id: badge},
      _rewards = {
        for (final reward in MockMuseumData.rewards) reward.id: reward,
      },
      _challenges = {
        for (final challenge in MockMuseumData.challenges)
          challenge.id: challenge,
      },
      _completions = Map<String, QuestCompletion>.from(
        MockMuseumData.completions,
      ),
      _challengeAttempts = List<ChallengeAttempt>.from(
        MockMuseumData.challengeAttempts,
      ),
      _currentUser = MockMuseumData.currentUser;

  final Map<String, Room> _rooms;
  final Map<String, Artifact> _artifacts;
  final Map<String, Quest> _quests;
  final Map<String, Badge> _badges;
  final Map<String, RewardItem> _rewards;
  final Map<String, Challenge> _challenges;
  final Map<String, QuestCompletion> _completions;
  final List<ChallengeAttempt> _challengeAttempts;
  UserProfile _currentUser;

  String? _activeQuestId;

  @override
  Future<void> acceptQuest(String questId) async {
    final quest = _requireQuest(questId);

    // If another quest was active, send it back to "available" so the user
    // can switch missions freely without dead-locking.
    if (_activeQuestId != null && _activeQuestId != questId) {
      final prev = _quests[_activeQuestId];
      if (prev != null && prev.status == QuestStatus.inProgress) {
        _quests[_activeQuestId!] = prev.copyWith(
          status: QuestStatus.available,
          progress: 0,
        );
      }
    }

    _activeQuestId = questId;
    _quests[questId] = quest.copyWith(
      status: QuestStatus.inProgress,
      progress: quest.progress == 0 ? 0.2 : quest.progress,
    );
  }

  @override
  Future<QuestCompletion> completeQuest(String questId) async {
    final quest = _requireQuest(questId);
    if (_activeQuestId != questId) {
      throw StateError('Quest must be active before completion.');
    }

    final completion = _requireCompletion(questId);
    _quests[questId] = quest.copyWith(
      status: QuestStatus.completed,
      progress: 1.0,
    );
    _currentUser = _currentUser.copyWith(
      totalPoints: completion.totalPointsAfter,
      questsCompleted: _currentUser.questsCompleted + 1,
      badgeIds: _mergeBadgeIds(quest.rewardBadgeIds),
    );
    _markBadgesEarned(quest.rewardBadgeIds, completion.completedAt);
    _activeQuestId = null;
    return completion;
  }

  @override
  Future<Quest?> getActiveQuest() async {
    if (_activeQuestId == null) {
      return null;
    }
    return _requireQuest(_activeQuestId!);
  }

  @override
  Future<List<Quest>> getAvailableQuests() async {
    return _quests.values
        .where((quest) => quest.status == QuestStatus.available)
        .toList(growable: false);
  }

  @override
  Future<List<Badge>> getBadges() async {
    return _badges.values.toList(growable: false);
  }

  @override
  Future<List<Room>> getAllRooms() async {
    return _rooms.values.toList(growable: false);
  }

  @override
  Future<Artifact> getArtifactById(String id) async {
    return _requireArtifact(id);
  }

  @override
  Future<List<Artifact>> getArtifactsByRoom(String roomId) async {
    return _artifacts.values
        .where((artifact) => artifact.roomId == roomId)
        .toList(growable: false);
  }

  @override
  Future<Challenge?> getChallengeForArtifact(String artifactId) async {
    for (final challenge in _challenges.values) {
      if (challenge.artifactId == artifactId) {
        return challenge;
      }
    }
    return null;
  }

  @override
  Future<UserProfile> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<Quest> getQuestById(String id) async {
    return _requireQuest(id);
  }

  @override
  Future<List<RewardItem>> getRewardCatalog() async {
    return _rewards.values.toList(growable: false);
  }

  @override
  Future<Room> getRoomById(String id) async {
    return _requireRoom(id);
  }

  @override
  Future<void> redeemReward(String rewardItemId) async {
    final reward = _requireReward(rewardItemId);
    if (_currentUser.totalPoints < reward.costPoints) {
      throw InsufficientPointsException(
        reward.costPoints,
        _currentUser.totalPoints,
      );
    }
    _currentUser = _currentUser.copyWith(
      totalPoints: _currentUser.totalPoints - reward.costPoints,
    );
  }

  @override
  Future<ChallengeAttempt> submitChallengeAnswer(
    String challengeId,
    List<int> selectedIndexes,
  ) async {
    final challenge = _requireChallenge(challengeId);
    if (selectedIndexes.length != challenge.questions.length) {
      throw StateError(
        'Selected answers must match question count for challenge $challengeId.',
      );
    }

    var correctCount = 0;
    for (var index = 0; index < challenge.questions.length; index++) {
      if (challenge.questions[index].correctIndex == selectedIndexes[index]) {
        correctCount++;
      }
    }

    final pointsEarned = correctCount == challenge.questions.length
        ? challenge.rewardPoints
        : (challenge.rewardPoints * correctCount ~/ challenge.questions.length);
    final attempt = ChallengeAttempt(
      challengeId: challengeId,
      correctCount: correctCount,
      totalQuestions: challenge.questions.length,
      pointsEarned: pointsEarned,
      submittedAt: DateTime.now(),
    );

    _challengeAttempts.add(attempt);
    _currentUser = _currentUser.copyWith(
      totalPoints: _currentUser.totalPoints + pointsEarned,
    );
    return attempt;
  }

  Artifact _requireArtifact(String id) {
    final artifact = _artifacts[id];
    if (artifact == null) {
      throw StateError('Artifact not found: $id');
    }
    return artifact;
  }

  Challenge _requireChallenge(String id) {
    final challenge = _challenges[id];
    if (challenge == null) {
      throw StateError('Challenge not found: $id');
    }
    return challenge;
  }

  QuestCompletion _requireCompletion(String questId) {
    final completion = _completions[questId];
    if (completion == null) {
      throw StateError('Quest completion not found: $questId');
    }
    return completion;
  }

  Quest _requireQuest(String id) {
    final quest = _quests[id];
    if (quest == null) {
      throw StateError('Quest not found: $id');
    }
    return quest;
  }

  RewardItem _requireReward(String id) {
    final reward = _rewards[id];
    if (reward == null) {
      throw StateError('Reward not found: $id');
    }
    return reward;
  }

  Room _requireRoom(String id) {
    final room = _rooms[id];
    if (room == null) {
      throw StateError('Room not found: $id');
    }
    return room;
  }

  List<String> _mergeBadgeIds(List<String> rewardBadgeIds) {
    final merged = [..._currentUser.badgeIds];
    for (final badgeId in rewardBadgeIds) {
      if (!merged.contains(badgeId)) {
        merged.add(badgeId);
      }
    }
    return merged;
  }

  void _markBadgesEarned(List<String> badgeIds, DateTime earnedAt) {
    for (final badgeId in badgeIds) {
      final badge = _badges[badgeId];
      if (badge == null) {
        continue;
      }
      _badges[badgeId] = badge.copyWith(earned: true, earnedAt: earnedAt);
    }
  }
}
