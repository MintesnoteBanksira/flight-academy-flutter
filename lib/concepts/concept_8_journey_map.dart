import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';

/// Concept 8: Journey Map (inspired by Duolingo / skill tree games)
/// - Visual journey: a vertical path/road map with connected nodes
/// - Completed nodes glow teal, current pulses, locked ones are dimmed
/// - XP counter, daily streak, level badge at top
/// - Deep indigo (#1A1A2E), bright teal (#00D9FF), warm orange (#FF8C42)
/// - Gamified progression, you can SEE your advancement

class Concept8JourneyMap extends StatefulWidget {
  const Concept8JourneyMap({super.key});

  @override
  State<Concept8JourneyMap> createState() => _Concept8JourneyMapState();
}

class _Concept8JourneyMapState extends State<Concept8JourneyMap>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  static const Color bgColor = Color(0xFF1A1A2E);
  static const Color cardColor = Color(0xFF252541);
  static const Color teal = Color(0xFF00D9FF);
  static const Color orange = Color(0xFFFF8C42);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8B8DA3);
  static const Color lockedColor = Color(0xFF3D3D5C);

  int _selectedWorld = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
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
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60), // Space for showcase top bar
            _buildStatsHeader(),
            const SizedBox(height: 16),
            _buildWorldSelector(),
            const SizedBox(height: 8),
            Expanded(
              child: _buildJourneyPath(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    final stats = MockData.traineeStats;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [teal, Color(0xFF0099CC)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: teal.withOpacity(0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.military_tech, color: textPrimary, size: 18),
                const SizedBox(width: 6),
                Text(
                  'Level ${stats.level}',
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Streak
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: orange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.local_fire_department, color: orange, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${stats.currentStreak}',
                  style: GoogleFonts.inter(
                    color: orange,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // XP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${stats.xp} XP',
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorldSelector() {
    final worlds = ['Basic Training', 'Advanced', 'Emergency'];
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: worlds.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedWorld == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedWorld = index),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? teal.withOpacity(0.15) : cardColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? teal : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Text(
                worlds[index],
                style: GoogleFonts.inter(
                  color: isSelected ? teal : textSecondary,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJourneyPath() {
    final videos = MockData.journeyVideos;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        children: List.generate(videos.length, (index) {
          final video = videos[index];
          final isLast = index == videos.length - 1;
          final isCurrent = !video.isCompleted && !video.isLocked && video.progress > 0;
          final isNext = !video.isCompleted && !video.isLocked && video.progress == 0 &&
              (index == 0 || videos[index - 1].isCompleted);

          return _buildJourneyNode(
            video: video,
            index: index,
            isLast: isLast,
            isCurrent: isCurrent || isNext,
          );
        }),
      ),
    );
  }

  Widget _buildJourneyNode({
    required TrainingVideo video,
    required int index,
    required bool isLast,
    required bool isCurrent,
  }) {
    // Alternate left and right
    final isLeft = index.isEven;
    
    return Column(
      children: [
        Row(
          children: [
            if (!isLeft) const Spacer(),
            if (!isLeft) _buildNodeCard(video, isCurrent),
            if (!isLeft) const SizedBox(width: 16),
            _buildNodeCircle(video, isCurrent),
            if (isLeft) const SizedBox(width: 16),
            if (isLeft) _buildNodeCard(video, isCurrent),
            if (isLeft) const Spacer(),
          ],
        ),
        // Connector line
        if (!isLast) _buildConnectorLine(video.isCompleted, index),
      ],
    );
  }

  Widget _buildNodeCircle(TrainingVideo video, bool isCurrent) {
    Color circleColor;
    IconData icon;
    
    if (video.isCompleted) {
      circleColor = teal;
      icon = Icons.check;
    } else if (video.isLocked) {
      circleColor = lockedColor;
      icon = Icons.lock;
    } else {
      circleColor = isCurrent ? orange : teal;
      icon = Icons.play_arrow;
    }

    Widget circle = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: video.isLocked ? lockedColor : circleColor.withOpacity(0.15),
        border: Border.all(
          color: circleColor,
          width: video.isCompleted || isCurrent ? 3 : 2,
        ),
        boxShadow: video.isCompleted || isCurrent
            ? [
                BoxShadow(
                  color: circleColor.withOpacity(0.4),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      child: Icon(
        icon,
        color: video.isLocked ? textSecondary : circleColor,
        size: 24,
      ),
    );

    if (isCurrent) {
      return AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            width: 56 + _pulseController.value * 12,
            height: 56 + _pulseController.value * 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: orange.withOpacity(0.3 - _pulseController.value * 0.2),
                width: 2,
              ),
            ),
            child: Center(child: circle),
          );
        },
      );
    }

    return circle;
  }

  Widget _buildNodeCard(TrainingVideo video, bool isCurrent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: video.isLocked ? lockedColor.withOpacity(0.5) : cardColor,
          borderRadius: BorderRadius.circular(14),
          border: isCurrent
              ? Border.all(color: orange.withOpacity(0.5), width: 1.5)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              video.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: video.isLocked ? textSecondary : textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  video.duration,
                  style: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 11,
                  ),
                ),
                if (video.isCompleted) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: teal.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, color: teal, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '+50 XP',
                          style: GoogleFonts.inter(
                            color: teal,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (video.progress > 0 && !video.isCompleted) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: video.progress,
                  backgroundColor: lockedColor,
                  valueColor: const AlwaysStoppedAnimation(orange),
                  minHeight: 6,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConnectorLine(bool isCompleted, int index) {
    final isLeft = index.isEven;
    return SizedBox(
      height: 40,
      child: CustomPaint(
        size: const Size(double.infinity, 40),
        painter: _ConnectorPainter(
          isCompleted: isCompleted,
          isLeft: isLeft,
          completedColor: teal,
          pendingColor: lockedColor,
        ),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final bool isCompleted;
  final bool isLeft;
  final Color completedColor;
  final Color pendingColor;

  _ConnectorPainter({
    required this.isCompleted,
    required this.isLeft,
    required this.completedColor,
    required this.pendingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isCompleted ? completedColor.withOpacity(0.5) : pendingColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final centerX = size.width / 2;

    final path = Path();
    
    if (isLeft) {
      // Coming from left, going to right
      path.moveTo(centerX, 0);
      path.quadraticBezierTo(
        centerX,
        size.height / 2,
        centerX,
        size.height,
      );
    } else {
      // Coming from right, going to left
      path.moveTo(centerX, 0);
      path.quadraticBezierTo(
        centerX,
        size.height / 2,
        centerX,
        size.height,
      );
    }

    // Draw dashed line if not completed
    if (!isCompleted) {
      final dashPath = Path();
      const dashLength = 5.0;
      const dashSpace = 5.0;
      var distance = 0.0;
      for (final metric in path.computeMetrics()) {
        while (distance < metric.length) {
          dashPath.addPath(
            metric.extractPath(distance, distance + dashLength),
            Offset.zero,
          );
          distance += dashLength + dashSpace;
        }
      }
      canvas.drawPath(dashPath, paint);
    } else {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
