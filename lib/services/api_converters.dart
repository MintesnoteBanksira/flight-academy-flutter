import 'package:flutter/material.dart';
import '../data/models/video_model.dart';
import 'video_service.dart';

/// Convert ApiVideo to the local Video model
Video apiVideoToVideo(ApiVideo apiVideo) {
  return Video(
    id: apiVideo.id.toString(),
    title: apiVideo.title,
    description: apiVideo.description ?? '',
    thumbnailUrl: apiVideo.thumbnailUrl ?? '',
    videoUrl: apiVideo.videoUrl ?? '',
    instructorId: apiVideo.instructorId.toString(),
    instructorName: apiVideo.instructorName,
    instructorRank: '', // Not available from API
    categoryId: (apiVideo.categoryId ?? 0).toString(),
    categoryName: apiVideo.categoryName,
    duration: Duration(seconds: apiVideo.durationSeconds),
    viewCount: apiVideo.viewCount,
    likeCount: apiVideo.likeCount,
    rating: 0.0, // Not available from API
    ratingCount: 0, // Not available from API
    tags: apiVideo.tags,
    isPremium: apiVideo.isPremium,
    isDownloadable: apiVideo.isDownloadable,
    createdAt: DateTime.now(), // Default since not available
  );
}

/// Convert ApiCategory to the local Category model
Category apiCategoryToCategory(ApiCategory apiCategory) {
  return Category(
    id: apiCategory.id.toString(),
    name: apiCategory.name,
    description: apiCategory.description,
    iconName: apiCategory.icon,
    videoCount: 0, // Not available from API in list
    sortOrder: apiCategory.order,
  );
}

/// Get icon data from icon name string
IconData getCategoryIcon(String? iconName) {
  switch (iconName) {
    case 'checklist':
      return Icons.checklist;
    case 'flight_takeoff':
      return Icons.flight_takeoff;
    case 'flight':
      return Icons.flight;
    case 'trending_down':
      return Icons.trending_down;
    case 'flight_land':
      return Icons.flight_land;
    case 'warning':
      return Icons.warning;
    case 'settings':
      return Icons.settings;
    case 'map':
      return Icons.map;
    case 'speed':
      return Icons.speed;
    case 'air':
      return Icons.air;
    default:
      return Icons.folder;
  }
}

/// Parse hex color string to Color
Color parseHexColor(String? colorHex) {
  if (colorHex == null || colorHex.isEmpty) return Colors.blue;
  try {
    return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
  } catch (e) {
    return Colors.blue;
  }
}
