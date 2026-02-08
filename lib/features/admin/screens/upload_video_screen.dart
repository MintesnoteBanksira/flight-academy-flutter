import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../services/video_service.dart';
import '../../../services/upload_service.dart';
import '../../../services/compression_service.dart';
import 'admin_shell.dart';

class UploadVideoScreen extends StatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  int? _selectedCategoryId;
  bool _isPremium = false;
  bool _isDownloadable = true;
  bool _isUploading = false;
  bool _isCompressing = false;
  double _uploadProgress = 0.0;
  double _compressionProgress = 0.0;
  String _statusMessage = '';
  List<String> _tags = [];
  final _tagController = TextEditingController();
  
  // File selection
  File? _selectedVideo;
  String? _selectedVideoName;
  int? _originalFileSize;
  File? _compressedVideo;
  int? _compressedFileSize;
  File? _selectedThumbnail;
  
  // Compression settings
  CompressionQuality _selectedQuality = CompressionQuality.medium;
  bool _enableCompression = true;
  
  // Categories from API
  List<ApiCategory> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final categories = await VideoService.getCategories();
    if (mounted) {
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final size = await file.length();
      
      setState(() {
        _selectedVideo = file;
        _selectedVideoName = result.files.single.name;
        _originalFileSize = size;
        _compressedVideo = null;
        _compressedFileSize = null;
        // Auto-select compression quality based on file size
        _selectedQuality = CompressionService.getRecommendedQuality(size);
      });
    }
  }

  Future<void> _pickThumbnail() async {
    final picker = ImagePicker();
    final result = await picker.pickImage(source: ImageSource.gallery);
    
    if (result != null) {
      setState(() {
        _selectedThumbnail = File(result.path);
      });
    }
  }

  Future<void> _generateThumbnail() async {
    if (_selectedVideo == null) return;
    
    setState(() => _statusMessage = 'Generating thumbnail...');
    
    final thumbnail = await CompressionService.generateThumbnail(
      _selectedVideo!,
      quality: 80,
      position: 1, // 1 second into the video
    );
    
    if (thumbnail != null && mounted) {
      setState(() {
        _selectedThumbnail = thumbnail;
        _statusMessage = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thumbnail generated!')),
      );
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
  }

  Future<void> _compressVideo() async {
    if (_selectedVideo == null) return;
    
    setState(() {
      _isCompressing = true;
      _compressionProgress = 0.0;
      _statusMessage = 'Compressing video...';
    });

    final result = await CompressionService.compressVideo(
      videoFile: _selectedVideo!,
      quality: _selectedQuality,
      onProgress: (progress) {
        if (mounted) {
          setState(() => _compressionProgress = progress);
        }
      },
    );

    if (mounted) {
      setState(() {
        _isCompressing = false;
        _statusMessage = '';
      });

      if (result.success && result.compressedFile != null) {
        setState(() {
          _compressedVideo = result.compressedFile;
          _compressedFileSize = result.compressedSize;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Compressed! ${result.originalSizeFormatted} → ${result.compressedSizeFormatted} (saved ${result.savedPercentage})',
            ),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Compression failed: ${result.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _uploadVideo() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a video file')),
      );
      return;
    }
    
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    try {
      // Determine which file to upload (compressed or original)
      File videoToUpload = _selectedVideo!;
      
      // If compression is enabled and we don't have a compressed version yet, compress first
      if (_enableCompression && _compressedVideo == null && _originalFileSize != null && _originalFileSize! > 5 * 1024 * 1024) {
        setState(() => _statusMessage = 'Compressing video first...');
        
        final compressionResult = await CompressionService.compressVideo(
          videoFile: _selectedVideo!,
          quality: _selectedQuality,
          onProgress: (progress) {
            if (mounted) {
              setState(() {
                _compressionProgress = progress;
                _statusMessage = 'Compressing... ${progress.toInt()}%';
              });
            }
          },
        );
        
        if (compressionResult.success && compressionResult.compressedFile != null) {
          videoToUpload = compressionResult.compressedFile!;
          setState(() {
            _compressedVideo = compressionResult.compressedFile;
            _compressedFileSize = compressionResult.compressedSize;
          });
        }
      } else if (_compressedVideo != null) {
        videoToUpload = _compressedVideo!;
      }

      setState(() => _statusMessage = 'Getting upload URL...');

      // Step 1: Get presigned URL
      final presigned = await UploadService.getPresignedUrl(
        filename: _selectedVideoName ?? 'video.mp4',
        folder: 'videos',
      );

      if (presigned == null) {
        throw Exception('Failed to get upload URL');
      }

      setState(() => _statusMessage = 'Uploading video...');

      // Step 2: Upload video to R2
      final uploadResult = await UploadService.uploadVideoToR2(
        videoFile: videoToUpload,
        uploadUrl: presigned['upload_url']!,
        onProgress: (sent, total) {
          if (mounted) {
            setState(() {
              _uploadProgress = sent / total;
              _statusMessage = 'Uploading... ${(_uploadProgress * 100).toInt()}%';
            });
          }
        },
      );

      if (!uploadResult.success) {
        throw Exception(uploadResult.message);
      }

      // Step 3: Upload thumbnail to R2 if selected
      String thumbnailUrl = '';
      if (_selectedThumbnail != null) {
        setState(() => _statusMessage = 'Uploading thumbnail...');
        
        final thumbPresigned = await UploadService.getPresignedUrl(
          filename: _selectedThumbnail!.path.split('/').last,
          folder: 'thumbnails',
        );
        
        if (thumbPresigned != null) {
          final thumbResult = await UploadService.uploadThumbnailToR2(
            thumbnailFile: _selectedThumbnail!,
            uploadUrl: thumbPresigned['upload_url']!,
          );
          
          if (thumbResult.success) {
            thumbnailUrl = thumbPresigned['public_url']!;
          }
        }
      }

      setState(() => _statusMessage = 'Registering video...');

      // Step 4: Register video in database
      final registerResult = await UploadService.registerVideo(
        title: _titleController.text,
        description: _descriptionController.text,
        categoryId: _selectedCategoryId!,
        videoKey: presigned['key']!,
        videoUrl: presigned['public_url']!,
        isPremium: _isPremium,
        thumbnailUrl: thumbnailUrl,
      );

      if (!registerResult.success) {
        throw Exception(registerResult.message);
      }

      // Clean up compression cache
      await CompressionService.deleteAllCache();

      if (mounted) {
        setState(() {
          _isUploading = false;
          _statusMessage = '';
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Video uploaded and published!\n${_titleController.text}'),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 3),
          ),
        );
        
        // Clear form
        _titleController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedVideo = null;
          _selectedVideoName = null;
          _originalFileSize = null;
          _compressedVideo = null;
          _compressedFileSize = null;
          _selectedThumbnail = null;
          _selectedCategoryId = null;
          _tags = [];
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _statusMessage = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            // Logo (Dashboard Button)
            GestureDetector(
              onTap: () => adminShellKey.currentState?.goToDashboard(),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: isDark ? AppTheme.goldGradient : AppTheme.lightGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.flight,
                  size: 18,
                  color: isDark ? AppTheme.darkBackground : Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Upload Video',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => themeProvider.toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
            ),
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Video Upload Area
              _buildUploadArea(isDark),
              const SizedBox(height: 16),
              // Compression Settings (if video selected)
              if (_selectedVideo != null) ...[
                _buildCompressionSettings(isDark),
                const SizedBox(height: 24),
              ],
              // Thumbnail Upload
              _buildThumbnailUpload(isDark),
              const SizedBox(height: 24),
              // Title
              _buildTextField(
                controller: _titleController,
                label: 'Video Title',
                hint: 'Enter a descriptive title',
                isDark: isDark,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Description
              _buildTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Describe what students will learn...',
                isDark: isDark,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Category
              _buildCategorySelector(isDark),
              const SizedBox(height: 20),
              // Tags
              _buildTagsInput(isDark),
              const SizedBox(height: 24),
              // Options
              _buildOptions(isDark),
              const SizedBox(height: 32),
              // Upload Button
              _buildUploadButton(isDark),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadArea(bool isDark) {
    return GestureDetector(
      onTap: (_isUploading || _isCompressing) ? null : _pickVideo,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _selectedVideo != null
              ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent).withValues(alpha: 0.1)
              : isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _selectedVideo != null
                ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                : isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                    .withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _selectedVideo != null ? Icons.check_circle : Icons.cloud_upload_outlined,
                size: 32,
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedVideo != null 
                  ? _selectedVideoName ?? 'Video selected'
                  : 'Tap to select video',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            if (_selectedVideo != null && _originalFileSize != null)
              Text(
                _compressedFileSize != null
                    ? 'Original: ${_formatBytes(_originalFileSize!)} → Compressed: ${_formatBytes(_compressedFileSize!)}'
                    : 'Size: ${_formatBytes(_originalFileSize!)}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: _compressedFileSize != null 
                      ? AppTheme.success 
                      : (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                  fontWeight: _compressedFileSize != null ? FontWeight.w600 : FontWeight.normal,
                ),
              )
            else
              Text(
                'MP4, MOV up to 500MB',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompressionSettings(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.compress,
                size: 20,
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
              const SizedBox(width: 8),
              Text(
                'Video Compression',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
              ),
              const Spacer(),
              Switch(
                value: _enableCompression,
                onChanged: (value) => setState(() => _enableCompression = value),
                activeColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
            ],
          ),
          if (_enableCompression) ...[
            const SizedBox(height: 12),
            Text(
              'Quality',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: CompressionQuality.values.map((quality) {
                final isSelected = _selectedQuality == quality;
                final label = switch (quality) {
                  CompressionQuality.low => 'Low\n(360p)',
                  CompressionQuality.medium => 'Medium\n(480p)',
                  CompressionQuality.high => 'High\n(720p)',
                  CompressionQuality.original => 'Original',
                };
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedQuality = quality),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                        ),
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? (isDark ? AppTheme.darkBackground : Colors.white)
                              : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // Compress Now Button
            if (_compressedVideo == null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isCompressing ? null : _compressVideo,
                  icon: _isCompressing 
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                          ),
                        )
                      : const Icon(Icons.compress, size: 18),
                  label: Text(_isCompressing 
                      ? 'Compressing... ${_compressionProgress.toInt()}%'
                      : 'Compress Now (Optional)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                    side: BorderSide(
                      color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                    ),
                  ),
                ),
              ),
            if (_compressedVideo != null)
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: AppTheme.success),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Compressed! Saved ${((1 - (_compressedFileSize! / _originalFileSize!)) * 100).toInt()}%',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppTheme.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
          ],
          if (!_enableCompression)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Compression reduces file size for faster uploads. Recommended for Ethiopian internet.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildThumbnailUpload(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thumbnail',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            GestureDetector(
              onTap: _pickThumbnail,
              child: Container(
                height: 100,
                width: 180,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedThumbnail != null
                        ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                        : isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  ),
                  image: _selectedThumbnail != null
                      ? DecorationImage(
                          image: FileImage(_selectedThumbnail!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _selectedThumbnail == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 28,
                            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add thumbnail',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            // Auto-generate button
            if (_selectedVideo != null && _selectedThumbnail == null)
              OutlinedButton.icon(
                onPressed: _generateThumbnail,
                icon: const Icon(Icons.auto_fix_high, size: 16),
                label: const Text('Auto\nGenerate'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  foregroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool isDark,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildCategorySelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            ),
          ),
          child: _isLoadingCategories
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedCategoryId,
                    hint: Text(
                      'Select a category',
                      style: GoogleFonts.inter(
                        color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
                      ),
                    ),
                    isExpanded: true,
                    dropdownColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                    ),
                    items: _categories.map((category) {
                      return DropdownMenuItem<int>(
                        value: category.id,
                        child: Text(
                          category.name,
                          style: GoogleFonts.inter(
                            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() {
                      _selectedCategoryId = value;
                    }),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildTagsInput(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tagController,
                style: TextStyle(
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Add a tag',
                ),
                onSubmitted: (_) => _addTag(),
              ),
            ),
            const SizedBox(width: 12),
            IconButton.filled(
              onPressed: _addTag,
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                foregroundColor: isDark ? AppTheme.darkBackground : Colors.white,
              ),
            ),
          ],
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              return Chip(
                label: Text(tag),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () => _removeTag(tag),
                backgroundColor: isDark
                    ? AppTheme.darkSurfaceVariant
                    : AppTheme.lightSurfaceVariant,
                labelStyle: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildOptions(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: Text(
              'Premium Content',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            subtitle: Text(
              'Restrict to premium subscribers only',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
              ),
            ),
            value: _isPremium,
            onChanged: (value) => setState(() => _isPremium = value),
            activeColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
          SwitchListTile(
            title: Text(
              'Allow Downloads',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            subtitle: Text(
              'Let students download for offline viewing',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
              ),
            ),
            value: _isDownloadable,
            onChanged: (value) => setState(() => _isDownloadable = value),
            activeColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton(bool isDark) {
    final isProcessing = _isUploading || _isCompressing;
    
    return Column(
      children: [
        if (isProcessing) ...[
          // Progress indicator
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _isCompressing ? _compressionProgress / 100 : _uploadProgress,
              minHeight: 8,
              backgroundColor: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              valueColor: AlwaysStoppedAnimation(
                isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _statusMessage,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: isProcessing ? null : _uploadVideo,
            icon: isProcessing 
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDark ? AppTheme.darkBackground : Colors.white,
                    ),
                  )
                : const Icon(Icons.upload),
            label: Text(
              isProcessing ? 'Processing...' : 'Upload Video',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              foregroundColor: isDark ? AppTheme.darkBackground : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
