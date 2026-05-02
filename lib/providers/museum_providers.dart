import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/museum_repository.dart';
import '../models/artifact.dart';
import '../models/quest.dart';
import '../models/room.dart';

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

final activeQuestProvider = FutureProvider<Quest?>(
  (ref) => ref.watch(museumRepositoryProvider).getActiveQuest(),
);
