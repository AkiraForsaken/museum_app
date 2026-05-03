class Badge {
  Badge({
    required this.id,
    required this.name,
    required this.iconUrl,
    required this.description,
    required this.earned,
    required this.earnedAt,
  });

  final String id;
  final String name;
  final String iconUrl;
  final String description;
  final bool earned;
  final DateTime? earnedAt;

  Badge copyWith({
    String? id,
    String? name,
    String? iconUrl,
    String? description,
    bool? earned,
    Object? earnedAt = _sentinel,
  }) {
    return Badge(
      id: id ?? this.id,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      description: description ?? this.description,
      earned: earned ?? this.earned,
      earnedAt: identical(earnedAt, _sentinel)
          ? this.earnedAt
          : earnedAt as DateTime?,
    );
  }
}

const Object _sentinel = Object();
