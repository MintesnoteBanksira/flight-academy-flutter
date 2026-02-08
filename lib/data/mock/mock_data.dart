import '../models/video_model.dart';
import '../models/user_model.dart';

/// Mock data for development and testing
class MockData {
  // ============== MOCK USER ==============
  static User currentUser = User(
    id: 'user_001',
    email: 'john.trainee@airline.com',
    firstName: 'John',
    lastName: 'Mitchell',
    role: UserRole.student,
    rank: 'Trainee Pilot',
    airline: 'Global Airways',
    createdAt: DateTime.now().subtract(const Duration(days: 90)),
    lastLoginAt: DateTime.now(),
  );

  static User instructorUser = User(
    id: 'instructor_001',
    email: 'captain.williams@airline.com',
    firstName: 'David',
    lastName: 'Williams',
    role: UserRole.instructor,
    rank: 'Captain',
    airline: 'Global Airways',
    createdAt: DateTime.now().subtract(const Duration(days: 365)),
    lastLoginAt: DateTime.now(),
  );

  // ============== MOCK CATEGORIES ==============
  static List<Category> categories = [
    Category(
      id: 'cat_preflight',
      name: 'Pre-Flight',
      description: 'Pre-flight checks and procedures',
      iconName: 'checklist',
      videoCount: 12,
      sortOrder: 1,
    ),
    Category(
      id: 'cat_emergency',
      name: 'Emergency',
      description: 'Emergency procedures and protocols',
      iconName: 'warning',
      videoCount: 18,
      sortOrder: 2,
    ),
    Category(
      id: 'cat_navigation',
      name: 'Navigation',
      description: 'FMS, GPS, and navigation systems',
      iconName: 'navigation',
      videoCount: 15,
      sortOrder: 3,
    ),
    Category(
      id: 'cat_systems',
      name: 'Systems',
      description: 'Aircraft systems and operations',
      iconName: 'settings',
      videoCount: 24,
      sortOrder: 4,
    ),
    Category(
      id: 'cat_approaches',
      name: 'Approaches',
      description: 'ILS, VOR, and visual approaches',
      iconName: 'flight_land',
      videoCount: 20,
      sortOrder: 5,
    ),
    Category(
      id: 'cat_weather',
      name: 'Weather',
      description: 'Weather interpretation and radar',
      iconName: 'cloud',
      videoCount: 10,
      sortOrder: 6,
    ),
    Category(
      id: 'cat_crm',
      name: 'CRM',
      description: 'Crew Resource Management',
      iconName: 'people',
      videoCount: 8,
      sortOrder: 7,
    ),
    Category(
      id: 'cat_type',
      name: 'Type Rating',
      description: 'Aircraft-specific training',
      iconName: 'flight',
      videoCount: 30,
      sortOrder: 8,
    ),
  ];

