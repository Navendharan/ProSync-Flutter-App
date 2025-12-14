import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import '../models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  AuthProvider? authProvider;
  StreamSubscription<QuerySnapshot>? _notificationsSubscription;
  List<AppNotification> _notifications = [];

  NotificationProvider({required this.authProvider}) {
    if (authProvider?.user != null) {
      _fetchNotifications();
    }
  }

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void updateUser(AuthProvider newAuthProvider) {
    if (newAuthProvider.user != authProvider?.user) {
      authProvider = newAuthProvider;
      _notificationsSubscription?.cancel();
      if (newAuthProvider.user != null) {
        _fetchNotifications();
      } else {
        _notifications = [];
        notifyListeners();
      }
    }
  }

  CollectionReference get _notificationsCollection => FirebaseFirestore.instance
      .collection('users')
      .doc(authProvider!.user!.uid)
      .collection('notifications');

  void _fetchNotifications() {
    _notificationsSubscription = _notificationsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _notifications = snapshot.docs
          .map((doc) => AppNotification.fromFirestore(doc))
          .toList();
      notifyListeners();
    });
  }

  Stream<List<AppNotification>> getNotifications() {
    if (authProvider?.user == null) {
      return Stream.value([]);
    }
    return _notificationsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppNotification.fromFirestore(doc))
            .toList());
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    if (authProvider?.user == null) return;
    await _notificationsCollection.doc(notificationId).update({'isRead': true});
  }

  Future<void> clearAllNotifications() async {
    if (authProvider?.user == null) return;
    final batch = FirebaseFirestore.instance.batch();
    var snapshot = await _notificationsCollection.get();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _notificationsSubscription?.cancel();
    super.dispose();
  }
}
