import '../models/artifact.dart';
import '../models/quest.dart';
import '../models/quest_completion.dart';
import '../models/room.dart';

class MockMuseumData {
  static const universeHeroImageUrl =
      'https://www.figma.com/api/mcp/asset/e17e91c3-7e33-4162-b236-c5426eb0d1b6';
  static const galileanTelescopeImageUrl =
      'https://www.figma.com/api/mcp/asset/edde7ea8-101d-4af4-bc67-ba2dacdeca02';
  static const solarSystemModelImageUrl =
      'https://www.figma.com/api/mcp/asset/0d88fb3d-6bcb-4d33-8779-9788f297d75f';
  static const brassCompassImageUrl =
      'https://www.figma.com/api/mcp/asset/97b35f29-7d71-4fd3-b9b0-6f0d1f86f03c';
  static const astrolabeImageUrl =
      'https://www.figma.com/api/mcp/asset/aded29c7-75e6-4553-9466-2f3117f7ca34';
  static const marineChronometerImageUrl =
      'https://www.figma.com/api/mcp/asset/2de862a6-8135-48d2-8907-e6bfd3bb5e2e';
  static const grandInventorBadgeIconUrl =
      'https://www.figma.com/api/mcp/asset/9008c6aa-9a6b-4a21-9f6a-9a1988c0a742';

  static final List<Room> rooms = [
    Room(
      id: 'room-universe-stars',
      title: 'Universe & The Stars',
      floor: 'Floor 3',
      wing: 'Wing A',
      durationMin: 45,
      category: 'POPULAR',
      heroImageUrl: universeHeroImageUrl,
      overview:
          'Step into a journey through time and space. The Astronomy Room '
          'showcases humanity\'s quest to understand the heavens, from early '
          'stargazing tools to modern deep-space imagery. Explore how our '
          'perception of the universe has evolved through centuries of '
          'scientific breakthroughs.',
      artifactIds: const [
        'artifact-galilean-telescope',
        'artifact-solar-system-model',
      ],
      explorerTip:
          'Look through the eyepiece of the center telescope at exactly 2 PM '
          'to see the simulated constellation alignment!',
    ),
    Room(
      id: 'room-big-bang',
      title: 'Big Bang Room',
      floor: 'Floor 1',
      wing: 'Wing C',
      durationMin: 30,
      category: 'IMMERSIVE',
      heroImageUrl: universeHeroImageUrl,
      overview:
          'This gallery traces the earliest moments of the cosmos through '
          'light, sound, and scientific models. Visitors follow how matter, '
          'time, and the first stars emerged from the universe\'s explosive '
          'beginning.',
      artifactIds: const ['artifact-astrolabe'],
      explorerTip:
          'Watch for the pulse markers near the entrance. They line up with '
          'the QR checkpoint used in Chapter 1 quests.',
    ),
    Room(
      id: 'room-royal-academy-archives',
      title: 'Royal Academy Archives',
      floor: 'Floor 2',
      wing: 'Wing B',
      durationMin: 35,
      category: 'RARE COLLECTION',
      heroImageUrl: marineChronometerImageUrl,
      overview:
          'The Royal Academy Archives preserve experimental sketches, court '
          'records, and hidden blueprints from early scientific societies. '
          'The room focuses on how ideas moved from theory to instrument '
          'design during the scientific revolution.',
      artifactIds: const [
        'artifact-brass-compass',
        'artifact-marine-chronometer',
      ],
      explorerTip:
          'Blueprint drawers are labeled by discipline. Start with navigation '
          'and horology if you are hunting the hidden academy clues.',
    ),
  ];

