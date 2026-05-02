class Room {
  Room({
    required this.id,
    required this.title,
    required this.floor,
    required this.wing,
    required this.durationMin,
    required this.category,
    required this.heroImageUrl,
    required this.overview,
    required this.artifactIds,
    required this.explorerTip,
  });

  final String id;
  final String title;
  final String floor;
  final String wing;
  final int durationMin;
  final String category;
  final String heroImageUrl;
  final String overview;
  final List<String> artifactIds;
  final String explorerTip;

  Room copyWith({
    String? id,
    String? title,
    String? floor,
    String? wing,
    int? durationMin,
    String? category,
    String? heroImageUrl,
    String? overview,
    List<String>? artifactIds,
    String? explorerTip,
  }) {
    return Room(
      id: id ?? this.id,
      title: title ?? this.title,
      floor: floor ?? this.floor,
      wing: wing ?? this.wing,
      durationMin: durationMin ?? this.durationMin,
      category: category ?? this.category,
      heroImageUrl: heroImageUrl ?? this.heroImageUrl,
      overview: overview ?? this.overview,
      artifactIds: artifactIds ?? this.artifactIds,
      explorerTip: explorerTip ?? this.explorerTip,
    );
  }
}
