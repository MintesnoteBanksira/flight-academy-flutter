import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../data/models/video_model.dart';
import '../../../data/mock/mock_data.dart';
import '../../../services/video_service.dart' hide VideoProgress;
import '../../../services/api_converters.dart';
import '../../../services/download_service.dart';
import 'video_player_screen.dart';

class VideoDetailScreen extends StatefulWidget {
  final Video video;

  const VideoDetailScreen({super.key, required this.video});

  @override
  State<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends State<VideoDetailScreen> {
  bool _isBookmarked = false;
  bool _isLiked = false;
  bool _isDownloaded = false;
  bool _isDownloading = false;
  double _downloadProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _checkDownloadStatus();
  }

  Future<void> _checkDownloadStatus() async {
    final isDownloaded = await DownloadService.isDownloaded(widget.video.id);
    if (mounted) {
      setState(() => _isDownloaded = isDownloaded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = MockData.getProgressForVideo(widget.video.id);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
        ),
        child: CustomScrollView(
          slivers: [
            // Hero Image with App Bar
            _buildHeroSection(isDark),
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category & Premium Badge
                    _buildBadges(isDark),
                    const SizedBox(height: 16),
                    // Title
                    Text(
                      widget.video.title,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.lightTextPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Stats Row
                    _buildStatsRow(isDark),
                    const SizedBox(height: 20),
                    // Progress (if any)
                    if (progress != null) _buildProgressSection(progress, isDark),
                    // Action Buttons
                    _buildActionButtons(isDark),
                    const SizedBox(height: 24),
                    // Instructor
                    _buildInstructorSection(isDark),
                    const SizedBox(height: 24),
                    // Description
                    _buildDescriptionSection(isDark),
                    const SizedBox(height: 24),
                    // Tags
                    _buildTagsSection(isDark),
                    const SizedBox(height: 32),
                    // Related Videos
                    _buildRelatedVideos(isDark),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(bool isDark) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      leadingWidth: 100,
      leading: Row(
        children: [
          const SizedBox(width: 8),
          // Back Button
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          // Home Button (Logo)
          GestureDetector(
            onTap: () => navigateToHome(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: isDark ? AppTheme.goldGradient : AppTheme.lightGradient,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Icon(
                Icons.flight,
                size: 18,
                color: isDark ? AppTheme.darkBackground : Colors.white,
              ),
            ),
          ),
        ],
      ),
      actions: [
        // Theme Toggle
        IconButton(
          onPressed: () => themeProvider.toggleTheme(),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppTheme.darkAccent : Colors.white,
              size: 20,
            ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
          ),
        ),
        IconButton(
          onPressed: () {
            setState(() => _isBookmarked = !_isBookmarked);
          },
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _isBookmarked ? AppTheme.darkAccent : Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail
            Image.network(
              widget.video.thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
                child: const Icon(Icons.flight, size: 64, color: Colors.grey),
              ),
            ),
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
            // Play Button
            Center(
              child: GestureDetector(
                onTap: () => _playVideo(),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Duration Badge
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.video.formattedDuration,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadges(bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                .withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.video.categoryName,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
            ),
          ),
        ),
        if (widget.video.isPremium) ...[
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, size: 14, color: Colors.black),
                const SizedBox(width: 4),
                Text(
                  'PREMIUM',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatsRow(bool isDark) {
    return Row(
      children: [
        // Rating
        Icon(
          Icons.star,
          size: 20,
          color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
        ),
        const SizedBox(width: 4),
        Text(
          widget.video.rating.toStringAsFixed(1),
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        Text(
          ' (${widget.video.ratingCount} reviews)',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        const SizedBox(width: 20),
        // Views
        Icon(
          Icons.visibility_outlined,
          size: 18,
          color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
        ),
        const SizedBox(width: 4),
        Text(
          widget.video.formattedViews,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        const SizedBox(width: 20),
        // Likes
        Icon(
          Icons.favorite_outline,
          size: 18,
          color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
        ),
        const SizedBox(width: 4),
        Text(
          '${widget.video.likeCount}',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection(VideoProgress progress, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Progress',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
              ),
              Text(
                '${(progress.progressPercent * 100).toInt()}%',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.progressPercent,
              minHeight: 6,
              backgroundColor: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              valueColor: AlwaysStoppedAnimation(
                isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDark) {
    return Row(
      children: [
        // Watch Now Button
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _playVideo,
            icon: const Icon(Icons.play_arrow, size: 22),
            label: Text(
              MockData.getProgressForVideo(widget.video.id) != null
                  ? 'Continue'
                  : 'Watch Now',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              foregroundColor: isDark ? AppTheme.darkBackground : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Like Button
        _buildIconButton(
          icon: _isLiked ? Icons.favorite : Icons.favorite_border,
          isActive: _isLiked,
          isDark: isDark,
          onTap: () => setState(() => _isLiked = !_isLiked),
        ),
        const SizedBox(width: 8),
        // Download Button
        _buildDownloadButton(isDark),
      ],
    );
  }

  Widget _buildDownloadButton(bool isDark) {
    if (_isDownloading) {
      // Show progress
      return Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: _downloadProgress,
              strokeWidth: 2,
              color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
            ),
            Text(
              '${(_downloadProgress * 100).toInt()}%',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
          ],
        ),
      );
    }

    if (_isDownloaded) {
      // Show downloaded state
      return GestureDetector(
        onTap: _showDownloadOptions,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppTheme.success.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.success),
          ),
          child: const Icon(
            Icons.download_done,
            color: AppTheme.success,
            size: 24,
          ),
        ),
      );
    }

    // Show download button
    return _buildIconButton(
      icon: Icons.download_outlined,
      isDark: isDark,
      onTap: _startDownload,
    );
  }

  Future<void> _startDownload() async {
    if (!widget.video.isDownloadable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This video is not available for download')),
      );
      return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    // First fetch the full video details to get the video URL
    final apiVideo = await VideoService.getVideo(int.parse(widget.video.id));
    
    if (apiVideo == null || apiVideo.videoUrl == null || apiVideo.videoUrl!.isEmpty) {
      if (mounted) {
        setState(() => _isDownloading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to get video URL')),
        );
      }
      return;
    }

    final result = await DownloadService.downloadVideo(
      video: widget.video,
      videoUrl: apiVideo.videoUrl!,
      onProgress: (progress) {
        if (mounted) {
          setState(() => _downloadProgress = progress.progress);
        }
      },
    );

    if (mounted) {
      setState(() {
        _isDownloading = false;
        _isDownloaded = result != null;
      });

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded "${widget.video.title}" (${result.fileSizeFormatted})'),
            backgroundColor: AppTheme.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download failed'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _showDownloadOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.play_arrow, color: AppTheme.success),
                ),
                title: Text(
                  'Play Offline',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Watch without internet'),
                onTap: () async {
                  Navigator.pop(context);
                  final downloaded = await DownloadService.getDownloadedVideo(widget.video.id);
                  if (downloaded != null && mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPlayerScreen(video: downloaded.toVideo()),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete_outline, color: AppTheme.error),
                ),
                title: Text(
                  'Delete Download',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Remove from device'),
                onTap: () async {
                  Navigator.pop(context);
                  final success = await DownloadService.deleteDownload(widget.video.id);
                  if (success && mounted) {
                    setState(() => _isDownloaded = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Download deleted')),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    bool isActive = false,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Icon(
          icon,
          color: isActive
              ? AppTheme.error
              : isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildInstructorSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: isDark ? AppTheme.goldGradient : AppTheme.lightGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                widget.video.instructorName
                    .split(' ')
                    .map((n) => n[0])
                    .take(2)
                    .join(),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.darkBackground : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.video.instructorName,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.video.instructorRank,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          // View Profile
          TextButton(
            onPressed: () {},
            child: Text(
              'View Profile',
              style: TextStyle(
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this Session',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Text(
          widget.video.description,
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.6,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Topics Covered',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.video.tags.map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkSurfaceVariant
                    : AppTheme.lightSurfaceVariant,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                ),
              ),
              child: Text(
                '#$tag',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRelatedVideos(bool isDark) {
    final related = MockData.getVideosByCategory(widget.video.categoryId)
        .where((v) => v.id != widget.video.id)
        .take(3)
        .toList();

    if (related.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Related Sessions',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        ...related.map((video) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRelatedVideoCard(video, isDark),
            )),
      ],
    );
  }

  Widget _buildRelatedVideoCard(Video video, bool isDark) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => VideoDetailScreen(video: video)),
        );
      },
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              child: SizedBox(
                width: 120,
                height: 90,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: isDark
                            ? AppTheme.darkSurfaceVariant
                            : AppTheme.lightSurfaceVariant,
                        child: const Icon(Icons.flight, color: Colors.grey),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      video.title,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.lightTextPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${video.formattedDuration} • ${video.instructorName}',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: isDark
                            ? AppTheme.darkTextTertiary
                            : AppTheme.lightTextTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _playVideo() async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppTheme.darkAccent),
      ),
    );

    try {
      // Fetch full video details from API (includes video_url)
      final apiVideo = await VideoService.getVideo(int.parse(widget.video.id));
      
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      if (apiVideo != null) {
        final fullVideo = apiVideoToVideo(apiVideo);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VideoPlayerScreen(video: fullVideo),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load video details')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}
