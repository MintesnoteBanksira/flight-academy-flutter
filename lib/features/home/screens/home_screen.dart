import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../data/models/video_model.dart';
import '../../../services/video_service.dart';
import '../../../services/api_converters.dart';
import '../../../services/auth_service.dart';
import '../../../services/stats_service.dart';
import '../../shell/main_shell.dart';
import '../widgets/featured_video_card.dart';
import '../widgets/video_card.dart';
import '../widgets/category_chip.dart';
import '../../videos/screens/video_detail_screen.dart';
import '../../notifications/screens/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;
  bool _isLoading = true;
  List<ApiVideo> _featuredVideos = [];
  List<ApiVideo> _recentVideos = [];
  List<ApiCategory> _categories = [];
  String? _userName;
  String _selectedCategoryId = ''; // Empty means "All"
  UserProgressStats? _progressStats;

  /// Get filtered videos based on selected category
  List<ApiVideo> get _filteredRecentVideos {
    if (_selectedCategoryId.isEmpty) return _recentVideos;
    return _recentVideos.where((v) => 
      v.categoryId?.toString() == _selectedCategoryId
    ).toList();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Fetch data from API
      final results = await Future.wait([
        VideoService.getFeaturedVideos(limit: 5),
        VideoService.getVideos(limit: 10),
        VideoService.getCategories(),
        AuthService.getCurrentUser(),
        StatsService.getMyProgressStats(),
      ]);
      
      if (mounted) {
        setState(() {
          _featuredVideos = results[0] as List<ApiVideo>;
          _recentVideos = results[1] as List<ApiVideo>;
          _categories = results[2] as List<ApiCategory>;
          final user = results[3] as ApiUser?;
          _userName = user?.firstName;
          _progressStats = results[4] as UserProgressStats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onScroll() {
    if (_scrollController.offset > 50 && !_isScrolled) {
      setState(() => _isScrolled = true);
    } else if (_scrollController.offset <= 50 && _isScrolled) {
      setState(() => _isScrolled = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0A0A0A), Color(0xFF141414)],
                )
              : null,
          color: isDark ? null : AppTheme.lightBackground,
        ),
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading training content...',
                      style: TextStyle(
                        color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadData,
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // App Bar
                    _buildAppBar(isDark),
                    // Content
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          // Welcome Section
                          _buildWelcomeSection(isDark),
                          const SizedBox(height: 24),
                          // Featured Video
                          _buildFeaturedSection(isDark),
                          const SizedBox(height: 32),
                          // Continue Watching
                          _buildContinueWatching(isDark),
                          const SizedBox(height: 32),
                          // Categories
                          _buildCategoriesSection(isDark),
                          const SizedBox(height: 32),
                          // Recent Videos
                          _buildRecentVideos(isDark),
                          const SizedBox(height: 100), // Bottom padding for nav bar
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildAppBar(bool isDark) {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: _isScrolled
          ? (isDark ? AppTheme.darkSurface : AppTheme.lightSurface)
              .withValues(alpha: 0.95)
          : Colors.transparent,
      elevation: 0,
      toolbarHeight: 70,
      leadingWidth: 0,
      leading: const SizedBox.shrink(),
      title: Row(
        children: [
          // Logo (Home Button)
          GestureDetector(
            onTap: () => navigateToHome(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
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
                const SizedBox(width: 12),
                Text(
                  'Flight Academy',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Theme Toggle Button
        IconButton(
          onPressed: () => themeProvider.toggleTheme(),
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
          ),
          tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
        ),
        // Notifications
        Stack(
          children: [
            IconButton(
              onPressed: () {
                // Navigate to notifications screen
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
              icon: Icon(
                Icons.notifications_outlined,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        // Profile
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () {
              // Navigate to profile tab
              mainShellKey.currentState?.switchToTab(4);
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkAccent.withValues(alpha: 0.2)
                    : AppTheme.lightAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  _userName != null && _userName!.isNotEmpty 
                      ? _userName![0].toUpperCase() 
                      : 'P',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(bool isDark) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _userName ?? 'Pilot',
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color:
                  isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          // Progress Summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkSurfaceVariant
                  : AppTheme.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
            child: Row(
              children: [
                _buildStatItem(
                  '${_progressStats?.completedCount ?? 0}',
                  'Completed',
                  Icons.check_circle_outline,
                  AppTheme.success,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildStatItem(
                  '${_progressStats?.inProgressCount ?? 0}',
                  'In Progress',
                  Icons.play_circle_outline,
                  isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildStatItem(
                  _progressStats?.watchTimeFormatted ?? '0m',
                  'Watch Time',
                  Icons.schedule,
                  AppTheme.info,
                  isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String value, String label, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: isDark
                      ? AppTheme.darkTextTertiary
                      : AppTheme.lightTextTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      width: 1,
      height: 32,
      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
    );
  }

  Widget _buildFeaturedSection(bool isDark) {
    if (_featuredVideos.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final featured = _featuredVideos.first;
    // Convert ApiVideo to Video for the widget
    final video = apiVideoToVideo(featured);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Featured Session',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FeaturedVideoCard(
            video: video,
            onTap: () => _navigateToVideo(video),
          ),
        ),
      ],
    );
  }

  Widget _buildContinueWatching(bool isDark) {
    // Continue watching requires progress tracking from API
    // For now, show featured videos as "continue watching" placeholder
    if (_featuredVideos.length < 2) return const SizedBox.shrink();

    // Use the rest of the featured videos (skip first which is shown above)
    final inProgress = _featuredVideos.skip(1).take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Continue Watching',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: inProgress.length,
            itemBuilder: (context, index) {
              final apiVideo = inProgress[index];
              final video = apiVideoToVideo(apiVideo);
              return Padding(
                padding: EdgeInsets.only(right: index < inProgress.length - 1 ? 16 : 0),
                child: VideoCard(
                  video: video,
                  progress: 0.3 + (index * 0.2), // Mock progress for demo
                  width: 280,
                  onTap: () => _navigateToVideo(video),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesSection(bool isDark) {
    if (_categories.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Browse by Category',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length + 1, // +1 for "All" chip
            itemBuilder: (context, index) {
              // First item is "All"
              if (index == 0) {
                final isSelected = _selectedCategoryId.isEmpty;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategoryId = ''),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                            : isDark
                                ? AppTheme.darkSurfaceVariant
                                : AppTheme.lightSurfaceVariant,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder,
                        ),
                      ),
                      child: Text(
                        'All',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? (isDark ? AppTheme.darkBackground : Colors.white)
                              : isDark
                                  ? AppTheme.darkTextPrimary
                                  : AppTheme.lightTextPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }
              
              final apiCategory = _categories[index - 1];
              // Convert ApiCategory to Category for the widget
              final category = apiCategoryToCategory(apiCategory);
              final isSelected = _selectedCategoryId == category.id;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CategoryChip(
                  category: category,
                  isSelected: isSelected,
                  onTap: () {
                    // Filter videos within Home screen
                    setState(() => _selectedCategoryId = category.id);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentVideos(bool isDark) {
    final videosToShow = _filteredRecentVideos;
    
    if (_recentVideos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedCategoryId.isEmpty 
                    ? 'Recently Added' 
                    : '${_categories.firstWhere((c) => c.id.toString() == _selectedCategoryId, orElse: () => _categories.first).name} Videos',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextButton(
                onPressed: () => mainShellKey.currentState?.switchToTab(1),
                child: Text(
                  'See All',
                  style: TextStyle(
                    color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (videosToShow.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Center(
              child: Text(
                'No videos in this category yet',
                style: GoogleFonts.inter(
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: videosToShow.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final apiVideo = videosToShow[index];
            // Convert ApiVideo to Video for the widget
            final video = apiVideoToVideo(apiVideo);
            return VideoCard(
              video: video,
              isHorizontal: true,
              onTap: () => _navigateToVideo(video),
            );
          },
        ),
      ],
    );
  }

  void _navigateToVideo(Video video) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoDetailScreen(video: video),
      ),
    );
  }
}
