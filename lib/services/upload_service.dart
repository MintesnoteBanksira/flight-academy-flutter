import 'dart:io';
import 'package:dio/dio.dart';
import 'api_service.dart';
import 'api_config.dart';

/// Upload progress callback
typedef UploadProgressCallback = void Function(int sent, int total);

/// Upload result model
class UploadResult {
  final bool success;
  final String? message;
  final String? videoUrl;
  final String? key;
  final int? videoId;

  UploadResult({
    required this.success,
    this.message,
    this.videoUrl,
    this.key,
    this.videoId,
  });
}

/// Service for uploading videos and thumbnails to R2
class UploadService {
  static final ApiService _api = ApiService();

  /// Get a presigned URL for direct upload to R2
  static Future<Map<String, String>?> getPresignedUrl({
    required String filename,
    String folder = 'videos',
  }) async {
    try {
      final response = await _api.get(
        '/upload/presigned-url',
        queryParams: {
          'filename': filename,
          'folder': folder,
        },
      );

      if (response.statusCode == 200) {
        return {
          'upload_url': response.data['upload_url'],
          'key': response.data['key'],
          'public_url': response.data['public_url'],
        };
      }
      return null;
    } catch (e) {
      print('Get presigned URL error: $e');
      return null;
    }
  }

  /// Upload video file directly to R2 using presigned URL
  static Future<UploadResult> uploadVideoToR2({
    required File videoFile,
    required String uploadUrl,
    UploadProgressCallback? onProgress,
  }) async {
    try {
      final dio = Dio();
      
      final response = await dio.put(
        uploadUrl,
        data: videoFile.openRead(),
        options: Options(
          headers: {
            'Content-Type': 'video/mp4',
            'Content-Length': await videoFile.length(),
          },
        ),
        onSendProgress: onProgress,
      );

      if (response.statusCode == 200) {
        return UploadResult(
          success: true,
          message: 'Video uploaded successfully',
        );
      }

      return UploadResult(
        success: false,
        message: 'Upload failed with status ${response.statusCode}',
      );
    } catch (e) {
      return UploadResult(
        success: false,
        message: 'Upload error: $e',
      );
    }
  }

  /// Upload thumbnail file directly to R2 using presigned URL
  static Future<UploadResult> uploadThumbnailToR2({
    required File thumbnailFile,
    required String uploadUrl,
    UploadProgressCallback? onProgress,
  }) async {
    try {
      final dio = Dio();
      final extension = thumbnailFile.path.split('.').last.toLowerCase();
      String contentType = 'image/jpeg';
      if (extension == 'png') {
        contentType = 'image/png';
      } else if (extension == 'webp') {
        contentType = 'image/webp';
      }
      
      final response = await dio.put(
        uploadUrl,
        data: thumbnailFile.openRead(),
        options: Options(
          headers: {
            'Content-Type': contentType,
            'Content-Length': await thumbnailFile.length(),
          },
        ),
        onSendProgress: onProgress,
      );

      if (response.statusCode == 200) {
        return UploadResult(
          success: true,
          message: 'Thumbnail uploaded successfully',
        );
      }

      return UploadResult(
        success: false,
        message: 'Thumbnail upload failed with status ${response.statusCode}',
      );
    } catch (e) {
      return UploadResult(
        success: false,
        message: 'Thumbnail upload error: $e',
      );
    }
  }

  /// Upload video through the server (simpler but slower for large files)
  static Future<UploadResult> uploadVideo({
    required File videoFile,
    required String title,
    required String description,
    required int categoryId,
    int durationSeconds = 0,
    bool isPremium = false,
    bool isFeatured = false,
    List<String> tags = const [],
    UploadProgressCallback? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          videoFile.path,
          filename: videoFile.path.split('/').last,
        ),
        'title': title,
        'description': description,
        'category_id': categoryId,
        'duration_seconds': durationSeconds,
        'is_premium': isPremium,
        'is_featured': isFeatured,
        'tags': tags.join(','),
      });

      final dio = Dio(BaseOptions(
        baseUrl: ApiConfig.apiBaseUrl,
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      ));
      
      final response = await dio.post(
        '/upload/video',
        data: formData,
        onSendProgress: onProgress,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return UploadResult(
          success: true,
          message: 'Video uploaded successfully',
          videoId: data['video']?['id'],
          videoUrl: data['video']?['video_url'],
        );
      }

      return UploadResult(
        success: false,
        message: response.data?['detail'] ?? 'Upload failed',
      );
    } on DioException catch (e) {
      return UploadResult(
        success: false,
        message: e.response?.data?['detail'] ?? 'Upload error: ${e.message}',
      );
    }
  }

  /// Upload thumbnail for a video
  static Future<UploadResult> uploadThumbnail({
    required int videoId,
    required File thumbnailFile,
    UploadProgressCallback? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          thumbnailFile.path,
          filename: thumbnailFile.path.split('/').last,
        ),
      });

      final response = await _api.post(
        '/upload/thumbnail/$videoId',
        data: formData,
      );

      if (response.statusCode == 200) {
        return UploadResult(
          success: true,
          message: 'Thumbnail uploaded successfully',
          videoUrl: response.data['thumbnail_url'],
        );
      }

      return UploadResult(
        success: false,
        message: 'Thumbnail upload failed',
      );
    } catch (e) {
      return UploadResult(
        success: false,
        message: 'Thumbnail upload error: $e',
      );
    }
  }

  /// Register a video after uploading via presigned URL
  static Future<UploadResult> registerVideo({
    required String title,
    required String description,
    required int categoryId,
    required String videoKey,
    required String videoUrl,
    int durationSeconds = 0,
    bool isPremium = false,
    String thumbnailUrl = '',
  }) async {
    try {
      final formData = FormData.fromMap({
        'title': title,
        'description': description,
        'category_id': categoryId,
        'video_key': videoKey,
        'video_url': videoUrl,
        'duration_seconds': durationSeconds,
        'is_premium': isPremium,
        'thumbnail_url': thumbnailUrl,
      });

      final response = await _api.post(
        '/upload/register',
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return UploadResult(
          success: true,
          message: 'Video registered successfully',
          videoId: data['video']?['id'],
          videoUrl: data['video']?['video_url'],
        );
      }

      return UploadResult(
        success: false,
        message: response.data?['detail'] ?? 'Registration failed',
      );
    } on DioException catch (e) {
      return UploadResult(
        success: false,
        message: e.response?.data?['detail'] ?? 'Registration error: ${e.message}',
      );
    }
  }

  /// Delete a video
  static Future<bool> deleteVideo(int videoId) async {
    try {
      final response = await _api.delete('/upload/video/$videoId');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
