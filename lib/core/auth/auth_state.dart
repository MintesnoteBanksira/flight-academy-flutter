import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/mock/mock_data.dart';

/// Simple auth state manager for handling user roles
class AuthState extends ChangeNotifier {
  static final AuthState _instance = AuthState._internal();
  
  factory AuthState() => _instance;
  
  AuthState._internal();

  User? _currentUser;
  
  User? get currentUser => _currentUser;
  
  bool get isLoggedIn => _currentUser != null;
  
  bool get isAdmin => _currentUser?.role == UserRole.admin || _currentUser?.role == UserRole.instructor;
  
  bool get isStudent => _currentUser?.role == UserRole.student;

  /// Login as student (for demo)
  void loginAsStudent() {
    _currentUser = MockData.currentUser;
    notifyListeners();
  }

  /// Login as instructor/admin (for demo)
  void loginAsInstructor() {
    _currentUser = MockData.instructorUser;
    notifyListeners();
  }

  /// Logout
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  /// Switch role (for demo purposes)
  void switchRole() {
    if (isAdmin) {
      loginAsStudent();
    } else {
      loginAsInstructor();
    }
  }
}

/// Global instance
final authState = AuthState();
