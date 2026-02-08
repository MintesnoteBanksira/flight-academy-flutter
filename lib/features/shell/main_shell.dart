import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../home/screens/home_screen.dart';
import '../videos/screens/browse_screen.dart';
import '../downloads/screens/downloads_screen.dart';
import '../progress/screens/progress_screen.dart';
import '../profile/screens/profile_screen.dart';

/// Global key to access MainShell state for navigation
final GlobalKey<MainShellState> mainShellKey = GlobalKey<MainShellState>();

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    BrowseScreen(key: browseScreenKey),
    const DownloadsScreen(),
    const ProgressScreen(),
    const ProfileScreen(),
  ];

  /// Navigate to home tab (index 0)
  void goToHome() {
    setState(() => _currentIndex = 0);
  }

  /// Switch to a specific tab by index
  void switchToTab(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() => _currentIndex = index);
    }
  }

  /// Switch to Browse tab with a specific category selected
  void goToBrowseWithCategory(String categoryId) {
    setState(() => _currentIndex = 1);
    // Set the category filter on the Browse screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      browseScreenKey.currentState?.setCategory(categoryId);
    });
  }

  /// Get current tab index
  int get currentIndex => _currentIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home, 'Home', isDark),
                _buildNavItem(1, Icons.explore_outlined, Icons.explore, 'Browse', isDark),
                _buildNavItem(2, Icons.download_outlined, Icons.download, 'Offline', isDark),
                _buildNavItem(3, Icons.trending_up_outlined, Icons.trending_up, 'Progress', isDark),
                _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile', isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
        : (isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary);

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 20 : 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                  .withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: color,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
