import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import 'admin_dashboard_screen.dart';
import 'upload_video_screen.dart';
import 'manage_videos_screen.dart';
import 'instructor_profile_screen.dart';

/// Global key to access AdminShell state for navigation
final GlobalKey<AdminShellState> adminShellKey = GlobalKey<AdminShellState>();

/// Admin Shell - Bottom navigation for instructors/admins
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => AdminShellState();
}

class AdminShellState extends State<AdminShell> {
  int _currentIndex = 0;

  /// Navigate to specific tab
  void goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  /// Navigate to dashboard (index 0)
  void goToDashboard() => goToTab(0);
  
  /// Navigate to upload (index 1)
  void goToUpload() => goToTab(1);
  
  /// Navigate to manage (index 2)
  void goToManage() => goToTab(2);
  
  /// Navigate to profile (index 3)
  void goToProfile() => goToTab(3);

  final List<Widget> _screens = const [
    AdminDashboardScreen(),
    UploadVideoScreen(),
    ManageVideosScreen(),
    InstructorProfileScreen(),
  ];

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
                _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Dashboard', isDark),
                _buildNavItem(1, Icons.cloud_upload_outlined, Icons.cloud_upload, 'Upload', isDark),
                _buildNavItem(2, Icons.video_library_outlined, Icons.video_library, 'Manage', isDark),
                _buildNavItem(3, Icons.person_outline, Icons.person, 'Profile', isDark),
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
