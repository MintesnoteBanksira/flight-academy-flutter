import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';

/// Concept 5: Immersive Stories (inspired by Instagram Stories / TikTok)
/// - Content-FIRST: videos take center stage as near-full-screen cards
/// - Story circles for categories at top
/// - True black (#000000) background, white text, vibrant accents
/// - Addictive, modern, content leaps off the screen

class Concept5ImmersiveStories extends StatelessWidget {
  const Concept5ImmersiveStories({super.key});

  static const Color bgColor = Color(0xFF000000);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E8E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60), // Space for showcase top bar
            _buildStoryCircles(),
            const SizedBox(height: 16),
            Expanded(
              child: _buildVideoFeed(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryCircles() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: MockData.categories.length + 1, // +1 for "All"
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildStoryCircle(
              label: 'All',
              colorHex: '#FFFFFF',
              isSelected: true,
            );
          }
          final category = MockData.categories[index - 1];
          return _buildStoryCircle(
            label: category.name,
            colorHex: category.colorHex,
            isSelected: false,
          );
        },
      ),
    );
  }

  Widget _buildStoryCircle({
    required String label,
    required String colorHex,
    required bool isSelected,
  }) {
    final color = _hexToColor(colorHex);
    return Container(
      width: 76,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [
                        Color(0xFFF58529),
                        Color(0xFFDD2A7B),
                        Color(0xFF8134AF),
                        Color(0xFF515BD4),
                      ],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    )
                  : LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                    ),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: bgColor,
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.white : color.withOpacity(0.3),
                ),
                child: Icon(
                  _getCategoryIcon(label),
                  color: isSelected ? bgColor : color,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              color: isSelected ? textPrimary : textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String label) {
    switch (label.toLowerCase()) {
      case 'all':
        return Icons.play_arrow_rounded;
      case 'pre-flight':
        return Icons.checklist;
      case 'emergency':
        return Icons.warning_amber_rounded;
      case 'navigation':
        return Icons.navigation;
      case 'systems':
        return Icons.settings;
      case 'approaches':
        return Icons.flight_land;
      case 'weather':
        return Icons.cloud;
      default:
        return Icons.play_circle;
    }
  }

  Widget _buildVideoFeed(BuildContext context) {
    final allVideos = [
      ...MockData.featuredVideos,
      ...MockData.newThisWeek,
      ...MockData.continueWatching,
    ];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: allVideos.length,
      itemBuilder: (context, index) {
        return _buildVideoCard(context, allVideos[index]);
      },
    );
  }

  Widget _buildVideoCard(BuildContext context, TrainingVideo video) {
    final cardHeight = MediaQuery.of(context).size.height * 0.55;
    final color = _hexToColor(video.thumbnailColor);

    return Container(
      height: cardHeight,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color,
            color.withOpacity(0.8),
            color.withOpacity(0.6),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Pattern overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.7),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          // Play button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 80,
            child: Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ),
          // Duration badge
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                video.duration,
                style: GoogleFonts.inter(
                  color: textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          // Category badge
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                video.category,
                style: GoogleFonts.inter(
                  color: textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          // Content info
          Positioned(
            left: 20,
            right: 60,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  video.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                // Progress bar if applicable
                if (video.progress > 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: video.progress,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(video.progress * 100).toInt()}%',
                        style: GoogleFonts.inter(
                          color: textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Right side actions
          Positioned(
            right: 12,
            bottom: 20,
            child: Column(
              children: [
                _buildActionButton(Icons.favorite_border, ''),
                const SizedBox(height: 16),
                _buildActionButton(Icons.bookmark_border, ''),
                const SizedBox(height: 16),
                _buildActionButton(Icons.share_outlined, ''),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: textPrimary,
            size: 22,
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: textPrimary,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }

  Color _hexToColor(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }
}
