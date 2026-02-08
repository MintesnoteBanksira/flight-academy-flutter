import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/theme_provider.dart';
import '../utils/navigation_helper.dart';
import '../../data/mock/mock_data.dart';

/// Shared app bar widget used across all screens
/// Contains: Logo (home button), Search, Theme Toggle, Notifications, Profile
class SharedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final String? title;
  final List<Widget>? extraActions;
  final VoidCallback? onThemeChanged;

  const SharedAppBar({
    super.key,
    this.showBackButton = false,
    this.title,
    this.extraActions,
    this.onThemeChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Back Button (if needed)
            if (showBackButton) ...[
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                  size: 20,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: isDark
                      ? AppTheme.darkSurfaceVariant
                      : AppTheme.lightSurfaceVariant,
                  padding: const EdgeInsets.all(10),
                ),
              ),
              const SizedBox(width: 8),
            ],
            
            // Logo (Home Button)
            _buildLogoButton(context, isDark),
            
            // Title (if provided)
            if (title != null) ...[
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title!,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else
              const Spacer(),
            
            // Extra Actions (if provided)
            if (extraActions != null) ...extraActions!,
            
            // Search Button
            IconButton(
              onPressed: () {
                // Navigate to search
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Search coming soon')),
                );
              },
              icon: Icon(
                Icons.search,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            
            // Theme Toggle Button
            _buildThemeToggle(context, isDark),
            
            // Notifications
            Stack(
              children: [
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notifications coming soon')),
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
            
            // Profile Avatar
            const SizedBox(width: 4),
            _buildProfileAvatar(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoButton(BuildContext context, bool isDark) {
    return GestureDetector(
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
          if (!showBackButton) ...[
            const SizedBox(width: 12),
            Text(
              'Flight Academy',
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildThemeToggle(BuildContext context, bool isDark) {
    return IconButton(
      onPressed: () {
        themeProvider.toggleTheme();
        onThemeChanged?.call();
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return RotationTransition(
            turns: Tween(begin: 0.5, end: 1.0).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(isDark),
          color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
        ),
      ),
      tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
    );
  }

  Widget _buildProfileAvatar(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () {
        // Navigate to profile - would be handled by bottom nav in main shell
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
            MockData.currentUser.initials,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
            ),
          ),
        ),
      ),
    );
  }
}

/// Simpler version for secondary screens (with back button, no full logo text)
class SecondaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onThemeChanged;

  const SecondaryAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onThemeChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            // Back Button
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                size: 20,
              ),
            ),
            
            // Logo (Home Button)
            GestureDetector(
              onTap: () => navigateToHome(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: isDark ? AppTheme.goldGradient : AppTheme.lightGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.flight,
                  size: 18,
                  color: isDark ? AppTheme.darkBackground : Colors.white,
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Title
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            // Theme Toggle
            IconButton(
              onPressed: () {
                themeProvider.toggleTheme();
                onThemeChanged?.call();
              },
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              ),
            ),
            
            // Additional actions
            if (actions != null) ...actions!,
          ],
        ),
      ),
    );
  }
}
