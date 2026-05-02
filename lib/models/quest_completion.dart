class QuestCompletion {
  QuestCompletion({
    required this.questId,
    required this.pointsEarned,
    required this.totalPointsAfter,
    required this.badgeName,
    required this.badgeIconUrl,
    required this.badgeDescription,
    required this.didYouKnowFact,
    required this.completedAt,
  });

  final String questId;
  final int pointsEarned;
  final int totalPointsAfter;
  final String badgeName;
  final String badgeIconUrl;
  final String badgeDescription;
  final String didYouKnowFact;
  final DateTime completedAt;

  QuestCompletion copyWith({
    String? questId,
    int? pointsEarned,
    int? totalPointsAfter,
    String? badgeName,
    String? badgeIconUrl,
    String? badgeDescription,
    String? didYouKnowFact,
    DateTime? completedAt,
  }) {
    return QuestCompletion(
      questId: questId ?? this.questId,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      totalPointsAfter: totalPointsAfter ?? this.totalPointsAfter,
      badgeName: badgeName ?? this.badgeName,
      badgeIconUrl: badgeIconUrl ?? this.badgeIconUrl,
      badgeDescription: badgeDescription ?? this.badgeDescription,
      didYouKnowFact: didYouKnowFact ?? this.didYouKnowFact,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
