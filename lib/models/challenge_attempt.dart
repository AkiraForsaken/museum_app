class ChallengeAttempt {
  ChallengeAttempt({
    required this.challengeId,
    required this.correctCount,
    required this.totalQuestions,
    required this.pointsEarned,
    required this.submittedAt,
  });

  final String challengeId;
  final int correctCount;
  final int totalQuestions;
  final int pointsEarned;
  final DateTime submittedAt;

  ChallengeAttempt copyWith({
    String? challengeId,
    int? correctCount,
    int? totalQuestions,
    int? pointsEarned,
    DateTime? submittedAt,
  }) {
    return ChallengeAttempt(
      challengeId: challengeId ?? this.challengeId,
      correctCount: correctCount ?? this.correctCount,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }
}
