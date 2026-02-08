import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/auth/auth_state.dart';
import '../../../services/auth_service.dart';
import '../../../services/stats_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _downloadOverWifiOnly = true;
  bool _isLoading = true;
  ApiUser? _user;
  UserProgressStats? _stats;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final results = await Future.wait([
        AuthService.getCurrentUser(),
        StatsService.getMyProgressStats(),
      ]);
      
      if (mounted) {
        setState(() {
          _user = results[0] as ApiUser?;
          _stats = results[1] as UserProgressStats;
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
            : RefreshIndicator(
                onRefresh: _loadData,
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      // Header with logo and theme toggle
                      _buildTopBar(isDark),
                      const SizedBox(height: 10),
                      // Profile Header
                      _buildProfileHeader(isDark),
                      const SizedBox(height: 32),
                      // Stats Row
                      _buildStatsRow(isDark),
                      const SizedBox(height: 32),
                      // Settings Sections
                      _buildSettingsSection(isDark),
                      const SizedBox(height: 32),
                      // Logout Button
                      // Switch to Admin View (for demo)
                      _buildSwitchToAdminButton(isDark),
                      const SizedBox(height: 16),
                      _buildLogoutButton(isDark),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
            'Profile',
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

  Widget _buildProfileHeader(bool isDark) {
    final initials = _user?.initials ?? 'U';
    final fullName = _user?.fullName ?? 'User';
    final rank = _user?.rank ?? 'Pilot';
    final airline = _user?.airline ?? '';
    final email = _user?.email ?? '';
    
    return Column(
      children: [
        // Avatar
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: isDark ? AppTheme.goldGradient : AppTheme.lightGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                    .withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              initials,
              style: GoogleFonts.inter(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: isDark ? AppTheme.darkBackground : Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Name
        Text(
          fullName,
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 4),
        // Rank & Airline
        if (rank.isNotEmpty || airline.isNotEmpty)
          Text(
            [rank, airline].where((s) => s.isNotEmpty).join(' • '),
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        const SizedBox(height: 4),
        // Email
        Text(
          email,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
          ),
        ),
        const SizedBox(height: 16),
        // Edit Profile Button
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Edit Profile'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(bool isDark) {
    final completed = _stats?.completedCount ?? 0;
    final watchTime = _stats?.watchTimeFormatted ?? '0m';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Row(
          children: [
            _buildStatItem(completed.toString(), 'Completed', isDark),
            _buildVerticalDivider(isDark),
            _buildStatItem(watchTime, 'Watch Time', isDark),
            _buildVerticalDivider(isDark),
            _buildStatItem('0', 'Certificates', isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, bool isDark) {
    return Expanded(
      child: Column(
        children: [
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

  Widget _buildVerticalDivider(bool isDark) {
    return Container(
      width: 1,
      height: 40,
      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
    );
  }

  Widget _buildSettingsSection(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Preferences
          _buildSectionTitle('Preferences', isDark),
          const SizedBox(height: 12),
          _buildSettingsCard([
            _buildSwitchTile(
              icon: Icons.dark_mode_outlined,
              title: 'Dark Mode',
              subtitle: 'Use dark theme',
              value: themeProvider.isDark,
              onChanged: (value) {
                themeProvider.toggleTheme();
              },
              isDark: isDark,
            ),
            _buildDivider(isDark),
            _buildSwitchTile(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Receive push notifications',
              value: _notificationsEnabled,
              onChanged: (value) => setState(() => _notificationsEnabled = value),
              isDark: isDark,
            ),
            _buildDivider(isDark),
            _buildSwitchTile(
              icon: Icons.wifi_outlined,
              title: 'Download over Wi-Fi only',
              subtitle: 'Save mobile data',
              value: _downloadOverWifiOnly,
              onChanged: (value) => setState(() => _downloadOverWifiOnly = value),
              isDark: isDark,
            ),
          ], isDark),
          
          const SizedBox(height: 24),
          
          // Account
          _buildSectionTitle('Account', isDark),
          const SizedBox(height: 12),
          _buildSettingsCard([
            _buildNavigationTile(
              icon: Icons.download_outlined,
              title: 'Downloads',
              subtitle: 'Downloaded videos',
              onTap: () {},
              isDark: isDark,
            ),
            _buildDivider(isDark),
            _buildNavigationTile(
              icon: Icons.bookmark_outline,
              title: 'Bookmarks',
              subtitle: 'Saved sessions',
              onTap: () {},
              isDark: isDark,
            ),
            _buildDivider(isDark),
            _buildNavigationTile(
              icon: Icons.history,
              title: 'Watch History',
              subtitle: 'Your viewing activity',
              onTap: () {},
              isDark: isDark,
            ),
          ], isDark),
          
          const SizedBox(height: 24),
          
          // Support
          _buildSectionTitle('Support', isDark),
          const SizedBox(height: 12),
          _buildSettingsCard([
            _buildNavigationTile(
              icon: Icons.help_outline,
              title: 'Help Center',
              onTap: () {},
              isDark: isDark,
            ),
            _buildDivider(isDark),
            _buildNavigationTile(
              icon: Icons.feedback_outlined,
              title: 'Send Feedback',
              onTap: () {},
              isDark: isDark,
            ),
            _buildDivider(isDark),
            _buildNavigationTile(
              icon: Icons.info_outline,
              title: 'About',
              subtitle: 'Version 1.0.0',
              onTap: () {},
              isDark: isDark,
            ),
          ], isDark),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 56,
      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.lightTextPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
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
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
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
            Icon(
              Icons.chevron_right,
              color: isDark ? AppTheme.darkTextTertiary : AppTheme.lightTextTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchToAdminButton(bool isDark) {
    // Only show if user is an instructor
    if (_user == null || !_user!.isInstructor) {
      return const SizedBox.shrink();
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            authState.loginAsInstructor();
            Navigator.of(context).pushReplacementNamed('/admin');
          },
          icon: Icon(
            Icons.flight_takeoff,
            color: isDark ? AppTheme.darkBackground : Colors.white,
          ),
          label: Text(
            'Switch to Instructor View',
            style: GoogleFonts.inter(
              color: isDark ? AppTheme.darkBackground : Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () {
            // Show logout confirmation
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Log Out'),
                content: const Text('Are you sure you want to log out?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await AuthService.logout();
                      authState.logout();
                      if (mounted) {
                        Navigator.of(context).pushReplacementNamed('/login');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.error,
                    ),
                    child: const Text('Log Out'),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.logout, color: AppTheme.error),
          label: Text(
            'Log Out',
            style: GoogleFonts.inter(
              color: AppTheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: AppTheme.error),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }
}