  static final List<Artifact> artifacts = [
    Artifact(
      id: 'artifact-galilean-telescope',
      name: 'Galilean Telescope',
      heroImageUrl: galileanTelescopeImageUrl,
      tags: const ['ASTRONOMY', '17TH CENTURY'],
      origin: 'Italy',
      materials: 'Wood, Leather, Glass',
      audioUrl: 'https://example.com/audio/galilean-telescope.mp3',
      audioDuration: const Duration(minutes: 2, seconds: 40),
      description:
          'A reproduction inspired by Galileo\'s early refracting telescope, '
          'showing the compact tube and simple lens arrangement that changed '
          'how people observed the night sky.',
      historicalSignificance:
          'Instruments like this helped transform astronomy from naked-eye '
          'observation into evidence-driven science, revealing moons, phases, '
          'and planetary detail unseen before.',
      relatedArtifactIds: const ['artifact-solar-system-model'],
      roomId: 'room-universe-stars',
    ),
    Artifact(
      id: 'artifact-solar-system-model',
      name: 'Solar System Model',
      heroImageUrl: solarSystemModelImageUrl,
      tags: const ['ASTRONOMY', '18TH CENTURY'],
      origin: 'England',
      materials: 'Brass, Painted Wood',
      audioUrl: 'https://example.com/audio/solar-system-model.mp3',
      audioDuration: const Duration(minutes: 3, seconds: 10),
      description:
          'An orrery-style teaching model used to explain orbital motion, '
          'planetary order, and the mechanical harmony of the solar system.',
      historicalSignificance:
          'Solar system models translated abstract celestial theories into '
          'physical demonstrations, making Enlightenment astronomy legible to '
          'students, patrons, and the public.',
      relatedArtifactIds: const ['artifact-galilean-telescope'],
      roomId: 'room-universe-stars',
    ),
    Artifact(
      id: 'artifact-brass-compass',
      name: 'Maritime Brass Compass',
      heroImageUrl: brassCompassImageUrl,
      tags: const ['SCIENCE & NAVIGATION', '18TH CENTURY'],
      origin: 'Italy',
      materials: 'Brass, Glass',
      audioUrl: 'https://example.com/audio/maritime-brass-compass.mp3',
      audioDuration: const Duration(minutes: 3, seconds: 45),
      description:
          'This meticulously crafted brass compass features a hand-engraved '
          'rose and a balanced magnetic needle. Such instruments were '
          'critical for oceanic navigation during the height of European '
          'maritime exploration.',
      historicalSignificance:
          'Reliable magnetic compasses extended the reach of scientific and '
          'commercial voyages, enabling longer sea routes and more accurate '
          'mapping across the Mediterranean and beyond.',
      relatedArtifactIds: const [
        'artifact-astrolabe',
        'artifact-marine-chronometer',
      ],
      roomId: 'room-royal-academy-archives',
    ),
    Artifact(
      id: 'artifact-astrolabe',
      name: 'Astrolabe',
      heroImageUrl: astrolabeImageUrl,
      tags: const ['NAVIGATION', 'EARLY MODERN ERA'],
      origin: 'Ottoman Empire',
      materials: 'Brass',
      audioUrl: 'https://example.com/audio/astrolabe.mp3',
      audioDuration: const Duration(minutes: 2, seconds: 55),
      description:
          'A precision instrument used to map the altitude of stars and the '
          'sun, helping scholars and navigators connect the sky to earthly '
          'position.',
      historicalSignificance:
          'The astrolabe represents a bridge between astronomy, geography, '
          'and seafaring, demonstrating how scientific tools traveled across '
          'cultures long before industrial globalization.',
      relatedArtifactIds: const [
        'artifact-brass-compass',
        'artifact-marine-chronometer',
      ],
      roomId: 'room-big-bang',
    ),
    Artifact(
      id: 'artifact-marine-chronometer',
      name: 'Marine Chronometer',
      heroImageUrl: marineChronometerImageUrl,
      tags: const ['HOROLOGY', '18TH CENTURY'],
      origin: 'Britain',
      materials: 'Brass, Steel, Glass',
      audioUrl: 'https://example.com/audio/marine-chronometer.mp3',
      audioDuration: const Duration(minutes: 4, seconds: 5),
      description:
          'A shipboard timekeeper designed to remain stable at sea, allowing '
          'navigators to compare local solar time with a reference meridian.',
      historicalSignificance:
          'Accurate chronometers solved the longitude problem, making them one '
          'of the most consequential instruments in the history of navigation.',
      relatedArtifactIds: const [
        'artifact-brass-compass',
        'artifact-astrolabe',
      ],
      roomId: 'room-royal-academy-archives',
    ),
  ];

