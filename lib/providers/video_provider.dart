import 'package:flutter/material.dart';
import '../services/video_service.dart';
import '../services/auth_service.dart';

/// Provider for managing video and category data from the API
class VideoProvider extends ChangeNotifier {
  List<ApiVideo> _videos = [];
  List<ApiVideo> _featuredVideos = [];
  List<ApiCategory> _categories = [];
  ApiUser? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ApiVideo> get videos => _videos;
  List<ApiVideo> get featuredVideos => _featuredVideos;
  List<ApiCategory> get categories => _categories;
  ApiUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize - fetch all initial data
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch all data in parallel
      final results = await Future.wait([
        VideoService.getVideos(limit: 50),
        VideoService.getFeaturedVideos(limit: 5),
        VideoService.getCategories(),
        AuthService.getCurrentUser(),
      ]);

      _videos = results[0] as List<ApiVideo>;
      _featuredVideos = results[1] as List<ApiVideo>;
      _categories = results[2] as List<ApiCategory>;
      _currentUser = results[3] as ApiUser?;

      _error = null;
    } catch (e) {
      _error = 'Failed to load data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh videos
  Future<void> refreshVideos() async {
    try {
      _videos = await VideoService.getVideos(limit: 50);
      _featuredVideos = await VideoService.getFeaturedVideos(limit: 5);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to refresh videos: $e';
      notifyListeners();
    }
  }

  /// Refresh categories
  Future<void> refreshCategories() async {
    try {
      _categories = await VideoService.getCategories();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to refresh categories: $e';
      notifyListeners();
    }
  }

  /// Search videos
  Future<List<ApiVideo>> searchVideos(String query) async {
    return await VideoService.getVideos(search: query, limit: 20);
  }

  /// Get videos by category
  Future<List<ApiVideo>> getVideosByCategory(int categoryId) async {
    return await VideoService.getVideos(categoryId: categoryId, limit: 50);
  }

  /// Get video by ID
  Future<ApiVideo?> getVideo(int id) async {
    return await VideoService.getVideo(id);
  }

  /// Clear all data (for logout)
  void clear() {
    _videos = [];
    _featuredVideos = [];
    _categories = [];
    _currentUser = null;
    _error = null;
    notifyListeners();
  }
}

// Global instance
final videoProvider = VideoProvider();
