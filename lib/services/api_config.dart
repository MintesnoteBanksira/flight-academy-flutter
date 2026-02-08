/// API Configuration
class ApiConfig {
  // Base URL for the Flight Academy API
  static const String baseUrl = 'https://flight-academy-backend.onrender.com';
  
  // API version prefix
  static const String apiPrefix = '/api/v1';
  
  // Full API base URL
  static String get apiBaseUrl => '$baseUrl$apiPrefix';
  
  // Auth endpoints
  static const String authSignup = '/auth/signup';
  static const String authLogin = '/auth/login/json';
  static const String userProfile = '/users/me';
  static const String changePassword = '/users/me/change-password';
  
  // Video endpoints
  static const String videos = '/videos';
  static const String featuredVideos = '/videos/featured';
  static String videoDetail(int id) => '/videos/$id';
  static String videoProgress(int id) => '/videos/$id/progress';
  static const String myVideos = '/videos/instructor/my-videos';
  
  // Category endpoints
  static const String categories = '/categories';
  
  // Admin endpoints
  static const String adminSeed = '/admin/seed';
  static const String adminStats = '/admin/stats';
  
  // Stats endpoints
  static const String myProgressStats = '/stats/my-progress';
  static const String myVideosInProgress = '/stats/my-videos-in-progress';
  static const String myCompletedVideos = '/stats/my-completed-videos';
  static const String instructorStats = '/stats/instructor';
  static const String instructorRecentActivity = '/stats/instructor/recent-activity';
  static const String instructorTopStudents = '/stats/instructor/top-students';
  
  // Notification endpoints
  static const String registerDevice = '/notifications/register-device';
  static const String notificationPreferences = '/notifications/preferences';
  static const String notifications = '/notifications';
  static String markNotificationRead(int id) => '/notifications/$id/read';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
