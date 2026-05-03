enum RewardType { discount, merchandise, experience }

class RewardItem {
  RewardItem({
    required this.id,
    required this.name,
    required this.type,
    required this.costPoints,
    required this.imageUrl,
    required this.description,
    required this.expiryLabel,
  });

  final String id;
  final String name;
  final RewardType type;
  final int costPoints;
  final String imageUrl;
  final String description;
  final String? expiryLabel;

  RewardItem copyWith({
    String? id,
    String? name,
    RewardType? type,
    int? costPoints,
    String? imageUrl,
    String? description,
    Object? expiryLabel = _sentinel,
  }) {
    return RewardItem(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      costPoints: costPoints ?? this.costPoints,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      expiryLabel: identical(expiryLabel, _sentinel)
          ? this.expiryLabel
          : expiryLabel as String?,
    );
  }
}

const Object _sentinel = Object();
