import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';

/// Concept 3: Bold Editorial (inspired by Bloomberg / The Economist)
/// - Massive serif headlines (56pt+), clean sans-serif body
/// - Magazine-style asymmetric grid layout
/// - Single accent color (deep red #C41E3A) against black text on white
/// - Authoritative, intellectual, content from an institution you trust

class Concept3Editorial extends StatelessWidget {
  const Concept3Editorial({super.key});

  static const Color bgColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF666666);
  static const Color accentRed = Color(0xFFC41E3A);
  static const Color dividerColor = Color(0xFFE5E5E5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60), // Space for showcase top bar
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFeaturedStory(),
                    _buildDivider(),
                    _buildSectionHeader('Latest Briefings'),
                    _buildArticleList(),
                    _buildDivider(),
                    _buildSectionHeader('By Category'),
                    _buildCategoryTabs(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: dividerColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          Text(
            'FLIGHT',
            style: GoogleFonts.dmSerifDisplay(
              color: textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'BRIEF',
            style: GoogleFonts.dmSerifDisplay(
              color: accentRed,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.search, color: textPrimary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_outline, color: textPrimary),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedStory() {
    final featured = MockData.featuredVideos.first;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accentRed,
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              featured.category.toUpperCase(),
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Large headline
          Text(
            featured.title,
            style: GoogleFonts.dmSerifDisplay(
              color: textPrimary,
              fontSize: 42,
              height: 1.1,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          // Subtitle / deck
          Text(
            featured.subtitle,
            style: GoogleFonts.inter(
              color: textSecondary,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          // Featured image placeholder
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _hexToColor(featured.thumbnailColor).withOpacity(0.1),
              border: Border.all(color: dividerColor),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_circle_outline,
                        size: 56,
                        color: _hexToColor(featured.thumbnailColor),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'WATCH VIDEO',
                        style: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Text(
                    featured.duration,
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Byline
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: textPrimary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Captain J. Morrison',
                    style: GoogleFonts.inter(
                      color: textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Chief Flight Instructor',
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: dividerColor,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            color: accentRed,
          ),
          const SizedBox(width: 12),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.inter(
              color: textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleList() {
    final videos = MockData.newThisWeek;
    return Column(
      children: videos.map((video) => _buildArticleItem(video)).toList(),
    );
  }

  Widget _buildArticleItem(TrainingVideo video) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: dividerColor, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          Container(
            width: 100,
            height: 70,
            decoration: BoxDecoration(
              color: _hexToColor(video.thumbnailColor).withOpacity(0.15),
              border: Border.all(color: dividerColor),
            ),
            child: Center(
              child: Icon(
                Icons.play_arrow,
                color: _hexToColor(video.thumbnailColor),
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.category.toUpperCase(),
                  style: GoogleFonts.inter(
                    color: accentRed,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  video.title,
                  style: GoogleFonts.dmSerifDisplay(
                    color: textPrimary,
                    fontSize: 17,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${video.duration} watch',
                      style: GoogleFonts.inter(
                        color: textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.bookmark_outline,
                      size: 14,
                      color: textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: MockData.categories.length,
        itemBuilder: (context, index) {
          final category = MockData.categories[index];
          final isSelected = index == 0;
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? textPrimary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? textPrimary : dividerColor,
                ),
              ),
              child: Text(
                category.name,
                style: GoogleFonts.inter(
                  color: isSelected ? Colors.white : textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: dividerColor, width: 1),
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.article, 'Briefings', true),
            _buildNavItem(Icons.explore_outlined, 'Explore', false),
            _buildNavItem(Icons.download_outlined, 'Saved', false),
            _buildNavItem(Icons.person_outline, 'Profile', false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isActive ? accentRed : textSecondary,
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            color: isActive ? accentRed : textSecondary,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Color _hexToColor(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }
}
