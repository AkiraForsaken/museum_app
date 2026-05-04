import '../models/artifact.dart';
import '../models/badge.dart';
import '../models/challenge.dart';
import '../models/challenge_attempt.dart';
import '../models/quest.dart';
import '../models/quest_completion.dart';
import '../models/reward_item.dart';
import '../models/room.dart';
import '../models/user_profile.dart';

class MockMuseumData {
  static const universeHeroImageUrl = 'assets/images/rooms/universe_hero.png';
  static const galileanTelescopeImageUrl =
      'assets/images/artifacts/galilean_telescope.png';
  static const solarSystemModelImageUrl =
      'assets/images/artifacts/solar_system_model.png';
  static const brassCompassImageUrl =
      'assets/images/artifacts/brass_compass.png';
  static const astrolabeImageUrl = 'assets/images/artifacts/astrolabe.png';
  static const marineChronometerImageUrl =
      'assets/images/artifacts/marine_chronometer.png';
  static const grandInventorBadgeIconUrl =
      'assets/images/badges/grand_inventor.png';
  static const alexCarterAvatarUrl = 'assets/images/avatars/alex_carter.jpg';
  static const museumCafeVoucherImageUrl =
      'assets/images/rewards/museum_cafe_voucher.jpg';
  static const toteBagImageUrl = 'assets/images/rewards/tote_bag.jpg';
  static const guidedTourImageUrl = 'assets/images/rewards/guided_tour.jpg';
  static const planetariumPassImageUrl =
      'assets/images/rewards/planetarium_pass.jpg';
  static const exhibitionCatalogImageUrl =
      'assets/images/rewards/exhibition_catalog.jpg';
  static const vipNightAccessImageUrl =
      'assets/images/rewards/vip_night_access.jpg';
  static const Map<String, String> roomCodeMap = {
    'UNIV': 'room-universe-stars',
    'BANG': 'room-big-bang',
    'ARCH': 'room-royal-academy-archives',
  };
  static const Map<String, String> artifactCodeMap = {
    'GLLT': 'artifact-galilean-telescope',
    'SOLR': 'artifact-solar-system-model',
    'COMP': 'artifact-brass-compass',
    'ASTR': 'artifact-astrolabe',
    'CHRN': 'artifact-marine-chronometer',
  };

