import 'api_service.dart';
import 'api_config.dart';

/// Video model from API
class ApiVideo {
  final int id;
  final String title;
  final String? description;
  final String? thumbnailUrl;
  final String? videoUrl;
  final String durationFormatted;
  final int durationSeconds;
  final String instructorName;
  final int instructorId;
  final String categoryName;
  final int? categoryId;
  final bool isPremium;
  final bool isDownloadable;
  final bool isPublished;
  final int viewCount;
  final int likeCount;
  final List<String> tags;

  ApiVideo({
    required this.id,
    required this.title,
    this.description,
    this.thumbnailUrl,
    this.videoUrl,
    required this.durationFormatted,
    this.durationSeconds = 0,
    required this.instructorName,
    this.instructorId = 0,
    required this.categoryName,
    this.categoryId,
    this.isPremium = false,
    this.isDownloadable = true,
    this.isPublished = true,
    this.viewCount = 0,
    this.likeCount = 0,
    this.tags = const [],
  });

  factory ApiVideo.fromJson(Map<String, dynamic> json) {
    return ApiVideo(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'],
      thumbnailUrl: json['thumbnail_url'],
      videoUrl: json['video_url'],
      durationFormatted: json['duration_formatted'] ?? '0:00',
      durationSeconds: json['duration_seconds'] ?? 0,
      instructorName: json['instructor_name'] ?? 'Unknown',
      instructorId: json['instructor_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      categoryId: json['category_id'],
      isPremium: json['is_premium'] ?? false,
      isDownloadable: json['is_downloadable'] ?? true,
      isPublished: json['is_published'] ?? true,
      viewCount: json['view_count'] ?? 0,
      likeCount: json['like_count'] ?? 0,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }
}

/// Category model from API
class ApiCategory {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final String? color;
  final int order;

  ApiCategory({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.color,
    this.order = 0,
  });

  factory ApiCategory.fromJson(Map<String, dynamic> json) {
    return ApiCategory(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      color: json['color'],
      order: json['order'] ?? 0,
    );
  }
}

/// Video progress model
class VideoProgress {
  final int videoId;
  final int watchedSeconds;
  final double progressPercent;
  final bool isCompleted;

  VideoProgress({
    required this.videoId,
    required this.watchedSeconds,
    required this.progressPercent,
    required this.isCompleted,
  });

  factory VideoProgress.fromJson(Map<String, dynamic> json) {
    return VideoProgress(
      videoId: json['video_id'],
      watchedSeconds: json['watched_seconds'] ?? 0,
      progressPercent: (json['progress_percent'] ?? 0).toDouble(),
      isCompleted: json['is_completed'] ?? false,
    );
  }
}

/// Video service for API calls
class VideoService {
  static final ApiService _api = ApiService();

  /// Get all videos
  static Future<List<ApiVideo>> getVideos({
    int? categoryId,
    String? search,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _api.get(
        ApiConfig.videos,
        queryParams: {
          if (categoryId != null) 'category_id': categoryId,
          if (search != null && search.isNotEmpty) 'search': search,
          'skip': skip,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ApiVideo.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get featured videos
  static Future<List<ApiVideo>> getFeaturedVideos({int limit = 5}) async {
    try {
      final response = await _api.get(
        ApiConfig.featuredVideos,
        queryParams: {'limit': limit},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ApiVideo.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get video by ID
  static Future<ApiVideo?> getVideo(int id) async {
    try {
      final response = await _api.get(ApiConfig.videoDetail(id));

      if (response.statusCode == 200) {
        return ApiVideo.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get all categories
  static Future<List<ApiCategory>> getCategories() async {
    try {
      final response = await _api.get(ApiConfig.categories);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ApiCategory.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get instructor's videos
  static Future<List<ApiVideo>> getMyVideos() async {
    try {
      final response = await _api.get(ApiConfig.myVideos);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ApiVideo.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Update video progress
  static Future<VideoProgress?> updateProgress({
    required int videoId,
    required int watchedSeconds,
    bool isCompleted = false,
  }) async {
    try {
      final response = await _api.post(
        ApiConfig.videoProgress(videoId),
        data: {
          'watched_seconds': watchedSeconds,
          'is_completed': isCompleted,
        },
      );

      if (response.statusCode == 200) {
        return VideoProgress.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get video progress
  static Future<VideoProgress?> getProgress(int videoId) async {
    try {
      final response = await _api.get(ApiConfig.videoProgress(videoId));

      if (response.statusCode == 200) {
        return VideoProgress.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
