import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';

/// Concept 6: Warm Workspace (inspired by Notion / Linear)
/// - Light, warm, calm: warm white (#FFF8F0), warm charcoal (#37352F)
/// - Collapsible sidebar drawer with tree-view
/// - Generous whitespace, thin dividers, expandable sections
/// - Calm, focused, like a beautifully organized study desk

class Concept6WarmWorkspace extends StatefulWidget {
  const Concept6WarmWorkspace({super.key});

  @override
  State<Concept6WarmWorkspace> createState() => _Concept6WarmWorkspaceState();
}

class _Concept6WarmWorkspaceState extends State<Concept6WarmWorkspace> {
  static const Color bgColor = Color(0xFFFFF8F0);
  static const Color textPrimary = Color(0xFF37352F);
  static const Color textSecondary = Color(0xFF787774);
  static const Color dividerColor = Color(0xFFE8E5E0);
  static const Color terracotta = Color(0xFFC77B58);
  static const Color sage = Color(0xFF8FAE7E);
  static const Color dustyBlue = Color(0xFF7BA7C2);

  final Map<String, bool> _expandedSections = {
    'preflight': true,
    'emergency': false,
    'navigation': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60), // Space for showcase top bar
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcome(),
                    const SizedBox(height: 32),
                    _buildQuickStats(),
                    const SizedBox(height: 32),
                    _buildSectionHeader('CONTINUE TRAINING'),
                    const SizedBox(height: 16),
                    _buildContinueWatching(),
                    const SizedBox(height: 32),
                    _buildSectionHeader('TRAINING MODULES'),
                    const SizedBox(height: 16),
                    _buildExpandableModule(
                      'Pre-flight Procedures',
                      'preflight',
                      terracotta,
                      MockData.journeyVideos.take(3).toList(),
                    ),
                    _buildExpandableModule(
                      'Emergency Procedures',
                      'emergency',
                      const Color(0xFFE07B7B),
                      MockData.journeyVideos.skip(3).take(2).toList(),
                    ),
                    _buildExpandableModule(
                      'Navigation & Approach',
                      'navigation',
                      dustyBlue,
                      MockData.journeyVideos.skip(5).take(3).toList(),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: bgColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flight Training',
                style: GoogleFonts.inter(
                  color: textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              _buildTreeItem('Home', Icons.home_outlined, true, 0),
              _buildTreeItem('All Modules', Icons.folder_outlined, false, 0),
              _buildTreeItem('Pre-flight', null, false, 1),
              _buildTreeItem('Emergency', null, false, 1),
              _buildTreeItem('Navigation', null, false, 1),
              _buildTreeItem('Systems', null, false, 1),
              _buildTreeItem('Bookmarks', Icons.bookmark_border, false, 0),
              _buildTreeItem('Downloads', Icons.download_outlined, false, 0),
              const Spacer(),
              Container(
                height: 1,
                color: dividerColor,
              ),
              const SizedBox(height: 16),
              _buildTreeItem('Settings', Icons.settings_outlined, false, 0),
              _buildTreeItem('Help', Icons.help_outline, false, 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTreeItem(String label, IconData? icon, bool isActive, int indent) {
    return Padding(
      padding: EdgeInsets.only(left: indent * 20.0, bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? textPrimary.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: textPrimary, size: 18),
              const SizedBox(width: 12),
            ] else ...[
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: textSecondary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Text(
              label,
              style: GoogleFonts.inter(
                color: textPrimary,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: dividerColor),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Scaffold.of(context).openDrawer(),
            child: const Icon(Icons.menu, color: textPrimary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Training',
              style: GoogleFonts.inter(
                color: textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: dividerColor),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: textSecondary, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Search...',
                  style: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: GoogleFonts.inter(
            color: textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your Training Dashboard',
          style: GoogleFonts.inter(
            color: textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    final stats = MockData.traineeStats;
    return Row(
      children: [
        _buildStatPill('${stats.modulesCompleted} completed', sage),
        const SizedBox(width: 10),
        _buildStatPill('${stats.currentStreak} day streak', terracotta),
        const SizedBox(width: 10),
        _buildStatPill('${stats.hoursWatched}h watched', dustyBlue),
      ],
    );
  }

  Widget _buildStatPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        color: textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildContinueWatching() {
    final video = MockData.continueWatching.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: _hexToColor(video.thumbnailColor).withOpacity(0.2),
            ),
            child: Center(
              child: Icon(
                Icons.play_circle_filled,
                color: _hexToColor(video.thumbnailColor),
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: video.progress,
                          backgroundColor: dividerColor,
                          valueColor: AlwaysStoppedAnimation(
                            _hexToColor(video.thumbnailColor),
                          ),
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${(video.progress * 100).toInt()}%',
                      style: GoogleFonts.inter(
                        color: textSecondary,
                        fontSize: 11,
                      ),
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

  Widget _buildExpandableModule(
    String title,
    String key,
    Color color,
    List<TrainingVideo> videos,
  ) {
    final isExpanded = _expandedSections[key] ?? false;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () {
              setState(() {
                _expandedSections[key] = !isExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.inter(
                        color: textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${videos.length} videos',
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Expanded content
          if (isExpanded)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: dividerColor)),
              ),
              child: Column(
                children: videos.map((video) => _buildVideoItem(video, color)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoItem(TrainingVideo video, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: dividerColor.withOpacity(0.5))),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: video.isCompleted
                  ? sage
                  : video.isLocked
                      ? dividerColor
                      : accentColor.withOpacity(0.2),
            ),
            child: Icon(
              video.isCompleted
                  ? Icons.check
                  : video.isLocked
                      ? Icons.lock
                      : Icons.play_arrow,
              color: video.isCompleted || video.isLocked
                  ? Colors.white
                  : accentColor,
              size: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              video.title,
              style: GoogleFonts.inter(
                color: video.isLocked ? textSecondary : textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            video.duration,
            style: GoogleFonts.inter(
              color: textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Color _hexToColor(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }
}
