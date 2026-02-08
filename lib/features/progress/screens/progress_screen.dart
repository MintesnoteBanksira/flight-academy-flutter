import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../services/stats_service.dart';
import '../../../services/video_service.dart';
import '../../../services/api_converters.dart';
import '../../videos/screens/video_detail_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  UserProgressStats? _stats;
  List<VideoWithProgress> _inProgressVideos = [];
  List<CompletedVideo> _completedVideos = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final results = await Future.wait([
        StatsService.getMyProgressStats(),
        StatsService.getMyVideosInProgress(),
        StatsService.getMyCompletedVideos(),
      ]);
      
      if (mounted) {
        setState(() {
          _stats = results[0] as UserProgressStats;
          _inProgressVideos = results[1] as List<VideoWithProgress>;
          _completedVideos = results[2] as List<CompletedVideo>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(isDark),
                  // Stats Cards
                  _buildStatsCards(isDark),
                  // Tab Bar
                  _buildTabBar(isDark),
                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildInProgressTab(isDark),
                        _buildCompletedTab(isDark),
                        _buildCertificatesTab(isDark),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          // Logo (Home Button)
          GestureDetector(
            onTap: () => navigateToHome(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: isDark ? AppTheme.goldGradient : AppTheme.lightGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.flight,
                size: 22,
                color: isDark ? AppTheme.darkBackground : Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'My Progress',
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const Spacer(),
          // Theme Toggle Button
          IconButton(
            onPressed: () => themeProvider.toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Completed',
              '${_stats?.completedCount ?? 0}',
              Icons.check_circle,
              AppTheme.success,
              isDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'In Progress',
              '${_stats?.inProgressCount ?? 0}',
              Icons.play_circle,
              isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              isDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Watch Time',
              _stats?.watchTimeFormatted ?? '0m',
              Icons.schedule,
              AppTheme.info,
              isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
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
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurfaceVariant : AppTheme.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: isDark ? AppTheme.darkBackground : Colors.white,
        unselectedLabelColor:
            isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'In Progress'),
          Tab(text: 'Completed'),
          Tab(text: 'Certificates'),
        ],
      ),
    );
  }

  Widget _buildInProgressTab(bool isDark) {
    if (_inProgressVideos.isEmpty) {
      return _buildEmptyState(
        isDark,
        Icons.play_circle_outline,
        'No sessions in progress',
        'Start learning something new!',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _inProgressVideos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = _inProgressVideos[index];
          return _buildProgressCard(item, isDark);
        },
      ),
    );
  }

  Widget _buildCompletedTab(bool isDark) {
    if (_completedVideos.isEmpty) {
      return _buildEmptyState(
        isDark,
        Icons.check_circle_outline,
        'No completed sessions yet',
        'Keep learning to see your achievements!',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _completedVideos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = _completedVideos[index];
          return _buildCompletedCard(item, isDark);
        },
      ),
    );
  }

  Widget _buildCertificatesTab(bool isDark) {
    return _buildEmptyState(
      isDark,
      Icons.workspace_premium_outlined,
      'No certificates yet',
      'Complete training courses to earn certificates',
    );
  }

  Widget _buildEmptyState(
    bool isDark,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(VideoWithProgress item, bool isDark) {
    return GestureDetector(
      onTap: () async {
        // Fetch full video details and navigate
        final video = await VideoService.getVideo(item.videoId);
        if (video != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => VideoDetailScreen(video: apiVideoToVideo(video)),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Thumbnail
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                  ),
                  child: SizedBox(
                    width: 120,
                    height: 90,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        item.thumbnailUrl != null
                            ? Image.network(
                                item.thumbnailUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: isDark
                                      ? AppTheme.darkSurfaceVariant
                                      : AppTheme.lightSurfaceVariant,
                                  child: const Icon(Icons.flight, color: Colors.grey),
                                ),
                              )
                            : Container(
                                color: isDark
                                    ? AppTheme.darkSurfaceVariant
                                    : AppTheme.lightSurfaceVariant,
                                child: const Icon(Icons.flight, color: Colors.grey),
                              ),
                        Center(
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Info
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.inter(
                            fontSize: 14,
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
                          item.instructorName,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '${item.progressPercent.toInt()}%',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppTheme.darkAccent
                                    : AppTheme.lightAccent,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Continue',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.darkAccent
                                    : AppTheme.lightAccent,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward,
                              size: 14,
                              color: isDark
                                  ? AppTheme.darkAccent
                                  : AppTheme.lightAccent,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Progress Bar
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: LinearProgressIndicator(
                value: item.progressPercent / 100,
                minHeight: 4,
                backgroundColor: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                valueColor: AlwaysStoppedAnimation(
                  isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedCard(CompletedVideo item, bool isDark) {
    return GestureDetector(
      onTap: () async {
        // Fetch full video details and navigate
        final video = await VideoService.getVideo(item.videoId);
        if (video != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => VideoDetailScreen(video: apiVideoToVideo(video)),
            ),
          );
        }
      },
      child: Container(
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
            // Checkmark
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: AppTheme.success,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.completedAt != null
                        ? 'Completed ${_formatDate(DateTime.parse(item.completedAt!))}'
                        : 'Completed',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Rewatch Button
            TextButton(
              onPressed: () async {
                final video = await VideoService.getVideo(item.videoId);
                if (video != null && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VideoDetailScreen(video: apiVideoToVideo(video)),
                    ),
                  );
                }
              },
              child: const Text('Rewatch'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
