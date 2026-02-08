import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';

/// Concept 7: Neon Command (inspired by gaming dashboards / Discord)
/// - True black (#000000) background with neon gradient accents
/// - Cards have thin 1px neon gradient borders with subtle outer glow
/// - Pulsing play buttons, neon underline navigation
/// - High-energy, cyberpunk, like a command center for elite training

class Concept7NeonCommand extends StatefulWidget {
  const Concept7NeonCommand({super.key});

  @override
  State<Concept7NeonCommand> createState() => _Concept7NeonCommandState();
}

class _Concept7NeonCommandState extends State<Concept7NeonCommand>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  static const Color bgColor = Color(0xFF000000);
  static const Color cardColor = Color(0xFF0A0A0A);
  static const Color neonCyan = Color(0xFF00F5FF);
  static const Color neonMagenta = Color(0xFFFF00FF);
  static const Color neonLime = Color(0xFFCCFF00);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF6B6B6B);

  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Subtle grid background
          Positioned.fill(
            child: CustomPaint(
              painter: _GridPainter(),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 60), // Space for showcase top bar
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        _buildFeaturedCard(),
                        const SizedBox(height: 32),
                        _buildSectionTitle('ACTIVE MISSIONS'),
                        const SizedBox(height: 16),
                        _buildMissionCards(),
                        const SizedBox(height: 32),
                        _buildSectionTitle('TRAINING QUEUE'),
                        const SizedBox(height: 16),
                        _buildTrainingQueue(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom nav
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: _buildNeonBottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(
                color: neonCyan.withOpacity(0.3),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.menu, color: neonCyan, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [neonCyan, neonMagenta],
              ).createShader(bounds),
              child: Text(
                'FLIGHT OPS',
                style: GoogleFonts.orbitron(
                  color: textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          _buildNeonIconButton(Icons.search),
          const SizedBox(width: 12),
          _buildNeonIconButton(Icons.notifications_outlined),
        ],
      ),
    );
  }

  Widget _buildNeonIconButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: neonCyan.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: neonCyan.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Icon(icon, color: neonCyan, size: 18),
    );
  }

  Widget _buildFeaturedCard() {
    final featured = MockData.featuredVideos.first;
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                neonCyan.withOpacity(0.1 + _pulseController.value * 0.05),
                neonMagenta.withOpacity(0.1 + _pulseController.value * 0.05),
              ],
            ),
            border: Border.all(
              width: 1,
              color: Color.lerp(neonCyan, neonMagenta, _pulseController.value)!
                  .withOpacity(0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: neonCyan.withOpacity(0.2 + _pulseController.value * 0.1),
                blurRadius: 20,
                spreadRadius: 0,
              ),
              BoxShadow(
                color: neonMagenta.withOpacity(0.1 + _pulseController.value * 0.05),
                blurRadius: 30,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [neonCyan, neonMagenta],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'PRIORITY',
                        style: GoogleFonts.orbitron(
                          color: bgColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      featured.duration,
                      style: GoogleFonts.inter(
                        color: textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Play button with glow
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          neonCyan.withOpacity(0.2),
                          neonMagenta.withOpacity(0.2),
                        ],
                      ),
                      border: Border.all(
                        color: Color.lerp(neonCyan, neonMagenta, _pulseController.value)!,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neonCyan.withOpacity(0.4 + _pulseController.value * 0.2),
                          blurRadius: 20 + _pulseController.value * 10,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: textPrimary,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  featured.title,
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  featured.subtitle,
                  style: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [neonCyan, neonMagenta],
            ),
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color: neonCyan.withOpacity(0.5),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.orbitron(
            color: textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildMissionCards() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: MockData.categories.length,
        itemBuilder: (context, index) {
          final category = MockData.categories[index];
          final colors = [neonCyan, neonMagenta, neonLime];
          final color = colors[index % colors.length];
          return _buildMissionCard(category, color);
        },
      ),
    );
  }

  Widget _buildMissionCard(TrainingCategory category, Color color) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(
              _getCategoryIcon(category.name),
              color: color,
              size: 18,
            ),
          ),
          const Spacer(),
          Text(
            category.name,
            style: GoogleFonts.inter(
              color: textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${category.videoCount} modules',
            style: GoogleFonts.inter(
              color: textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'pre-flight':
        return Icons.checklist;
      case 'emergency':
        return Icons.warning_amber;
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

  Widget _buildTrainingQueue() {
    return Column(
      children: MockData.continueWatching
          .map((video) => _buildQueueItem(video))
          .toList(),
    );
  }

  Widget _buildQueueItem(TrainingVideo video) {
    final color = _hexToColor(video.thumbnailColor);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              color: color,
              size: 24,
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
                    Text(
                      video.category,
                      style: GoogleFonts.inter(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: textSecondary,
                        borderRadius: BorderRadius.circular(2),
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
              ],
            ),
          ),
          if (video.progress > 0)
            SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                children: [
                  CircularProgressIndicator(
                    value: video.progress,
                    strokeWidth: 3,
                    backgroundColor: textSecondary.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                  Center(
                    child: Text(
                      '${(video.progress * 100).toInt()}%',
                      style: GoogleFonts.inter(
                        color: color,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNeonBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonCyan.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: neonCyan.withOpacity(0.1),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.dashboard_rounded, 'Command', 0),
          _buildNavItem(Icons.play_circle_outline, 'Training', 1),
          _buildNavItem(Icons.analytics_outlined, 'Stats', 2),
          _buildNavItem(Icons.person_outline, 'Profile', 3),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedNavIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? neonCyan : textSecondary,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isActive ? neonCyan : textSecondary,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          // Neon underline
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isActive ? 20 : 0,
            height: 2,
            decoration: BoxDecoration(
              color: neonCyan,
              borderRadius: BorderRadius.circular(1),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: neonCyan.withOpacity(0.8),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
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

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    const spacing = 40.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
