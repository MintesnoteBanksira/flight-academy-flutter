import 'package:flutter/material.dart';
import '../../features/shell/main_shell.dart';

/// Navigate to the home screen from anywhere in the app
/// This handles both:
/// 1. Popping all pushed routes (detail screens, player screens, etc.)
/// 2. Switching to the Home tab in the bottom navigation
void navigateToHome(BuildContext context) {
  // First, pop all routes until we reach the main shell
  Navigator.of(context).popUntil((route) => route.isFirst);
  
  // Then, switch to the Home tab (index 0) if we're in the MainShell
  if (mainShellKey.currentState != null) {
    mainShellKey.currentState!.goToHome();
  }
}
