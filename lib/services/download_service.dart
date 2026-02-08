import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../data/models/video_model.dart';

/// Download status for a video
enum DownloadStatus {
  notDownloaded,
  downloading,
  paused,
  downloaded,
  failed,
}

/// Download progress info
class DownloadProgress {
  final String videoId;
  final DownloadStatus status;
  final double progress; // 0.0 to 1.0
  final int downloadedBytes;
  final int totalBytes;
  final String? error;

  DownloadProgress({
    required this.videoId,
    required this.status,
    this.progress = 0.0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.error,
  });

  String get progressText {
    if (totalBytes == 0) return '0%';
    return '${(progress * 100).toInt()}%';
  }

  String get sizeText {
    if (totalBytes == 0) return '';
    return '${_formatBytes(downloadedBytes)} / ${_formatBytes(totalBytes)}';
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// Metadata for a downloaded video
class DownloadedVideo {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String localVideoPath;
  final String? localThumbnailPath;
  final String instructorName;
  final String categoryName;
  final int durationSeconds;
  final String formattedDuration;
  final DateTime downloadedAt;
  final int fileSizeBytes;

  DownloadedVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.localVideoPath,
    this.localThumbnailPath,
    required this.instructorName,
    required this.categoryName,
    required this.durationSeconds,
    required this.formattedDuration,
    required this.downloadedAt,
    required this.fileSizeBytes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'thumbnailUrl': thumbnailUrl,
    'localVideoPath': localVideoPath,
    'localThumbnailPath': localThumbnailPath,
    'instructorName': instructorName,
    'categoryName': categoryName,
    'durationSeconds': durationSeconds,
    'formattedDuration': formattedDuration,
    'downloadedAt': downloadedAt.toIso8601String(),
    'fileSizeBytes': fileSizeBytes,
  };

  factory DownloadedVideo.fromJson(Map<String, dynamic> json) => DownloadedVideo(
    id: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    thumbnailUrl: json['thumbnailUrl'] ?? '',
    localVideoPath: json['localVideoPath'],
    localThumbnailPath: json['localThumbnailPath'],
    instructorName: json['instructorName'] ?? '',
    categoryName: json['categoryName'] ?? '',
    durationSeconds: json['durationSeconds'] ?? 0,
    formattedDuration: json['formattedDuration'] ?? '0:00',
    downloadedAt: DateTime.parse(json['downloadedAt']),
    fileSizeBytes: json['fileSizeBytes'] ?? 0,
  );

  /// Convert to Video model for playback
  Video toVideo() => Video(
    id: id,
    title: title,
    description: description,
    thumbnailUrl: localThumbnailPath ?? thumbnailUrl,
    videoUrl: localVideoPath,
    duration: Duration(seconds: durationSeconds),
    instructorId: '',
    instructorName: instructorName,
    instructorRank: '',
    categoryId: '',
    categoryName: categoryName,
    isPremium: false,
    isDownloadable: true,
    viewCount: 0,
    likeCount: 0,
    rating: 0,
    ratingCount: 0,
    tags: [],
    createdAt: downloadedAt,
  );

  String get fileSizeFormatted => DownloadProgress._formatBytes(fileSizeBytes);
}

/// Service for downloading and managing offline videos
class DownloadService {
  static final Dio _dio = Dio();
  static final Map<String, CancelToken> _activeDownloads = {};
  static final Map<String, DownloadProgress> _progressMap = {};
  static Function(String videoId, DownloadProgress progress)? onProgressUpdate;

  /// Get the downloads directory
  static Future<Directory> _getDownloadsDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final downloadsDir = Directory('${appDir.path}/downloads');
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
    return downloadsDir;
  }

  /// Get the metadata file path
  static Future<File> _getMetadataFile() async {
    final dir = await _getDownloadsDir();
    return File('${dir.path}/metadata.json');
  }

  /// Load all downloaded videos metadata
  static Future<List<DownloadedVideo>> getDownloadedVideos() async {
    try {
      final file = await _getMetadataFile();
      if (!await file.exists()) return [];
      
      final content = await file.readAsString();
      final List<dynamic> jsonList = json.decode(content);
      
      final videos = <DownloadedVideo>[];
      for (final item in jsonList) {
        final video = DownloadedVideo.fromJson(item);
        // Verify file still exists
        if (await File(video.localVideoPath).exists()) {
          videos.add(video);
        }
      }
      return videos;
    } catch (e) {
      return [];
    }
  }

