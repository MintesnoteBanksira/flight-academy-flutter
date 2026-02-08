import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Concept 11: Dribbble Clone
/// Exact replication of Dribbble's website aesthetic:
/// - Pink/coral accent (#EA4C89)
/// - Clean white background
/// - Rounded shot cards with hover effects
/// - Grid layout with consistent spacing
/// - Simple navigation with search
/// - Designer avatars and like counts

class Concept11Dribbble extends StatefulWidget {
  const Concept11Dribbble({super.key});

  @override
  State<Concept11Dribbble> createState() => _Concept11DribbbleState();
}

class _Concept11DribbbleState extends State<Concept11Dribbble> {
  final Color dribbblePink = const Color(0xFFEA4C89);
  final Color dribbbleGray = const Color(0xFF6E6D7A);
  final Color dribbbleLightGray = const Color(0xFFF3F3F4);
  final Color dribbbleTextDark = const Color(0xFF0D0C22);
  
  String selectedFilter = 'All Sessions';
  final List<String> filters = ['All Sessions', 'Pre-flight', 'Emergency', 'Navigation', 'Systems', 'Approaches', 'Weather', 'CRM', 'Type Rating'];
  
  int hoveredIndex = -1;

  final List<Map<String, dynamic>> shots = [
    {
      'title': 'Pre-Flight Checklist',
      'instructor': 'Capt. Williams',
      'avatar': 'CW',
      'likes': 284,
      'views': 12400,
      'color': Color(0xFF1A1A2E),
    },
    {
      'title': 'Cockpit Familiarization',
      'instructor': 'Capt. Anderson',
      'avatar': 'CA',
      'likes': 456,
      'views': 18900,
      'color': Color(0xFF16213E),
    },
    {
      'title': 'Weather Radar Reading',
      'instructor': 'FO Martinez',
      'avatar': 'FM',
      'likes': 189,
      'views': 8700,
      'color': Color(0xFF0F3460),
    },
    {
      'title': 'ILS Approach Procedures',
      'instructor': 'Capt. Thompson',
      'avatar': 'CT',
      'likes': 723,
      'views': 31200,
      'color': Color(0xFFE94560),
    },
    {
      'title': 'FMS Navigation',
      'instructor': 'Capt. Roberts',
      'avatar': 'CR',
      'likes': 312,
      'views': 14500,
      'color': Color(0xFF533483),
    },
    {
      'title': 'Altitude Management',
      'instructor': 'FO Chen',
      'avatar': 'FC',
      'likes': 567,
      'views': 22800,
      'color': Color(0xFF2C3E50),
    },
    {
      'title': 'Engine Fire Procedures',
      'instructor': 'Capt. Johnson',
      'avatar': 'CJ',
      'likes': 198,
      'views': 9400,
      'color': Color(0xFFC0392B),
    },
    {
      'title': 'Fuel Planning & Mgmt',
      'instructor': 'Capt. Davis',
      'avatar': 'CD',
      'likes': 445,
      'views': 19300,
      'color': Color(0xFF27AE60),
    },
    {
      'title': 'Full Flight Simulator',
      'instructor': 'Capt. Miller',
      'avatar': 'CM',
      'likes': 892,
      'views': 45600,
      'color': Color(0xFF2980B9),
    },
    {
      'title': 'Autopilot Operations',
      'instructor': 'FO Garcia',
      'avatar': 'FG',
      'likes': 334,
      'views': 15800,
      'color': Color(0xFF8E44AD),
    },
    {
      'title': 'ATC Communications',
      'instructor': 'Capt. Wilson',
      'avatar': 'CW',
      'likes': 267,
      'views': 11200,
      'color': Color(0xFF1ABC9C),
    },
    {
      'title': 'Landing Gear Emergencies',
      'instructor': 'Capt. Brown',
      'avatar': 'CB',
      'likes': 178,
      'views': 7800,
      'color': Color(0xFFD35400),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Dribbble Header
          _buildHeader(),
          
          // Filter Tags
          _buildFilterTags(),
          
          // Shots Grid
          Expanded(
            child: _buildShotsGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: dribbbleLightGray, width: 1),
        ),
      ),
      child: Column(
        children: [
          // Top Nav
          Row(
            children: [
              // Dribbble Logo (pink ball)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: dribbblePink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sports_basketball,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 24),
              
              // Nav Links
              _buildNavLink('Training', isActive: true),
              _buildNavLink('Instructors'),
              _buildNavLink('Curriculum'),
              _buildNavLink('Resources'),
              
              const Spacer(),
              
              // Search
              Container(
                width: 200,
                height: 40,
                decoration: BoxDecoration(
                  color: dribbbleLightGray,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(Icons.search, color: dribbbleGray, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Search...',
                      style: GoogleFonts.inter(
                        color: dribbbleGray,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              
              // Sign In
              TextButton(
                onPressed: () {},
                child: Text(
                  'Log in',
                  style: GoogleFonts.inter(
                    color: dribbbleTextDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              
              // Sign Up Button
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: dribbbleTextDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Sign up',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Hero Section
          Text(
            'Master your aircraft with',
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w400,
              color: dribbbleTextDark,
            ),
          ),
          Text(
            'expert flight training',
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w400,
              color: dribbbleTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Professional simulator sessions and procedures from experienced captains and flight instructors',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: dribbbleGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavLink(String text, {bool isActive = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          color: isActive ? dribbbleTextDark : dribbbleGray,
        ),
      ),
    );
  }

  Widget _buildFilterTags() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter == selectedFilter;
          
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = filter),
            child: Container(
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? dribbbleLightGray : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.transparent : dribbbleLightGray,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                filter,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? dribbbleTextDark : dribbbleGray,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShotsGrid() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: 1.33,
        ),
        itemCount: shots.length,
        itemBuilder: (context, index) {
          return _buildShotCard(index);
        },
      ),
    );
  }

  Widget _buildShotCard(int index) {
    final shot = shots[index];
    final isHovered = hoveredIndex == index;
    
    return MouseRegion(
      onEnter: (_) => setState(() => hoveredIndex = index),
      onExit: (_) => setState(() => hoveredIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, isHovered ? -4.0 : 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shot Image
            Expanded(
              child: Stack(
                children: [
                  // Main Image Container
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: shot['color'] as Color,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: isHovered
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ]
                          : [],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          // Simulated design content
                          Center(
                            child: Icon(
                              Icons.flight,
                              color: Colors.white.withValues(alpha: 0.3),
                              size: 48,
                            ),
                          ),
                          
                          // Overlay on hover
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: isHovered ? 1.0 : 0.0,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.6),
                                  ],
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _buildActionButton(Icons.bookmark_border),
                                      const SizedBox(width: 8),
                                      _buildActionButton(Icons.favorite_border, isPink: true),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Instructor Info Row
            Row(
              children: [
                // Avatar
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: dribbblePink.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      shot['avatar'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: dribbblePink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                // Instructor Name
                Expanded(
                  child: Text(
                    shot['instructor'] as String,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: dribbbleTextDark,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                
                // Likes
                Icon(
                  Icons.favorite,
                  size: 14,
                  color: dribbbleGray.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 4),
                Text(
                  '${shot['likes']}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: dribbbleGray,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Views
                Icon(
                  Icons.visibility,
                  size: 14,
                  color: dribbbleGray.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 4),
                Text(
                  _formatViews(shot['views'] as int),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: dribbbleGray,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, {bool isPink = false}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 18,
        color: isPink ? dribbblePink : dribbbleTextDark,
      ),
    );
  }

  String _formatViews(int views) {
    if (views >= 1000) {
      return '${(views / 1000).toStringAsFixed(1)}k';
    }
    return views.toString();
  }
}
