import '../models/artifact.dart';
import '../models/quest.dart';
import '../models/quest_completion.dart';
import '../models/room.dart';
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
}

class InMemoryMuseumRepository implements MuseumRepository {
  InMemoryMuseumRepository()
    : _rooms = {for (final room in MockMuseumData.rooms) room.id: room},
      _artifacts = {
        for (final artifact in MockMuseumData.artifacts) artifact.id: artifact,
      },
      _quests = {for (final quest in MockMuseumData.quests) quest.id: quest},
      _completions = Map<String, QuestCompletion>.from(
        MockMuseumData.completions,
      );

  final Map<String, Room> _rooms;
  final Map<String, Artifact> _artifacts;
  final Map<String, Quest> _quests;
  final Map<String, QuestCompletion> _completions;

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

    _quests[questId] = quest.copyWith(
      status: QuestStatus.completed,
      progress: 1.0,
    );
    _activeQuestId = null;
    return _requireCompletion(questId);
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
  Future<Quest> getQuestById(String id) async {
    return _requireQuest(id);
  }

  @override
  Future<Room> getRoomById(String id) async {
    return _requireRoom(id);
  }

  Artifact _requireArtifact(String id) {
    final artifact = _artifacts[id];
    if (artifact == null) {
      throw StateError('Artifact not found: $id');
    }
    return artifact;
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

  Room _requireRoom(String id) {
    final room = _rooms[id];
    if (room == null) {
      throw StateError('Room not found: $id');
    }
    return room;
  }
}
