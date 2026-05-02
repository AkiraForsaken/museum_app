enum QuestStatus { available, inProgress, completed }

class Quest {
  Quest({
    required this.id,
    required this.chapter,
    required this.chapterTitle,
    required this.taskNumber,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.storyline,
    required this.targetRoomId,
    required this.targetArtifactId,
    required this.targetLocationLabel,
    required this.entryHint,
    required this.rewardPoints,
    required this.rewardBadgeIds,
    required this.hints,
    required this.progress,
    required this.status,
  });

  final String id;
  final int chapter;
  final String chapterTitle;
  final String taskNumber;
  final String title;
  final String category;
  final String difficulty;
  final String storyline;
  final String targetRoomId;
  final String? targetArtifactId;
  final String targetLocationLabel;
  final String entryHint;
  final int rewardPoints;
  final List<String> rewardBadgeIds;
  final List<String> hints;
  final double progress;
  final QuestStatus status;

  Quest copyWith({
    String? id,
    int? chapter,
    String? chapterTitle,
    String? taskNumber,
    String? title,
    String? category,
    String? difficulty,
    String? storyline,
    String? targetRoomId,
    Object? targetArtifactId = _sentinel,
    String? targetLocationLabel,
    String? entryHint,
    int? rewardPoints,
    List<String>? rewardBadgeIds,
    List<String>? hints,
    double? progress,
    QuestStatus? status,
  }) {
    return Quest(
      id: id ?? this.id,
      chapter: chapter ?? this.chapter,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      taskNumber: taskNumber ?? this.taskNumber,
      title: title ?? this.title,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      storyline: storyline ?? this.storyline,
      targetRoomId: targetRoomId ?? this.targetRoomId,
      targetArtifactId: identical(targetArtifactId, _sentinel)
          ? this.targetArtifactId
          : targetArtifactId as String?,
      targetLocationLabel: targetLocationLabel ?? this.targetLocationLabel,
      entryHint: entryHint ?? this.entryHint,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      rewardBadgeIds: rewardBadgeIds ?? this.rewardBadgeIds,
      hints: hints ?? this.hints,
      progress: progress ?? this.progress,
      status: status ?? this.status,
    );
  }
}

const Object _sentinel = Object();
