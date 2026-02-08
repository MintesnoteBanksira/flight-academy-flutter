import 'dart:io';
import 'package:video_compress/video_compress.dart';

/// Video quality presets for compression
enum CompressionQuality {
  low,      // 360p - Very small file, suitable for very slow connections
  medium,   // 480p - Good balance for slow internet
  high,     // 720p - Good quality for normal connections
  original, // No compression
}

/// Result of video compression
class CompressionResult {
  final bool success;
  final File? compressedFile;
  final String? error;
  final int originalSize;
  final int compressedSize;
  final double compressionRatio;
  final Duration? duration;

  CompressionResult({
    required this.success,
    this.compressedFile,
    this.error,
    this.originalSize = 0,
    this.compressedSize = 0,
    this.compressionRatio = 1.0,
    this.duration,
  });

  /// Human readable original size
  String get originalSizeFormatted => _formatBytes(originalSize);
  
  /// Human readable compressed size
  String get compressedSizeFormatted => _formatBytes(compressedSize);
  
  /// Percentage saved
  String get savedPercentage {
    if (originalSize == 0) return '0%';
    final saved = ((1 - compressionRatio) * 100).toInt();
    return '$saved%';
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// Service for compressing videos before upload
class CompressionService {
  static final Subscription _subscription = VideoCompress.compressProgress$.subscribe((progress) {
    _currentProgress = progress;
  });

  static double _currentProgress = 0.0;

  /// Get current compression progress (0.0 to 100.0)
  static double get currentProgress => _currentProgress;

  /// Check if compression is in progress
  static bool get isCompressing => VideoCompress.isCompressing;

  /// Cancel ongoing compression
  static Future<void> cancelCompression() async {
    await VideoCompress.cancelCompression();
  }

  /// Compress a video file
  /// 
  /// Returns a [CompressionResult] with the compressed file or error
  static Future<CompressionResult> compressVideo({
    required File videoFile,
    CompressionQuality quality = CompressionQuality.medium,
    Function(double progress)? onProgress,
  }) async {
    try {
      final originalSize = await videoFile.length();
      
      // If original is small enough, skip compression
      if (originalSize < 5 * 1024 * 1024) { // Less than 5MB
        return CompressionResult(
          success: true,
          compressedFile: videoFile,
          originalSize: originalSize,
          compressedSize: originalSize,
          compressionRatio: 1.0,
        );
      }

      // If user wants original, skip compression
      if (quality == CompressionQuality.original) {
        return CompressionResult(
          success: true,
          compressedFile: videoFile,
          originalSize: originalSize,
          compressedSize: originalSize,
          compressionRatio: 1.0,
        );
      }

      // Map quality to VideoQuality enum
      final videoQuality = _mapQuality(quality);

      // Subscribe to progress if callback provided
      Subscription? progressSubscription;
      if (onProgress != null) {
        progressSubscription = VideoCompress.compressProgress$.subscribe((progress) {
          onProgress(progress);
        });
      }

      // Compress the video
      final info = await VideoCompress.compressVideo(
        videoFile.path,
        quality: videoQuality,
        deleteOrigin: false, // Keep original file
        includeAudio: true,
      );

      // Unsubscribe from progress
      progressSubscription?.unsubscribe();

      if (info == null || info.file == null) {
        return CompressionResult(
          success: false,
          error: 'Compression failed - no output file',
          originalSize: originalSize,
        );
      }

      final compressedSize = await info.file!.length();
      final ratio = compressedSize / originalSize;

      // Get video duration
      Duration? duration;
      if (info.duration != null) {
        duration = Duration(milliseconds: (info.duration! * 1000).toInt());
      }

      return CompressionResult(
        success: true,
        compressedFile: info.file,
        originalSize: originalSize,
        compressedSize: compressedSize,
        compressionRatio: ratio,
        duration: duration,
      );
    } catch (e) {
      return CompressionResult(
        success: false,
        error: e.toString(),
        originalSize: await videoFile.length(),
      );
    }
  }

  /// Get video info without compressing
  static Future<MediaInfo?> getVideoInfo(File videoFile) async {
    try {
      return await VideoCompress.getMediaInfo(videoFile.path);
    } catch (e) {
      return null;
    }
  }

  /// Generate a thumbnail from video
  static Future<File?> generateThumbnail(
    File videoFile, {
    int quality = 50,
    int position = 0, // Position in seconds
  }) async {
    try {
      final thumbnail = await VideoCompress.getFileThumbnail(
        videoFile.path,
        quality: quality,
        position: position * 1000, // Convert to milliseconds
      );
      return thumbnail;
    } catch (e) {
      return null;
    }
  }

  /// Get recommended quality based on file size
  static CompressionQuality getRecommendedQuality(int fileSizeBytes) {
    final sizeMB = fileSizeBytes / (1024 * 1024);
    
    if (sizeMB > 500) {
      return CompressionQuality.low; // Large files need heavy compression
    } else if (sizeMB > 100) {
      return CompressionQuality.medium;
    } else if (sizeMB > 20) {
      return CompressionQuality.high;
    } else {
      return CompressionQuality.original; // Small files don't need compression
    }
  }

  /// Delete all temporary files created during compression
  static Future<void> deleteAllCache() async {
    await VideoCompress.deleteAllCache();
  }

  static VideoQuality _mapQuality(CompressionQuality quality) {
    switch (quality) {
      case CompressionQuality.low:
        return VideoQuality.Res640x480Quality;
      case CompressionQuality.medium:
        return VideoQuality.MediumQuality;
      case CompressionQuality.high:
        return VideoQuality.Res1280x720Quality;
      case CompressionQuality.original:
        return VideoQuality.HighestQuality;
    }
  }

  /// Dispose resources
  static void dispose() {
    _subscription.unsubscribe();
  }
}
