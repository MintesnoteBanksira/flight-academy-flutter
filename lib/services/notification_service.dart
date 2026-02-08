import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'api_config.dart';

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await NotificationService._showLocalNotification(message);
}

/// Service for handling push notifications
class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  
  static final ApiService _api = ApiService();
  
  /// Callback when notification is tapped
  static Function(String? videoId)? onNotificationTap;
  
  /// Initialize notification service
  static Future<void> initialize() async {
    // Initialize Firebase
    await Firebase.initializeApp();
    
    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    // Request permission
    await _requestPermission();
    
    // Initialize local notifications
    await _initializeLocalNotifications();
    
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    
    // Check if app was opened from notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
    
    // Get and register FCM token
    await _registerToken();
    
    // Listen for token refresh
    _messaging.onTokenRefresh.listen(_onTokenRefresh);
  }
  
  /// Request notification permission
  static Future<bool> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      announcement: false,
      carPlay: false,
      criticalAlert: false,
    );
    
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
           settings.authorizationStatus == AuthorizationStatus.provisional;
  }
  
  /// Initialize local notifications for foreground display
  static Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );
    
    // Create notification channel for Android
    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        'flight_academy_channel',
        'Flight Academy',
        description: 'Notifications for new training videos',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );
      
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }
  
  /// Handle notification response (tap)
  static void _onNotificationResponse(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final data = json.decode(response.payload!);
        final videoId = data['video_id']?.toString();
        if (videoId != null && onNotificationTap != null) {
          onNotificationTap!(videoId);
        }
      } catch (_) {}
    }
  }
  
  /// Get FCM token and register with backend
  static Future<String?> _registerToken() async {
    try {
      final token = await _messaging.getToken();
      // Don't auto-register here - wait for user to log in
      // Token will be registered when registerDeviceToken() is called after login
      debugPrint('FCM token obtained: ${token?.substring(0, 20)}...');
      return token;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }
  
  /// Register device token with backend (call after user logs in)
  static Future<void> registerDeviceToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _sendTokenToBackend(token);
      }
    } catch (e) {
      debugPrint('Error registering device token: $e');
    }
  }
  
  /// Handle token refresh
  static Future<void> _onTokenRefresh(String token) async {
    await _sendTokenToBackend(token);
  }
  
  /// Send FCM token to backend
  static Future<void> _sendTokenToBackend(String token) async {
    try {
      await _api.post(
        ApiConfig.registerDevice,
        data: {
          'fcm_token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
        },
      );
      debugPrint('FCM token registered with backend');
    } catch (e) {
      debugPrint('Error registering FCM token: $e');
    }
  }
  
  /// Handle foreground messages
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    await _showLocalNotification(message);
  }
  
  /// Show local notification
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;
    
    if (notification == null) return;
    
    const androidDetails = AndroidNotificationDetails(
      'flight_academy_channel',
      'Flight Academy',
      channelDescription: 'Notifications for new training videos',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _localNotifications.show(
      notification.hashCode,
      notification.title ?? 'New Video',
      notification.body ?? 'A new training video is available',
      details,
      payload: json.encode(data),
    );
  }
  
  /// Handle notification tap
  static void _handleNotificationTap(RemoteMessage message) {
    final videoId = message.data['video_id']?.toString();
    if (videoId != null && onNotificationTap != null) {
      onNotificationTap!(videoId);
    }
  }
  
  /// Subscribe to topic (e.g., category)
  static Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
  }
  
  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }
  
  /// Get current FCM token
  static Future<String?> getToken() async {
    return await _messaging.getToken();
  }
  
  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
           settings.authorizationStatus == AuthorizationStatus.provisional;
  }
  
  /// Request permission again (for settings screen)
  static Future<bool> requestPermission() async {
    return await _requestPermission();
  }
}