  static final List<Quest> quests = [
    Quest(
      id: 'quest-01',
      chapter: 1,
      chapterTitle: 'The Beginning of an Era',
      taskNumber: 'Task 01',
      title: 'Searching for the Origin',
      category: 'VISIBLE OBJECTS',
      difficulty: 'BASIC',
      storyline:
          'Deep within the cosmic silence, a mysterious signal pulse was '
          'detected from the Big Bang Room. It whispers of a time before '
          'light, an origin waiting to be rediscovered by those who dare to '
          'look.',
      targetRoomId: 'room-big-bang',
      targetArtifactId: null,
      targetLocationLabel: 'Big Bang Room (Floor 1)',
      entryHint: 'Scan QR at room entrance',
      rewardPoints: 500,
      rewardBadgeIds: const ['badge-origin-seeker'],
      hints: const [
        'Follow the signal markers from the main map toward Floor 1, Wing C.',
        'The checkpoint is placed near the entrance timeline wall.',
        'Look for the QR plaque beside the first cosmic timeline panel.',
      ],
      progress: 0.0,
      status: QuestStatus.available,
    ),
    Quest(
      id: 'quest-02',
      chapter: 2,
      chapterTitle: 'Secrets of the Academy',
      taskNumber: 'Task 02',
      title: 'Hidden Blueprints',
      category: 'ARCHIVAL DISCOVERY',
      difficulty: 'INTERMEDIATE',
      storyline:
          'Inside the Royal Academy Archives, fragments of forgotten designs '
          'have resurfaced. Reassemble the blueprint trail and uncover the '
          'inventors who quietly shaped the age of exploration.',
      targetRoomId: 'room-royal-academy-archives',
      targetArtifactId: 'artifact-marine-chronometer',
      targetLocationLabel: 'Royal Academy Archives (Floor 2)',
      entryHint: 'Inspect the navigation drawers for hidden blueprint seals',
      rewardPoints: 500,
      rewardBadgeIds: const ['badge-grand-inventor'],
      hints: const [
        'Search the archive shelves linked to navigation and horology.',
        'Cross-reference the compass and chronometer exhibits to unlock clues.',
        'The final blueprint is hidden behind the academy instrument registry.',
      ],
      progress: 0.0,
      status: QuestStatus.available,
    ),
  ];

  static final Map<String, QuestCompletion> completions = {
    'quest-01': QuestCompletion(
      questId: 'quest-01',
      pointsEarned: 500,
      totalPointsAfter: 2250,
      badgeName: 'Origin Seeker',
      badgeIconUrl: grandInventorBadgeIconUrl,
      badgeDescription:
          'Earned for tracing the first signal back to the Big Bang Room.',
      didYouKnowFact:
          'The cosmic microwave background is often described as the oldest '
          'light still detectable in the universe.',
      completedAt: DateTime(2026, 5, 2, 10, 0),
    ),
    'quest-02': QuestCompletion(
      questId: 'quest-02',
      pointsEarned: 500,
      totalPointsAfter: 2750,
      badgeName: 'Grand Inventor',
      badgeIconUrl: grandInventorBadgeIconUrl,
      badgeDescription:
          'Earned for discovering all hidden blueprints in the Royal Academy '
          'archives.',
      didYouKnowFact:
          'The earliest steam engine designs were actually developed over '
          '2,000 years ago, long before the industrial revolution.',
      completedAt: DateTime(2026, 5, 2, 10, 30),
    ),
  };
}