  static final List<Room> rooms = [
    Room(
      id: 'room-universe-stars',
      title: 'Universe & The Stars',
      floor: 'Floor 3',
      wing: 'Wing A',
      floorNumber: 2,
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
      pinX: 0.6,
      pinY: 0.4,
    ),
    Room(
      id: 'room-big-bang',
      title: 'Big Bang Room',
      floor: 'Floor 1',
      wing: 'Wing C',
      floorNumber: 1,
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
      pinX: 0.45,
      pinY: 0.55,
    ),
    Room(
      id: 'room-royal-academy-archives',
      title: 'Royal Academy Archives',
      floor: 'Floor 2',
      wing: 'Wing B',
      floorNumber: 2,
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
      pinX: 0.3,
      pinY: 0.7,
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
      audioUrl: 'audio/universe&stars.mp3',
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
      audioUrl: 'audio/universe&stars.mp3',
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
      audioUrl: 'audio/royalacademy.mp3',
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
      audioUrl: 'audio/bigbang.mp3',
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
      audioUrl: 'audio/royalacademy.mp3',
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
      targetArtifactId: 'artifact-brass-compass',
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
      totalPointsAfter: 3250,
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
      totalPointsAfter: 3750,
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

  static final List<Badge> badges = [
    Badge(
      id: 'badge-grand-inventor',
      name: 'Grand Inventor',
      iconUrl: grandInventorBadgeIconUrl,
      description:
          'Awarded for uncovering the hidden blueprint trail inside the archives.',
      earned: true,
      earnedAt: DateTime(2026, 4, 28, 14, 30),
    ),
    Badge(
      id: 'badge-star-navigator',
      name: 'Star Navigator',
      iconUrl: grandInventorBadgeIconUrl,
      description:
          'Collected by successfully mapping celestial routes across the museum.',
      earned: true,
      earnedAt: DateTime(2026, 4, 17, 16, 0),
    ),
    Badge(
      id: 'badge-time-traveler',
      name: 'Time Traveler',
      iconUrl: grandInventorBadgeIconUrl,
      description:
          'Unlocked after maintaining a discovery streak across multiple visits.',
      earned: true,
      earnedAt: DateTime(2026, 4, 30, 9, 45),
    ),
    Badge(
      id: 'badge-cosmic-cartographer',
      name: 'Cosmic Cartographer',
      iconUrl: grandInventorBadgeIconUrl,
      description:
          'Reserved for explorers who chart every room pin on the museum map.',
      earned: false,
      earnedAt: null,
    ),
  ];

  static final List<RewardItem> rewards = [
    RewardItem(
      id: 'reward-museum-cafe-voucher',
      name: 'Museum Cafe Voucher',
      type: RewardType.discount,
      costPoints: 200,
      imageUrl: museumCafeVoucherImageUrl,
      description: 'Enjoy a handcrafted drink or pastry at the museum cafe.',
      expiryLabel: 'Valid 30 days',
    ),
    RewardItem(
      id: 'reward-tote-bag',
      name: 'Tote Bag',
      type: RewardType.merchandise,
      costPoints: 450,
      imageUrl: toteBagImageUrl,
      description: 'Canvas museum tote with limited-edition astronomy print.',
      expiryLabel: null,
    ),
    RewardItem(
      id: 'reward-guided-tour',
      name: 'Guided Tour',
      type: RewardType.experience,
      costPoints: 1200,
      imageUrl: guidedTourImageUrl,
      description:
          'Join a curator-led walk through featured science galleries.',
      expiryLabel: 'Weekend slots',
    ),
    RewardItem(
      id: 'reward-planetarium-pass',
      name: 'Planetarium Pass',
      type: RewardType.experience,
      costPoints: 800,
      imageUrl: planetariumPassImageUrl,
      description:
          'Redeem one immersive planetarium session with premium seating.',
      expiryLabel: 'Use this month',
    ),
    RewardItem(
      id: 'reward-exhibition-catalog',
      name: 'Exhibition Catalog',
      type: RewardType.merchandise,
      costPoints: 300,
      imageUrl: exhibitionCatalogImageUrl,
      description: 'Printed companion catalog featuring current exhibitions.',
      expiryLabel: null,
    ),
    RewardItem(
      id: 'reward-vip-night-access',
      name: 'VIP Night Access',
      type: RewardType.experience,
      costPoints: 2500,
      imageUrl: vipNightAccessImageUrl,
      description:
          'After-hours museum entry with access to the observatory terrace.',
      expiryLabel: 'Limited monthly event',
    ),
  ];

  static final UserProfile currentUser = UserProfile(
    id: 'user-alex-carter',
    displayName: 'Alex Carter',
    avatarUrl: alexCarterAvatarUrl,
    memberSince: 'Member since 2024',
    totalPoints: 500,
    questsCompleted: 1,
    artifactsDiscovered: 2,
    currentStreak: 1,
    badgeIds: const ['badge-grand-inventor'],
    level: 'Explorer Level 1',
  );

  static final List<Challenge> challenges = [
    Challenge(
      id: 'challenge-brass-compass',
      artifactId: 'artifact-brass-compass',
      kind: ChallengeKind.multipleChoice,
      rewardPoints: 150,
      questions: [
        ChallengeQuestion(
          id: 'challenge-brass-compass-q1',
          prompt:
              'What core problem did the maritime brass compass help solve?',
          options: const [
            'Measuring sea depth',
            'Maintaining direction during navigation',
            'Tracking cargo inventory',
            'Predicting storms with pressure',
          ],
          correctIndex: 1,
          hint: 'Think about what sailors need even on cloudy nights.',
          explanation:
              'A compass gave navigators a dependable sense of direction when landmarks were out of sight.',
        ),
        ChallengeQuestion(
          id: 'challenge-brass-compass-q2',
          prompt:
              'Which material pair is listed for the compass in the exhibit?',
          options: const [
            'Bronze and oak',
            'Brass and glass',
            'Iron and marble',
            'Copper and vellum',
          ],
          correctIndex: 1,
          hint: 'The artifact card emphasizes the polished case and face.',
          explanation:
              'The exhibit describes the compass as being made from brass and glass.',
        ),
        ChallengeQuestion(
          id: 'challenge-brass-compass-q3',
          prompt: 'Why was compass reliability important during long voyages?',
          options: const [
            'It improved ship decoration standards',
            'It replaced every other instrument on board',
            'It supported route planning and mapping accuracy',
            'It generated power for lanterns',
          ],
          correctIndex: 2,
          hint: 'Focus on exploration and map-making outcomes.',
          explanation:
              'Reliable direction-finding enabled longer routes and more accurate mapping during maritime exploration.',
        ),
      ],
    ),
    Challenge(
      id: 'challenge-galilean-telescope',
      artifactId: 'artifact-galilean-telescope',
      kind: ChallengeKind.multipleChoice,
      rewardPoints: 150,
      questions: [
        ChallengeQuestion(
          id: 'challenge-galilean-telescope-q1',
          prompt: 'What shift did early telescopes bring to astronomy?',
          options: const [
            'From ritual to agriculture',
            'From map drawing to printing',
            'From naked-eye viewing to evidence-driven observation',
            'From steam power to electricity',
          ],
          correctIndex: 2,
          hint: 'The telescope changed how people proved what they saw.',
          explanation:
              'Telescopes let astronomers collect observational evidence beyond what the naked eye could confirm.',
        ),
        ChallengeQuestion(
          id: 'challenge-galilean-telescope-q2',
          prompt:
              'Which origin is associated with the Galilean telescope display?',
          options: const ['Italy', 'Britain', 'Ottoman Empire', 'France'],
          correctIndex: 0,
          hint: 'Think of Galileo.',
          explanation:
              'The reproduction is tied to Italy, reflecting Galileo’s early work there.',
        ),
        ChallengeQuestion(
          id: 'challenge-galilean-telescope-q3',
          prompt:
              'What detail does the exhibit highlight about the instrument?',
          options: const [
            'A compact tube with a simple lens arrangement',
            'A pendulum-driven focusing motor',
            'An internal clockwork map projector',
            'A brass compass hidden in the eyepiece',
          ],
          correctIndex: 0,
          hint: 'The description focuses on physical construction.',
          explanation:
              'The exhibit notes the compact tube and simple lens arrangement that defined early refracting telescopes.',
        ),
      ],
    ),
  ];

  static final List<ChallengeAttempt> challengeAttempts = [];
}
