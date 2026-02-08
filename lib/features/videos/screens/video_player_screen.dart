import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../data/models/video_model.dart';

class VideoPlayerScreen extends StatefulWidget {
  final Video video;

  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  bool _isBuffering = false;
  String? _errorMessage;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  double _bufferProgress = 0.0;
  String _loadingMessage = 'Connecting...';
  Timer? _bufferCheckTimer;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      final videoUrl = widget.video.videoUrl;
      
      if (videoUrl.isEmpty) {
        setState(() {
          _errorMessage = 'No video URL available';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _loadingMessage = 'Connecting to server...';
        _bufferProgress = 0.1;
      });

      // Dispose previous controller if retrying
      await _videoPlayerController?.dispose();
      
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
        httpHeaders: {
          'Connection': 'keep-alive',
        },
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: false,
          allowBackgroundPlayback: false,
        ),
      );

      setState(() {
        _loadingMessage = 'Loading video...';
        _bufferProgress = 0.3;
      });

      // Add listener for buffering state
      _videoPlayerController!.addListener(_onVideoPlayerUpdate);

      await _videoPlayerController!.initialize().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Video loading timed out. Please check your internet connection.');
        },
      );

      setState(() {
        _loadingMessage = 'Preparing player...';
        _bufferProgress = 0.7;
      });

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        // Optimized for slow internet
        autoInitialize: true,
        showOptions: true,
        allowPlaybackSpeedChanging: true,
        playbackSpeeds: const [0.5, 0.75, 1.0, 1.25, 1.5],
        // Better buffering indicator
        placeholder: _buildBufferingWidget(),
        // Custom controls with better visibility
        materialProgressColors: ChewieProgressColors(
          playedColor: AppTheme.darkAccent,
          handleColor: AppTheme.darkAccent,
          backgroundColor: Colors.white24,
          bufferedColor: AppTheme.darkAccent.withOpacity(0.5),
        ),
        errorBuilder: (context, errorMessage) {
          return _buildErrorWidget(errorMessage);
        },
      );

      setState(() {
        _bufferProgress = 1.0;
        _isLoading = false;
        _retryCount = 0;
      });

      // Start buffer monitoring
      _startBufferMonitoring();

    } on TimeoutException catch (e) {
      _handleError(e.message ?? 'Connection timed out');
    } catch (e) {
      _handleError('Failed to load video: $e');
    }
  }

  void _onVideoPlayerUpdate() {
    if (!mounted) return;
    
    final controller = _videoPlayerController;
    if (controller == null) return;

    final isBuffering = controller.value.isBuffering;
    if (isBuffering != _isBuffering) {
      setState(() {
        _isBuffering = isBuffering;
      });
    }
  }

  void _startBufferMonitoring() {
    _bufferCheckTimer?.cancel();
    _bufferCheckTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _videoPlayerController == null) {
        timer.cancel();
        return;
      }
      // Update buffer progress display if needed
      setState(() {});
    });
  }

  void _handleError(String message) {
    if (_retryCount < _maxRetries) {
      setState(() {
        _retryCount++;
        _loadingMessage = 'Retrying... (${_retryCount}/$_maxRetries)';
        _bufferProgress = 0.0;
      });
      // Exponential backoff: wait longer between retries
      Future.delayed(Duration(seconds: _retryCount * 2), () {
        if (mounted) {
          _initializePlayer();
        }
      });
    } else {
      setState(() {
        _errorMessage = message;
        _isLoading = false;
      });
    }
  }

  Widget _buildBufferingWidget() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated buffering indicator
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppTheme.darkAccent.withOpacity(0.3),
                  ),
                ),
                const Icon(
                  Icons.play_arrow_rounded,
                  color: AppTheme.darkAccent,
                  size: 32,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Buffering...',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Slow connection detected',
              style: GoogleFonts.inter(
                color: Colors.white38,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Colors.red,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Video Playback Error',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tip: Try connecting to a stronger WiFi network',
              style: GoogleFonts.inter(
                color: AppTheme.darkAccent,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Go Back'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white30),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                      _retryCount = 0;
                    });
                    _initializePlayer();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkAccent,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _bufferCheckTimer?.cancel();
    _videoPlayerController?.removeListener(_onVideoPlayerUpdate);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Row(
          children: [
            GestureDetector(
              onTap: () => navigateToHome(context),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.flight,
                  size: 16,
                  color: AppTheme.darkBackground,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.video.title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => themeProvider.toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: AppTheme.darkAccent,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Video Player
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _buildVideoPlayer(),
          ),
          
          // Video Info
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.video.title,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.darkAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.video.categoryName,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppTheme.darkAccent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'By ${widget.video.instructorName}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.video.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Video URL (for debugging)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Video Source',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.video.videoUrl,
                          style: GoogleFonts.sourceCodePro(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_isLoading) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated loading indicator with progress
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: _bufferProgress > 0 ? _bufferProgress : null,
                        strokeWidth: 4,
                        color: AppTheme.darkAccent,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    Icon(
                      Icons.flight,
                      color: AppTheme.darkAccent.withOpacity(0.7),
                      size: 32,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  _loadingMessage,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                if (_retryCount > 0)
                  Text(
                    'Attempt $_retryCount of $_maxRetries',
                    style: GoogleFonts.inter(
                      color: Colors.orange,
                      fontSize: 12,
                    ),
                  ),
                const SizedBox(height: 16),
                // Network tips
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tips_and_updates_outlined,
                        color: AppTheme.darkAccent.withOpacity(0.7),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'WiFi recommended for best experience',
                        style: GoogleFonts.inter(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        color: Colors.black,
        child: _buildErrorWidget(_errorMessage!),
      );
    }

    if (_chewieController != null) {
      return Stack(
        children: [
          Chewie(controller: _chewieController!),
          // Buffering overlay
          if (_isBuffering)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppTheme.darkAccent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Buffering...',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Container(
      color: Colors.black,
      child: const Center(
        child: Text(
          'No video available',
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
