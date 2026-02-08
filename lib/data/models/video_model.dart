/// Video model for training content
class Video {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final String instructorId;
  final String instructorName;
  final String instructorRank;
  final String categoryId;
  final String categoryName;
  final Duration duration;
  final int viewCount;
  final int likeCount;
  final double rating;
  final int ratingCount;
  final List<String> tags;
  final bool isPremium;
  final bool isDownloadable;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Video({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.instructorId,
    required this.instructorName,
    required this.instructorRank,
    required this.categoryId,
    required this.categoryName,
    required this.duration,
    this.viewCount = 0,
    this.likeCount = 0,
    this.rating = 0.0,
    this.ratingCount = 0,
    this.tags = const [],
    this.isPremium = false,
    this.isDownloadable = true,
    required this.createdAt,
    this.updatedAt,
  });

  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String get formattedViews {
    if (viewCount >= 1000000) {
      return '${(viewCount / 1000000).toStringAsFixed(1)}M views';
    } else if (viewCount >= 1000) {
      return '${(viewCount / 1000).toStringAsFixed(1)}K views';
    }
    return '$viewCount views';
  }

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnailUrl: json['thumbnail_url'] as String,
      videoUrl: json['video_url'] as String,
      instructorId: json['instructor_id'] as String,
      instructorName: json['instructor_name'] as String,
      instructorRank: json['instructor_rank'] as String,
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      duration: Duration(seconds: json['duration_seconds'] as int),
      viewCount: json['view_count'] as int? ?? 0,
      likeCount: json['like_count'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      ratingCount: json['rating_count'] as int? ?? 0,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      isPremium: json['is_premium'] as bool? ?? false,
      isDownloadable: json['is_downloadable'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnail_url': thumbnailUrl,
      'video_url': videoUrl,
      'instructor_id': instructorId,
      'instructor_name': instructorName,
      'instructor_rank': instructorRank,
      'category_id': categoryId,
      'category_name': categoryName,
      'duration_seconds': duration.inSeconds,
      'view_count': viewCount,
      'like_count': likeCount,
      'rating': rating,
      'rating_count': ratingCount,
      'tags': tags,
      'is_premium': isPremium,
      'is_downloadable': isDownloadable,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Video progress tracking
class VideoProgress {
  final String videoId;
  final String oderId;
  final Duration watchedDuration;
  final Duration totalDuration;
  final bool isCompleted;
  final DateTime lastWatchedAt;

  VideoProgress({
    required this.videoId,
    required this.oderId,
    required this.watchedDuration,
    required this.totalDuration,
    required this.isCompleted,
    required this.lastWatchedAt,
  });

  double get progressPercent =>
      totalDuration.inSeconds > 0
          ? (watchedDuration.inSeconds / totalDuration.inSeconds).clamp(0.0, 1.0)
          : 0.0;

  factory VideoProgress.fromJson(Map<String, dynamic> json) {
    return VideoProgress(
      videoId: json['video_id'] as String,
      oderId: json['user_id'] as String,
      watchedDuration: Duration(seconds: json['watched_seconds'] as int),
      totalDuration: Duration(seconds: json['total_seconds'] as int),
      isCompleted: json['is_completed'] as bool,
      lastWatchedAt: DateTime.parse(json['last_watched_at'] as String),
    );
  }
}

/// Category model
class Category {
  final String id;
  final String name;
  final String? description;
  final String? iconName;
  final int videoCount;
  final int sortOrder;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.iconName,
    this.videoCount = 0,
    this.sortOrder = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      iconName: json['icon_name'] as String?,
      videoCount: json['video_count'] as int? ?? 0,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}
