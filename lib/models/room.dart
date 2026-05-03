class Room {
  Room({
    required this.id,
    required this.title,
    required this.floor,
    required this.wing,
    required this.floorNumber,
    required this.durationMin,
    required this.category,
    required this.heroImageUrl,
    required this.overview,
    required this.artifactIds,
    required this.explorerTip,
    required this.pinX,
    required this.pinY,
  });

  final String id;
  final String title;
  final String floor;
  final String wing;
  final int floorNumber;
  final int durationMin;
  final String category;
  final String heroImageUrl;
  final String overview;
  final List<String> artifactIds;
  final String explorerTip;
  final double pinX;
  final double pinY;

  Room copyWith({
    String? id,
    String? title,
    String? floor,
    String? wing,
    int? floorNumber,
    int? durationMin,
    String? category,
    String? heroImageUrl,
    String? overview,
    List<String>? artifactIds,
    String? explorerTip,
    double? pinX,
    double? pinY,
  }) {
    return Room(
      id: id ?? this.id,
      title: title ?? this.title,
      floor: floor ?? this.floor,
      wing: wing ?? this.wing,
      floorNumber: floorNumber ?? this.floorNumber,
      durationMin: durationMin ?? this.durationMin,
      category: category ?? this.category,
      heroImageUrl: heroImageUrl ?? this.heroImageUrl,
      overview: overview ?? this.overview,
      artifactIds: artifactIds ?? this.artifactIds,
      explorerTip: explorerTip ?? this.explorerTip,
      pinX: pinX ?? this.pinX,
      pinY: pinY ?? this.pinY,
    );
  }
}
