import 'package:flutter_test/flutter_test.dart';
import 'package:museum_app/data/museum_repository.dart';

void main() {
  group('InMemoryMuseumRepository', () {
    final repository = InMemoryMuseumRepository();

    test('returns seeded entities and resolves getById futures', () async {
      final rooms = await repository.getAllRooms();
      final universeArtifacts = await repository.getArtifactsByRoom(
        'room-universe-stars',
      );
      final bigBangArtifacts = await repository.getArtifactsByRoom(
        'room-big-bang',
      );
      final archivesArtifacts = await repository.getArtifactsByRoom(
        'room-royal-academy-archives',
      );
      final quests = await repository.getAvailableQuests();
      final room = await repository.getRoomById('room-universe-stars');
      final artifact = await repository.getArtifactById(
        'artifact-brass-compass',
      );
      final quest = await repository.getQuestById('quest-01');
      final activeQuest = await repository.getActiveQuest();

      expect(rooms, hasLength(3));
      expect(<String>{
        ...universeArtifacts.map((artifact) => artifact.id),
        ...bigBangArtifacts.map((artifact) => artifact.id),
        ...archivesArtifacts.map((artifact) => artifact.id),
      }, hasLength(5));
      expect(quests, hasLength(2));

      expect(room.title, 'Universe & The Stars');
      expect(artifact.name, 'Maritime Brass Compass');
      expect(quest.title, 'Searching for the Origin');
      expect(activeQuest, isNull);
    });
  });
}
