import 'package:flutter_test/flutter_test.dart';
import 'package:museum_app/data/museum_repository.dart';

void main() {
  group('InMemoryMuseumRepository', () {
    test('returns seeded entities and resolves getById futures', () async {
      final repository = InMemoryMuseumRepository();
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

    group('badges', () {
      test('returns 4 seeded badges with earned states intact', () async {
        final repository = InMemoryMuseumRepository();
        final badges = await repository.getBadges();

        expect(badges, hasLength(4));
        expect(
          badges.where((badge) => badge.earned).map((badge) => badge.id),
          containsAll(<String>[
            'badge-grand-inventor',
            'badge-star-navigator',
            'badge-time-traveler',
          ]),
        );
        expect(
          badges
              .singleWhere((badge) => badge.id == 'badge-cosmic-cartographer')
              .earned,
          isFalse,
        );
      });
    });

    group('rewards', () {
      test(
        'returns 6 reward items and redeems points when affordable',
        () async {
          final repository = InMemoryMuseumRepository();

          final rewards = await repository.getRewardCatalog();
          final before = await repository.getCurrentUser();
          await repository.redeemReward('reward-museum-cafe-voucher');
          final after = await repository.getCurrentUser();

          expect(rewards, hasLength(6));
          expect(after.totalPoints, before.totalPoints - 200);
        },
      );
    });

    group('user', () {
      test('returns seeded current user profile', () async {
        final repository = InMemoryMuseumRepository();
        final user = await repository.getCurrentUser();

        expect(user.displayName, 'Alex Carter');
        expect(user.totalPoints, 2750);
        expect(user.badgeIds, hasLength(3));
      });
    });

    group('challenge', () {
      test('returns seeded challenges and scores attempts', () async {
        final repository = InMemoryMuseumRepository();
        final brassCompassChallenge = await repository.getChallengeForArtifact(
          'artifact-brass-compass',
        );
        final galileanChallenge = await repository.getChallengeForArtifact(
          'artifact-galilean-telescope',
        );
        final attempt = await repository.submitChallengeAnswer(
          'challenge-brass-compass',
          const [1, 1, 2],
        );

        expect(brassCompassChallenge, isNotNull);
        expect(galileanChallenge, isNotNull);
        expect(brassCompassChallenge!.questions, hasLength(3));
        expect(galileanChallenge!.questions, hasLength(3));
        expect(attempt.correctCount, 3);
        expect(attempt.pointsEarned, 150);
      });
    });
  });
}
