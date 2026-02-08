import 'api_service.dart';
import 'api_config.dart';

/// User progress stats
class UserProgressStats {
  final int completedCount;
  final int inProgressCount;
  final int totalWatchSeconds;
  final String watchTimeFormatted;

  UserProgressStats({
    required this.completedCount,
    required this.inProgressCount,
    required this.totalWatchSeconds,
    required this.watchTimeFormatted,
  });

  factory UserProgressStats.fromJson(Map<String, dynamic> json) {
    return UserProgressStats(
      completedCount: json['completed_count'] ?? 0,
      inProgressCount: json['in_progress_count'] ?? 0,
      totalWatchSeconds: json['total_watch_seconds'] ?? 0,
      watchTimeFormatted: json['watch_time_formatted'] ?? '0m',
    );
  }

  factory UserProgressStats.empty() {
    return UserProgressStats(
      completedCount: 0,
      inProgressCount: 0,
      totalWatchSeconds: 0,
      watchTimeFormatted: '0m',
    );
  }
}

/// Video with progress info
class VideoWithProgress {
  final int videoId;
  final String title;
  final String? thumbnailUrl;
  final String instructorName;
  final double progressPercent;
  final int watchedSeconds;
  final String? lastWatchedAt;

  VideoWithProgress({
    required this.videoId,
    required this.title,
    this.thumbnailUrl,
    required this.instructorName,
    required this.progressPercent,
    required this.watchedSeconds,
    this.lastWatchedAt,
  });

  factory VideoWithProgress.fromJson(Map<String, dynamic> json) {
    return VideoWithProgress(
      videoId: json['video_id'],
      title: json['title'] ?? '',
      thumbnailUrl: json['thumbnail_url'],
      instructorName: json['instructor_name'] ?? 'Unknown',
      progressPercent: (json['progress_percent'] ?? 0).toDouble(),
      watchedSeconds: json['watched_seconds'] ?? 0,
      lastWatchedAt: json['last_watched_at'],
    );
  }
}

/// Completed video info
class CompletedVideo {
  final int videoId;
  final String title;
  final String? thumbnailUrl;
  final String? completedAt;

  CompletedVideo({
    required this.videoId,
    required this.title,
    this.thumbnailUrl,
    this.completedAt,
  });

  factory CompletedVideo.fromJson(Map<String, dynamic> json) {
    return CompletedVideo(
      videoId: json['video_id'],
      title: json['title'] ?? '',
      thumbnailUrl: json['thumbnail_url'],
      completedAt: json['completed_at'],
    );
  }
}

/// Instructor dashboard stats
class InstructorStats {
  final int totalVideos;
  final int totalViews;
  final String viewsFormatted;
  final int activeStudents;
  final double avgRating;

  InstructorStats({
    required this.totalVideos,
    required this.totalViews,
    required this.viewsFormatted,
    required this.activeStudents,
    required this.avgRating,
  });

  factory InstructorStats.fromJson(Map<String, dynamic> json) {
    return InstructorStats(
      totalVideos: json['total_videos'] ?? 0,
      totalViews: json['total_views'] ?? 0,
      viewsFormatted: json['views_formatted'] ?? '0',
      activeStudents: json['active_students'] ?? 0,
      avgRating: (json['avg_rating'] ?? 0).toDouble(),
    );
  }

  factory InstructorStats.empty() {
    return InstructorStats(
      totalVideos: 0,
      totalViews: 0,
      viewsFormatted: '0',
      activeStudents: 0,
      avgRating: 0.0,
    );
  }
}

/// Recent activity item
class ActivityItem {
  final String type;
  final String message;
  final String timestamp;
  final String icon;

  ActivityItem({
    required this.type,
    required this.message,
    required this.timestamp,
    required this.icon,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    return ActivityItem(
      type: json['type'] ?? '',
      message: json['message'] ?? '',
      timestamp: json['timestamp'] ?? '',
      icon: json['icon'] ?? 'info',
    );
  }
}

/// Top student info
class TopStudent {
  final String name;
  final int completedCount;
  final double watchHours;

  TopStudent({
    required this.name,
    required this.completedCount,
    required this.watchHours,
  });

  factory TopStudent.fromJson(Map<String, dynamic> json) {
    return TopStudent(
      name: json['name'] ?? '',
      completedCount: json['completed_count'] ?? 0,
      watchHours: (json['watch_hours'] ?? 0).toDouble(),
    );
  }
}

/// Stats service for API calls
class StatsService {
  static final ApiService _api = ApiService();

  // ============== STUDENT STATS ==============

  /// Get current user's progress stats
  static Future<UserProgressStats> getMyProgressStats() async {
    try {
      final response = await _api.get(ApiConfig.myProgressStats);
      if (response.statusCode == 200) {
        return UserProgressStats.fromJson(response.data);
      }
      return UserProgressStats.empty();
    } catch (e) {
      return UserProgressStats.empty();
    }
  }

  /// Get videos in progress
  static Future<List<VideoWithProgress>> getMyVideosInProgress() async {
    try {
      final response = await _api.get(ApiConfig.myVideosInProgress);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => VideoWithProgress.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get completed videos
  static Future<List<CompletedVideo>> getMyCompletedVideos() async {
    try {
      final response = await _api.get(ApiConfig.myCompletedVideos);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => CompletedVideo.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // ============== INSTRUCTOR STATS ==============

  /// Get instructor dashboard stats
  static Future<InstructorStats> getInstructorStats() async {
    try {
      final response = await _api.get(ApiConfig.instructorStats);
      if (response.statusCode == 200) {
        return InstructorStats.fromJson(response.data);
      }
      return InstructorStats.empty();
    } catch (e) {
      return InstructorStats.empty();
    }
  }

  /// Get instructor's recent activity
  static Future<List<ActivityItem>> getInstructorRecentActivity() async {
    try {
      final response = await _api.get(ApiConfig.instructorRecentActivity);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ActivityItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get instructor's top students
  static Future<List<TopStudent>> getInstructorTopStudents() async {
    try {
      final response = await _api.get(ApiConfig.instructorTopStudents);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => TopStudent.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
