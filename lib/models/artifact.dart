class Artifact {
  Artifact({
    required this.id,
    required this.name,
    required this.heroImageUrl,
    required this.tags,
    required this.origin,
    required this.materials,
    required this.audioUrl,
    required this.audioDuration,
    required this.description,
    required this.historicalSignificance,
    required this.relatedArtifactIds,
    required this.roomId,
  });

  final String id;
  final String name;
  final String heroImageUrl;
  final List<String> tags;
  final String origin;
  final String materials;
  final String audioUrl;
  final Duration audioDuration;
  final String description;
  final String historicalSignificance;
  final List<String> relatedArtifactIds;
  final String roomId;

  Artifact copyWith({
    String? id,
    String? name,
    String? heroImageUrl,
    List<String>? tags,
    String? origin,
    String? materials,
    String? audioUrl,
    Duration? audioDuration,
    String? description,
    String? historicalSignificance,
    List<String>? relatedArtifactIds,
    String? roomId,
  }) {
    return Artifact(
      id: id ?? this.id,
      name: name ?? this.name,
      heroImageUrl: heroImageUrl ?? this.heroImageUrl,
      tags: tags ?? this.tags,
      origin: origin ?? this.origin,
      materials: materials ?? this.materials,
      audioUrl: audioUrl ?? this.audioUrl,
      audioDuration: audioDuration ?? this.audioDuration,
      description: description ?? this.description,
      historicalSignificance:
          historicalSignificance ?? this.historicalSignificance,
      relatedArtifactIds: relatedArtifactIds ?? this.relatedArtifactIds,
      roomId: roomId ?? this.roomId,
    );
  }
}
