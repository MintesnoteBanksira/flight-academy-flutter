class TrainingVideo {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String duration;
  final String thumbnailColor; // We'll use colors instead of actual images
  final double progress; // 0.0 to 1.0
  final bool isCompleted;
  final bool isLocked;

  const TrainingVideo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.duration,
    required this.thumbnailColor,
    this.progress = 0.0,
    this.isCompleted = false,
    this.isLocked = false,
  });
}

class TrainingCategory {
  final String id;
  final String name;
  final String icon;
  final int videoCount;
  final String colorHex;

  const TrainingCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.videoCount,
    required this.colorHex,
  });
}

class MockData {
  static const List<TrainingCategory> categories = [
    TrainingCategory(
      id: 'preflight',
      name: 'Pre-flight',
      icon: 'checklist',
      videoCount: 8,
      colorHex: '#3B82F6',
    ),
    TrainingCategory(
      id: 'emergency',
      name: 'Emergency',
      icon: 'warning',
      videoCount: 12,
      colorHex: '#EF4444',
    ),
    TrainingCategory(
      id: 'navigation',
      name: 'Navigation',
      icon: 'navigation',
      videoCount: 10,
      colorHex: '#10B981',
    ),
    TrainingCategory(
      id: 'systems',
      name: 'Systems',
      icon: 'settings',
      videoCount: 15,
      colorHex: '#8B5CF6',
    ),
    TrainingCategory(
      id: 'approach',
      name: 'Approaches',
      icon: 'flight_land',
      videoCount: 9,
      colorHex: '#F59E0B',
    ),
    TrainingCategory(
      id: 'weather',
      name: 'Weather',
      icon: 'cloud',
      videoCount: 7,
      colorHex: '#06B6D4',
    ),
  ];

  static const List<TrainingVideo> featuredVideos = [
    TrainingVideo(
      id: '1',
      title: 'V1 Cut Emergency Procedure',
      subtitle: 'Master the critical engine failure during takeoff roll',
      category: 'Emergency',
      duration: '18 min',
      thumbnailColor: '#EF4444',
      progress: 0.0,
    ),
    TrainingVideo(
      id: '2',
      title: 'ILS CAT III Approach',
      subtitle: 'Low visibility approach techniques and decision making',
      category: 'Approaches',
      duration: '24 min',
      thumbnailColor: '#F59E0B',
      progress: 0.35,
    ),
  ];

  static const List<TrainingVideo> continueWatching = [
    TrainingVideo(
      id: '3',
      title: 'TCAS Resolution Advisory',
      subtitle: 'Traffic collision avoidance system operations',
      category: 'Emergency',
      duration: '15 min',
      thumbnailColor: '#EF4444',
      progress: 0.65,
    ),
    TrainingVideo(
      id: '4',
      title: 'FMS Programming Basics',
      subtitle: 'Flight management system route entry',
      category: 'Systems',
      duration: '22 min',
      thumbnailColor: '#8B5CF6',
      progress: 0.4,
    ),
    TrainingVideo(
      id: '5',
      title: 'Pre-flight Walk-around',
      subtitle: 'External aircraft inspection procedures',
      category: 'Pre-flight',
      duration: '12 min',
      thumbnailColor: '#3B82F6',
      progress: 0.8,
    ),
  ];

  static const List<TrainingVideo> newThisWeek = [
    TrainingVideo(
      id: '6',
      title: 'Crosswind Landing Techniques',
      subtitle: 'Crab and de-crab methods for gusty conditions',
      category: 'Approaches',
      duration: '16 min',
      thumbnailColor: '#F59E0B',
    ),
    TrainingVideo(
      id: '7',
      title: 'Hydraulic System Failure',
      subtitle: 'Managing flight controls with degraded hydraulics',
      category: 'Emergency',
      duration: '20 min',
      thumbnailColor: '#EF4444',
    ),
    TrainingVideo(
      id: '8',
      title: 'RNAV Departure Procedures',
      subtitle: 'Area navigation standard instrument departures',
      category: 'Navigation',
      duration: '14 min',
      thumbnailColor: '#10B981',
    ),
    TrainingVideo(
      id: '9',
      title: 'Fuel Management Strategy',
      subtitle: 'Optimizing fuel consumption and reserves',
      category: 'Systems',
      duration: '18 min',
      thumbnailColor: '#8B5CF6',
    ),
  ];

  static const List<TrainingVideo> journeyVideos = [
    TrainingVideo(
      id: 'j1',
      title: 'Aircraft Familiarization',
      subtitle: 'Introduction to the cockpit layout',
      category: 'Pre-flight',
      duration: '10 min',
      thumbnailColor: '#3B82F6',
      isCompleted: true,
    ),
    TrainingVideo(
      id: 'j2',
      title: 'Pre-flight Checks',
      subtitle: 'Complete checklist walkthrough',
      category: 'Pre-flight',
      duration: '15 min',
      thumbnailColor: '#3B82F6',
      isCompleted: true,
    ),
    TrainingVideo(
      id: 'j3',
      title: 'Engine Start Procedures',
      subtitle: 'Normal and abnormal start sequences',
      category: 'Systems',
      duration: '12 min',
      thumbnailColor: '#8B5CF6',
      isCompleted: true,
    ),
    TrainingVideo(
      id: 'j4',
      title: 'Taxi and Takeoff',
      subtitle: 'Ground operations and departure',
      category: 'Navigation',
      duration: '18 min',
      thumbnailColor: '#10B981',
      progress: 0.6,
    ),
    TrainingVideo(
      id: 'j5',
      title: 'Climb and Cruise',
      subtitle: 'Altitude management and cruise flight',
      category: 'Navigation',
      duration: '20 min',
      thumbnailColor: '#10B981',
      isLocked: true,
    ),
    TrainingVideo(
      id: 'j6',
      title: 'Descent Planning',
      subtitle: 'Top of descent calculations',
      category: 'Navigation',
      duration: '14 min',
      thumbnailColor: '#10B981',
      isLocked: true,
    ),
    TrainingVideo(
      id: 'j7',
      title: 'Approach Briefing',
      subtitle: 'Setting up for arrival',
      category: 'Approaches',
      duration: '16 min',
      thumbnailColor: '#F59E0B',
      isLocked: true,
    ),
    TrainingVideo(
      id: 'j8',
      title: 'Landing Techniques',
      subtitle: 'Flare, touchdown, and rollout',
      category: 'Approaches',
      duration: '22 min',
      thumbnailColor: '#F59E0B',
      isLocked: true,
    ),
  ];

  static const traineeStats = TraineeStats(
    hoursWatched: 24.5,
    modulesCompleted: 12,
    totalModules: 48,
    currentStreak: 7,
    overallProgress: 0.35,
    level: 3,
    xp: 2450,
    xpToNextLevel: 3000,
  );
}

class TraineeStats {
  final double hoursWatched;
  final int modulesCompleted;
  final int totalModules;
  final int currentStreak;
  final double overallProgress;
  final int level;
  final int xp;
  final int xpToNextLevel;

  const TraineeStats({
    required this.hoursWatched,
    required this.modulesCompleted,
    required this.totalModules,
    required this.currentStreak,
    required this.overallProgress,
    required this.level,
    required this.xp,
    required this.xpToNextLevel,
  });
}
