import 'package:dio/dio.dart';
import 'api_service.dart';
import 'api_config.dart';
import 'storage_service.dart';
import 'notification_service.dart';

/// Authentication result model
class AuthResult {
  final bool success;
  final String? message;
  final Map<String, dynamic>? user;
  final String? token;

  AuthResult({
    required this.success,
    this.message,
    this.user,
    this.token,
  });
}

/// User model from API
class ApiUser {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String? rank;
  final String? airline;
  final String fullName;
  final String initials;
  final bool isActive;
  final bool isVerified;

  ApiUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.rank,
    this.airline,
    required this.fullName,
    required this.initials,
    required this.isActive,
    required this.isVerified,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['id'],
      email: json['email'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      role: json['role'],
      rank: json['rank'],
      airline: json['airline'],
      fullName: json['full_name'],
      initials: json['initials'],
      isActive: json['is_active'] ?? true,
      isVerified: json['is_verified'] ?? false,
    );
  }

  bool get isInstructor => role == 'instructor' || role == 'admin';
  bool get isStudent => role == 'student';
  bool get isAdmin => role == 'admin';
}

/// Authentication service
class AuthService {
  static final ApiService _api = ApiService();

  /// Sign up a new user
  static Future<AuthResult> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String role = 'student',
    String? rank,
    String? airline,
  }) async {
    try {
      final response = await _api.post(
        ApiConfig.authSignup,
        data: {
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          'role': role,
          if (rank != null) 'rank': rank,
          if (airline != null) 'airline': airline,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        final token = data['access_token'];
        final user = data['user'];

        // Save token and user data
        await StorageService.saveToken(token);
        await StorageService.saveUser(user);
        await StorageService.saveUserRole(user['role']);

        return AuthResult(
          success: true,
          token: token,
          user: user,
        );
      }

      return AuthResult(
        success: false,
        message: 'Sign up failed',
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        message: _getErrorMessage(e),
      );
    }
  }

  /// Log in an existing user
  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        ApiConfig.authLogin,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['access_token'];
        final user = data['user'];

        // Save token and user data
        await StorageService.saveToken(token);
        await StorageService.saveUser(user);
        await StorageService.saveUserRole(user['role']);

        // Register device for push notifications (after auth token is saved)
        await NotificationService.registerDeviceToken();

        return AuthResult(
          success: true,
          token: token,
          user: user,
        );
      }

      return AuthResult(
        success: false,
        message: 'Login failed',
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        message: _getErrorMessage(e),
      );
    }
  }

  /// Log out the current user
  static Future<void> logout() async {
    await StorageService.clearAll();
  }

  /// Get current user profile
  static Future<ApiUser?> getCurrentUser() async {
    try {
      final response = await _api.get(ApiConfig.userProfile);
      if (response.statusCode == 200) {
        return ApiUser.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    return await StorageService.hasToken();
  }

  /// Get saved user role
  static Future<String?> getUserRole() async {
    return await StorageService.getUserRole();
  }

  /// Get saved user data
  static Future<Map<String, dynamic>?> getSavedUser() async {
    return await StorageService.getUser();
  }

  /// Extract error message from DioException
  static String _getErrorMessage(DioException e) {
    if (e.response?.data != null && e.response?.data['detail'] != null) {
      final detail = e.response?.data['detail'];
      // Handle both string and list of validation errors
      if (detail is String) {
        return detail;
      } else if (detail is List && detail.isNotEmpty) {
        // FastAPI validation errors are returned as a list
        final firstError = detail[0];
        if (firstError is Map && firstError['msg'] != null) {
          return firstError['msg'].toString();
        }
        return firstError.toString();
      }
      return detail.toString();
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