  /// Save metadata for all downloaded videos
  static Future<void> _saveMetadata(List<DownloadedVideo> videos) async {
    final file = await _getMetadataFile();
    final jsonList = videos.map((v) => v.toJson()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  /// Check if a video is downloaded
  static Future<bool> isDownloaded(String videoId) async {
    final videos = await getDownloadedVideos();
    return videos.any((v) => v.id == videoId);
  }

  /// Get download status for a video
  static DownloadStatus getDownloadStatus(String videoId) {
    if (_progressMap.containsKey(videoId)) {
      return _progressMap[videoId]!.status;
    }
    return DownloadStatus.notDownloaded;
  }

  /// Get download progress for a video
  static DownloadProgress? getProgress(String videoId) {
    return _progressMap[videoId];
  }

  /// Download a video for offline viewing
  static Future<DownloadedVideo?> downloadVideo({
    required Video video,
    required String videoUrl,
    Function(DownloadProgress progress)? onProgress,
  }) async {
    if (videoUrl.isEmpty) {
      _updateProgress(video.id, DownloadProgress(
        videoId: video.id,
        status: DownloadStatus.failed,
        error: 'No video URL available',
      ));
      return null;
    }

    final cancelToken = CancelToken();
    _activeDownloads[video.id] = cancelToken;

    try {
      final dir = await _getDownloadsDir();
      final videoFileName = 'video_${video.id}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final videoPath = '${dir.path}/$videoFileName';

      // Initialize progress
      _updateProgress(video.id, DownloadProgress(
        videoId: video.id,
        status: DownloadStatus.downloading,
        progress: 0,
      ));

      // Download video file
      await _dio.download(
        videoUrl,
        videoPath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = DownloadProgress(
              videoId: video.id,
              status: DownloadStatus.downloading,
              progress: received / total,
              downloadedBytes: received,
              totalBytes: total,
            );
            _updateProgress(video.id, progress);
            onProgress?.call(progress);
          }
        },
      );

      // Download thumbnail if available
      String? localThumbnailPath;
      if (video.thumbnailUrl.isNotEmpty) {
        try {
          final thumbFileName = 'thumb_${video.id}.jpg';
          localThumbnailPath = '${dir.path}/$thumbFileName';
          await _dio.download(video.thumbnailUrl, localThumbnailPath);
        } catch (_) {
          // Thumbnail download failed, continue without it
          localThumbnailPath = null;
        }
      }

      // Get file size
      final videoFile = File(videoPath);
      final fileSize = await videoFile.length();

      // Create metadata
      final downloadedVideo = DownloadedVideo(
        id: video.id,
        title: video.title,
        description: video.description,
        thumbnailUrl: video.thumbnailUrl,
        localVideoPath: videoPath,
        localThumbnailPath: localThumbnailPath,
        instructorName: video.instructorName,
        categoryName: video.categoryName,
        durationSeconds: video.duration.inSeconds,
        formattedDuration: video.formattedDuration,
        downloadedAt: DateTime.now(),
        fileSizeBytes: fileSize,
      );

      // Save to metadata
      final allVideos = await getDownloadedVideos();
      allVideos.removeWhere((v) => v.id == video.id); // Remove if exists
      allVideos.add(downloadedVideo);
      await _saveMetadata(allVideos);

      // Update progress
      _updateProgress(video.id, DownloadProgress(
        videoId: video.id,
        status: DownloadStatus.downloaded,
        progress: 1.0,
        downloadedBytes: fileSize,
        totalBytes: fileSize,
      ));

      _activeDownloads.remove(video.id);
      return downloadedVideo;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        _updateProgress(video.id, DownloadProgress(
          videoId: video.id,
          status: DownloadStatus.paused,
        ));
      } else {
        _updateProgress(video.id, DownloadProgress(
          videoId: video.id,
          status: DownloadStatus.failed,
          error: e.message ?? 'Download failed',
        ));
      }
      _activeDownloads.remove(video.id);
      return null;
    } catch (e) {
      _updateProgress(video.id, DownloadProgress(
        videoId: video.id,
        status: DownloadStatus.failed,
        error: e.toString(),
      ));
      _activeDownloads.remove(video.id);
      return null;
    }
  }

  /// Cancel an ongoing download
  static void cancelDownload(String videoId) {
    if (_activeDownloads.containsKey(videoId)) {
      _activeDownloads[videoId]!.cancel();
      _activeDownloads.remove(videoId);
      _progressMap.remove(videoId);
    }
  }

  /// Delete a downloaded video
  static Future<bool> deleteDownload(String videoId) async {
    try {
      final videos = await getDownloadedVideos();
      final video = videos.firstWhere(
        (v) => v.id == videoId,
        orElse: () => throw Exception('Video not found'),
      );

      // Delete video file
      final videoFile = File(video.localVideoPath);
      if (await videoFile.exists()) {
        await videoFile.delete();
      }

      // Delete thumbnail if exists
      if (video.localThumbnailPath != null) {
        final thumbFile = File(video.localThumbnailPath!);
        if (await thumbFile.exists()) {
          await thumbFile.delete();
        }
      }

      // Update metadata
      videos.removeWhere((v) => v.id == videoId);
      await _saveMetadata(videos);

      _progressMap.remove(videoId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get a specific downloaded video
  static Future<DownloadedVideo?> getDownloadedVideo(String videoId) async {
    final videos = await getDownloadedVideos();
    try {
      return videos.firstWhere((v) => v.id == videoId);
    } catch (_) {
      return null;
    }
  }

  /// Get total storage used by downloads
  static Future<int> getTotalStorageUsed() async {
    final videos = await getDownloadedVideos();
    return videos.fold<int>(0, (sum, v) => sum + v.fileSizeBytes);
  }

  /// Clear all downloads
  static Future<void> clearAllDownloads() async {
    final videos = await getDownloadedVideos();
    for (final video in videos) {
      await deleteDownload(video.id);
    }
  }

  static void _updateProgress(String videoId, DownloadProgress progress) {
    _progressMap[videoId] = progress;
    onProgressUpdate?.call(videoId, progress);
  }
}