  // ============== MOCK VIDEOS ==============
  static List<Video> videos = [
    Video(
      id: 'vid_001',
      title: 'Pre-Flight Walkthrough: External Inspection',
      description:
          'Complete guide to performing an external pre-flight inspection. Learn to identify potential issues before they become problems.',
      thumbnailUrl: 'https://picsum.photos/seed/flight1/800/450',
      videoUrl: 'https://example.com/video1.mp4',
      instructorId: 'instructor_001',
      instructorName: 'Capt. David Williams',
      instructorRank: 'Captain',
      categoryId: 'cat_preflight',
      categoryName: 'Pre-Flight',
      duration: const Duration(minutes: 24, seconds: 35),
      viewCount: 12450,
      likeCount: 892,
      rating: 4.9,
      ratingCount: 234,
      tags: ['pre-flight', 'inspection', 'safety', 'beginner'],
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    Video(
      id: 'vid_002',
      title: 'Engine Fire on Takeoff: Emergency Procedures',
      description:
          'Critical procedures for handling an engine fire during takeoff roll and after V1. Memory items and crew coordination.',
      thumbnailUrl: 'https://picsum.photos/seed/flight2/800/450',
      videoUrl: 'https://example.com/video2.mp4',
      instructorId: 'instructor_001',
      instructorName: 'Capt. David Williams',
      instructorRank: 'Captain',
      categoryId: 'cat_emergency',
      categoryName: 'Emergency',
      duration: const Duration(minutes: 32, seconds: 18),
      viewCount: 28900,
      likeCount: 2341,
      rating: 4.95,
      ratingCount: 567,
      tags: ['emergency', 'engine fire', 'takeoff', 'critical'],
      isPremium: true,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Video(
      id: 'vid_003',
      title: 'FMS Programming: Flight Plan Entry',
      description:
          'Step-by-step guide to programming your flight plan into the Flight Management System. Includes waypoints, airways, and procedures.',
      thumbnailUrl: 'https://picsum.photos/seed/flight3/800/450',
      videoUrl: 'https://example.com/video3.mp4',
      instructorId: 'instructor_002',
      instructorName: 'FO Sarah Chen',
      instructorRank: 'First Officer',
      categoryId: 'cat_navigation',
      categoryName: 'Navigation',
      duration: const Duration(minutes: 45, seconds: 12),
      viewCount: 18700,
      likeCount: 1567,
      rating: 4.8,
      ratingCount: 389,
      tags: ['FMS', 'navigation', 'flight plan', 'programming'],
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
    Video(
      id: 'vid_004',
      title: 'Hydraulic System Overview',
      description:
          'Comprehensive overview of the aircraft hydraulic system. Learn about system A, B, standby, and PTU operations.',
      thumbnailUrl: 'https://picsum.photos/seed/flight4/800/450',
      videoUrl: 'https://example.com/video4.mp4',
      instructorId: 'instructor_003',
      instructorName: 'Capt. Michael Roberts',
      instructorRank: 'Captain',
      categoryId: 'cat_systems',
      categoryName: 'Systems',
      duration: const Duration(minutes: 38, seconds: 45),
      viewCount: 9800,
      likeCount: 756,
      rating: 4.7,
      ratingCount: 198,
      tags: ['hydraulics', 'systems', 'aircraft', 'technical'],
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    Video(
      id: 'vid_005',
      title: 'ILS CAT III Approach: Low Visibility Operations',
      description:
          'Master the ILS Category III approach for low visibility operations. Autoland procedures and monitoring requirements.',
      thumbnailUrl: 'https://picsum.photos/seed/flight5/800/450',
      videoUrl: 'https://example.com/video5.mp4',
      instructorId: 'instructor_001',
      instructorName: 'Capt. David Williams',
      instructorRank: 'Captain',
      categoryId: 'cat_approaches',
      categoryName: 'Approaches',
      duration: const Duration(minutes: 52, seconds: 30),
      viewCount: 22100,
      likeCount: 1890,
      rating: 4.92,
      ratingCount: 445,
      tags: ['ILS', 'CAT III', 'low visibility', 'autoland'],
      isPremium: true,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    Video(
      id: 'vid_006',
      title: 'Reading Weather Radar: Avoiding Convective Weather',
      description:
          'Learn to interpret weather radar returns and make safe decisions when encountering convective weather.',
      thumbnailUrl: 'https://picsum.photos/seed/flight6/800/450',
      videoUrl: 'https://example.com/video6.mp4',
      instructorId: 'instructor_004',
      instructorName: 'Capt. James Thompson',
      instructorRank: 'Captain',
      categoryId: 'cat_weather',
      categoryName: 'Weather',
      duration: const Duration(minutes: 28, seconds: 15),
      viewCount: 15600,
      likeCount: 1234,
      rating: 4.85,
      ratingCount: 312,
      tags: ['weather', 'radar', 'convective', 'safety'],
      createdAt: DateTime.now().subtract(const Duration(days: 35)),
    ),
    Video(
      id: 'vid_007',
      title: 'Crew Resource Management: Effective Communication',
      description:
          'Essential CRM skills for effective crew communication. Includes assertiveness, workload management, and conflict resolution.',
      thumbnailUrl: 'https://picsum.photos/seed/flight7/800/450',
      videoUrl: 'https://example.com/video7.mp4',
      instructorId: 'instructor_005',
      instructorName: 'Capt. Lisa Anderson',
      instructorRank: 'Captain',
      categoryId: 'cat_crm',
      categoryName: 'CRM',
      duration: const Duration(minutes: 35, seconds: 42),
      viewCount: 11200,
      likeCount: 945,
      rating: 4.75,
      ratingCount: 267,
      tags: ['CRM', 'communication', 'teamwork', 'leadership'],
      createdAt: DateTime.now().subtract(const Duration(days: 50)),
    ),
    Video(
      id: 'vid_008',
      title: 'B737 MAX: Systems Differences Training',
      description:
          'Comprehensive differences training for the Boeing 737 MAX. MCAS, display changes, and new procedures.',
      thumbnailUrl: 'https://picsum.photos/seed/flight8/800/450',
      videoUrl: 'https://example.com/video8.mp4',
      instructorId: 'instructor_001',
      instructorName: 'Capt. David Williams',
      instructorRank: 'Captain',
      categoryId: 'cat_type',
      categoryName: 'Type Rating',
      duration: const Duration(hours: 1, minutes: 15, seconds: 30),
      viewCount: 45600,
      likeCount: 3890,
      rating: 4.98,
      ratingCount: 892,
      tags: ['B737', 'MAX', 'type rating', 'differences'],
      isPremium: true,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Video(
      id: 'vid_009',
      title: 'Rejected Takeoff: Decision Making',
      description:
          'When to reject and when to continue. Critical decision-making skills for rejected takeoff scenarios.',
      thumbnailUrl: 'https://picsum.photos/seed/flight9/800/450',
      videoUrl: 'https://example.com/video9.mp4',
      instructorId: 'instructor_003',
      instructorName: 'Capt. Michael Roberts',
      instructorRank: 'Captain',
      categoryId: 'cat_emergency',
      categoryName: 'Emergency',
      duration: const Duration(minutes: 29, seconds: 55),
      viewCount: 19800,
      likeCount: 1678,
      rating: 4.88,
      ratingCount: 398,
      tags: ['RTO', 'takeoff', 'decision', 'emergency'],
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    Video(
      id: 'vid_010',
      title: 'Fuel Planning and Management',
      description:
          'Complete guide to fuel planning, including reserves, alternate requirements, and in-flight fuel management.',
      thumbnailUrl: 'https://picsum.photos/seed/flight10/800/450',
      videoUrl: 'https://example.com/video10.mp4',
      instructorId: 'instructor_002',
      instructorName: 'FO Sarah Chen',
      instructorRank: 'First Officer',
      categoryId: 'cat_systems',
      categoryName: 'Systems',
      duration: const Duration(minutes: 42, seconds: 20),
      viewCount: 13400,
      likeCount: 1089,
      rating: 4.72,
      ratingCount: 278,
      tags: ['fuel', 'planning', 'management', 'operations'],
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    ),
  ];

  // ============== MOCK PROGRESS ==============
  static List<VideoProgress> userProgress = [
    VideoProgress(
      videoId: 'vid_001',
      oderId: 'user_001',
      watchedDuration: const Duration(minutes: 24, seconds: 35),
      totalDuration: const Duration(minutes: 24, seconds: 35),
      isCompleted: true,
      lastWatchedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    VideoProgress(
      videoId: 'vid_002',
      oderId: 'user_001',
      watchedDuration: const Duration(minutes: 18, seconds: 45),
      totalDuration: const Duration(minutes: 32, seconds: 18),
      isCompleted: false,
      lastWatchedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    VideoProgress(
      videoId: 'vid_003',
      oderId: 'user_001',
      watchedDuration: const Duration(minutes: 45, seconds: 12),
      totalDuration: const Duration(minutes: 45, seconds: 12),
      isCompleted: true,
      lastWatchedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    VideoProgress(
      videoId: 'vid_006',
      oderId: 'user_001',
      watchedDuration: const Duration(minutes: 12, seconds: 30),
      totalDuration: const Duration(minutes: 28, seconds: 15),
      isCompleted: false,
      lastWatchedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  // Helper methods
  static List<Video> getFeaturedVideos() {
    return videos.where((v) => v.rating >= 4.9).toList();
  }

  static List<Video> getContinueWatching() {
    final inProgressIds = userProgress
        .where((p) => !p.isCompleted)
        .map((p) => p.videoId)
        .toList();
    return videos.where((v) => inProgressIds.contains(v.id)).toList();
  }

  static List<Video> getVideosByCategory(String categoryId) {
    return videos.where((v) => v.categoryId == categoryId).toList();
  }

  static List<Video> getRecentVideos() {
    final sorted = List<Video>.from(videos)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(5).toList();
  }

  static VideoProgress? getProgressForVideo(String videoId) {
    try {
      return userProgress.firstWhere((p) => p.videoId == videoId);
    } catch (_) {
      return null;
    }
  }
}
