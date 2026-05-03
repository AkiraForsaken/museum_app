enum ChallengeKind { multipleChoice, trueFalse, ordering }

class ChallengeQuestion {
  ChallengeQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.hint,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? hint;
  final String explanation;

  ChallengeQuestion copyWith({
    String? id,
    String? prompt,
    List<String>? options,
    int? correctIndex,
    Object? hint = _sentinel,
    String? explanation,
  }) {
    return ChallengeQuestion(
      id: id ?? this.id,
      prompt: prompt ?? this.prompt,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      hint: identical(hint, _sentinel) ? this.hint : hint as String?,
      explanation: explanation ?? this.explanation,
    );
  }
}

class Challenge {
  Challenge({
    required this.id,
    required this.artifactId,
    required this.kind,
    required this.questions,
    required this.rewardPoints,
  });

  final String id;
  final String artifactId;
  final ChallengeKind kind;
  final List<ChallengeQuestion> questions;
  final int rewardPoints;

  Challenge copyWith({
    String? id,
    String? artifactId,
    ChallengeKind? kind,
    List<ChallengeQuestion>? questions,
    int? rewardPoints,
  }) {
    return Challenge(
      id: id ?? this.id,
      artifactId: artifactId ?? this.artifactId,
      kind: kind ?? this.kind,
      questions: questions ?? this.questions,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }
}

const Object _sentinel = Object();
