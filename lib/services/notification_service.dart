// File: lib/services/notification_service.dart

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final Logger _logger = Logger();

  /// Initialize notifications (simplified without local notifications)
  static Future<void> initialize() async {
    _logger.i("🔔 Initializing NotificationService (simplified)...");

    // Request permission
    await _requestPermission();

    // Store FCM token in Firestore
    await _updateFCMToken();

    // Set up message handlers
    _setupMessageHandlers();

    _logger.i("✅ NotificationService initialization complete");
  }

  /// Request notification permission
  static Future<void> _requestPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    _logger.i("📱 Notification permission: ${settings.authorizationStatus}");
  }

  /// Store FCM token in user's Firestore document
  static Future<void> _updateFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && token != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        });
        _logger.i("✅ FCM token updated in Firestore for user: ${user.uid}");
      }
    } catch (e) {
      _logger.e('❌ Error updating FCM token: $e');
    }
  }

  /// Set up Firebase Messaging handlers for different app states
  static void _setupMessageHandlers() {
    // Handle app opened from background by tapping notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // Handle messages received when app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle token refresh
    _firebaseMessaging.onTokenRefresh.listen((token) {
      _logger.i('🔄 FCM Token refreshed: $token');
      _updateFCMToken();
    });

    _logger.i("✅ Message handlers set up");
  }

  /// Handle foreground messages (app is open and visible)
  static void _handleForegroundMessage(RemoteMessage message) {
    _logger.i('📱 Foreground message: ${message.notification?.title}');
    // You can add logic here to display in-app alerts or UI updates
  }

  /// Handle background/terminated app messages when the user taps notification
  static void _handleBackgroundMessage(RemoteMessage message) {
    _logger.i('📱 Background message opened: ${message.notification?.title}');

    // Example: Navigate in app based on notification type
    final String? type = message.data['type'];
    switch (type) {
      case 'project_update':
        _logger.i('📂 Should navigate to project updates');
        break;
      case 'question_answered':
        _logger.i('💬 Should navigate to Q&A screen');
        break;
      case 'new_question':
        _logger.i('❓ Should navigate to manager questions');
        break;
      case 'new_rating':
        _logger.i('⭐ Should navigate to ratings');
        break;
      default:
        _logger.i('🔔 General notification tapped');
    }
  }

  /// Send single notification stored in Firestore (for in-app notification UI)
  static Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': title,
        'body': body,
        'data': data ?? {},
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
        'type': data?['type'] ?? 'general',
      });

      _logger.i('✅ Notification stored for user: $userId - $title');
    } catch (e) {
      _logger.e('❌ Error sending notification: $e');
    }
  }

  /// Send notifications to multiple users via Firestore storage
  static Future<void> sendNotificationToUsers({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    for (String userId in userIds) {
      await sendNotificationToUser(
        userId: userId,
        title: title,
        body: body,
        data: data,
      );
    }
    _logger.i('✅ Notifications sent to ${userIds.length} users');
  }

  /// Send notification to all users with a specific role
  static Future<void> sendNotificationToRole({
    required String role,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    try {
      final usersQuery = await _firestore
          .collection('users')
          .where('role', isEqualTo: role)
          .get();

      final userIds = usersQuery.docs.map((doc) => doc.id).toList();

      await sendNotificationToUsers(
        userIds: userIds,
        title: title,
        body: body,
        data: data,
      );

      _logger.i('✅ Notifications sent to all users with role: $role');
    } catch (e) {
      _logger.e('❌ Error sending notification to role: $e');
    }
  }

  /// Stream user notifications for in-app display
  static Stream<QuerySnapshot> getUserNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Mark specific notification as read
  static Future<void> markNotificationAsRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({
      'read': true,
      'readAt': FieldValue.serverTimestamp(),
    });
    _logger.i('✅ Notification marked as read: $notificationId');
  }
}
