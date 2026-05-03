class UserProfile {
  UserProfile({
    required this.id,
    required this.displayName,
    required this.avatarUrl,
    required this.memberSince,
    required this.totalPoints,
    required this.questsCompleted,
    required this.artifactsDiscovered,
    required this.currentStreak,
    required this.badgeIds,
    required this.level,
  });

  final String id;
  final String displayName;
  final String avatarUrl;
  final String memberSince;
  final int totalPoints;
  final int questsCompleted;
  final int artifactsDiscovered;
  final int currentStreak;
  final List<String> badgeIds;
  final String level;

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? avatarUrl,
    String? memberSince,
    int? totalPoints,
    int? questsCompleted,
    int? artifactsDiscovered,
    int? currentStreak,
    List<String>? badgeIds,
    String? level,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      memberSince: memberSince ?? this.memberSince,
      totalPoints: totalPoints ?? this.totalPoints,
      questsCompleted: questsCompleted ?? this.questsCompleted,
      artifactsDiscovered: artifactsDiscovered ?? this.artifactsDiscovered,
      currentStreak: currentStreak ?? this.currentStreak,
      badgeIds: badgeIds ?? this.badgeIds,
      level: level ?? this.level,
    );
  }
}
