import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../providers/auth_provider.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  bool _isInitialized = false;
  
  /// Observable counter for unread notifications
  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  /// Initialize Firebase Messaging
  Future<void> initialize(AuthProvider authProvider) async {
    if (_isInitialized) return;

    // 1. Request Permissions (iOS/Android 13+)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('--- NOTIFICATION PERMISSION GRANTED ---');
      
      // 2. Get FCM Token and send to backend
      await _updateToken(authProvider);

      // 3. Listen for token refreshes
      _fcm.onTokenRefresh.listen((newToken) {
        _sendTokenToBackend(newToken, authProvider);
      });

      // 4. Handle Foreground Messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('--- FOREGROUND MESSAGE RECEIVED ---');
        print('Title: ${message.notification?.title}');
        print('Body: ${message.notification?.body}');
        
        // Increment unread count
        unreadCount.value++;
      });

      // 5. Handle app opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('--- APP OPENED FROM NOTIFICATION ---');
        // Navigate to the specific task if possible
      });

      _isInitialized = true;
    }
  }

  Future<void> _updateToken(AuthProvider authProvider) async {
    String? token = await _fcm.getToken();
    if (token != null) {
      await _sendTokenToBackend(token, authProvider);
    }
  }

  Future<void> _sendTokenToBackend(String fcmToken, AuthProvider authProvider) async {
    final authToken = authProvider.token;
    if (authToken == null) return;

    try {
      print('--- UPDATING FCM TOKEN ON BACKEND ---');
      final response = await http.post(
        Uri.parse(ApiConfig.updateFcmTokenEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode({'fcmToken': fcmToken}),
      ).timeout(const Duration(seconds: 10));

      print('FCM Update Status: ${response.statusCode}');
    } catch (e) {
      print('Failed to update FCM token: $e');
    }
  }

  /// Reset the unread count (call this when opening notification center)
  void clearUnreadCount() {
    unreadCount.value = 0;
  }
}
