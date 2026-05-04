import 'artifact.dart';
import 'quest.dart';

enum MissionStepKind { reachRoom, scanArtifact, takeChallenge, complete }

class MissionStep {
  const MissionStep({
    required this.kind,
    required this.title,
    required this.hint,
    required this.done,
    this.targetId,
  });

  final MissionStepKind kind;
  final String title;
  final String? hint; // e.g. 'room:BANG' or 'artifact:ASTR'
  final bool done;
  final String? targetId;
}

/// Pure derivation: builds the ordered list of mission steps for a given quest.
/// Step semantics:
///   - Step 1 = reach the target room (room scan).
///   - For artifact-target quests: step 2 = scan that artifact, optional step 3 = take challenge.
///   - For room-only quests: step 2..N = scan each artifact in the target room.
List<MissionStep> deriveMissionSteps({
  required Quest quest,
  required String targetRoomName,
  required List<Artifact> targetRoomArtifacts,
  required Set<String> visitedRoomIds,
  required Set<String> visitedArtifactIds,
  required Map<String, String> roomCodeMap,
  required Map<String, String> artifactCodeMap,
  required bool hasChallengeForArtifact,
}) {
  String roomCodeFor(String roomId) {
    for (final entry in roomCodeMap.entries) {
      if (entry.value == roomId) return entry.key;
    }
    return roomId;
  }

  String artifactCodeFor(String artifactId) {
    for (final entry in artifactCodeMap.entries) {
      if (entry.value == artifactId) return entry.key;
    }
    return artifactId;
  }

  final steps = <MissionStep>[
    MissionStep(
      kind: MissionStepKind.reachRoom,
      title: 'Reach $targetRoomName',
      hint: 'room:${roomCodeFor(quest.targetRoomId)}',
      done: visitedRoomIds.contains(quest.targetRoomId),
      targetId: quest.targetRoomId,
    ),
  ];

  if (quest.targetArtifactId != null) {
    final targetId = quest.targetArtifactId!;
    final targetArtifact = targetRoomArtifacts.firstWhere(
      (a) => a.id == targetId,
      orElse: () => targetRoomArtifacts.isNotEmpty
          ? targetRoomArtifacts.first
          : Artifact(
              id: targetId,
              name: targetId,
              heroImageUrl: '',
              tags: const [],
              origin: '',
              materials: '',
              audioUrl: '',
              audioDuration: Duration.zero,
              description: '',
              historicalSignificance: '',
              relatedArtifactIds: const [],
              roomId: quest.targetRoomId,
            ),
    );
    steps.add(
      MissionStep(
        kind: MissionStepKind.scanArtifact,
        title: 'Scan ${targetArtifact.name}',
        hint: 'artifact:${artifactCodeFor(targetId)}',
        done: visitedArtifactIds.contains(targetId),
        targetId: targetId,
      ),
    );
    if (hasChallengeForArtifact) {
      steps.add(
        MissionStep(
          kind: MissionStepKind.takeChallenge,
          title: 'Take Bonus Challenge',
          hint: null,
          // Marked done lazily via quest.progress reaching 1.0; not strictly tracked.
          done: visitedArtifactIds.contains(targetId),
          targetId: targetId,
        ),
      );
    }
  } else {
    for (final artifact in targetRoomArtifacts) {
      steps.add(
        MissionStep(
          kind: MissionStepKind.scanArtifact,
          title: 'Scan ${artifact.name}',
          hint: 'artifact:${artifactCodeFor(artifact.id)}',
          done: visitedArtifactIds.contains(artifact.id),
          targetId: artifact.id,
        ),
      );
    }
  }

  return steps;
}

extension MissionStepListX on List<MissionStep> {
  /// Index of the first step not yet done. Returns length when all done.
  int get currentIndex {
    for (var i = 0; i < length; i++) {
      if (!this[i].done) return i;
    }
    return length;
  }

  bool get allDone => every((step) => step.done);

  int get doneCount => where((step) => step.done).length;
}
