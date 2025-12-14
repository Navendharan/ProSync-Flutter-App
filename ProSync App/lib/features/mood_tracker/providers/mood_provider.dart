import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import '../models/mood.dart';

class MoodProvider with ChangeNotifier {
  AuthProvider? authProvider;
  List<Mood> _moodHistory = [];
  StreamSubscription<QuerySnapshot>? _moodsSubscription;

  MoodProvider({required this.authProvider}) {
    if (authProvider?.user != null) {
      _fetchMoods();
    }
  }

  List<Mood> get moodHistory => List.unmodifiable(_moodHistory);

  void updateUser(AuthProvider newAuthProvider) {
    if (newAuthProvider.user != authProvider?.user) {
      authProvider = newAuthProvider;
      _moodsSubscription?.cancel();
      if (newAuthProvider.user != null) {
        _fetchMoods();
      } else {
        _moodHistory = [];
        notifyListeners();
      }
    }
  }

  CollectionReference get _moodsCollection => FirebaseFirestore.instance
      .collection('users')
      .doc(authProvider!.user!.uid)
      .collection('moods');

  void _fetchMoods() {
    _moodsSubscription = _moodsCollection.snapshots().listen((snapshot) {
      _moodHistory =
          snapshot.docs.map((doc) => Mood.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  Mood? moodForDay(DateTime day) {
    try {
      return _moodHistory.lastWhere(
        (mood) =>
            mood.timestamp.year == day.year &&
            mood.timestamp.month == day.month &&
            mood.timestamp.day == day.day,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> addMood(Mood mood) async {
    if (authProvider?.user == null) return;
    // Use timestamp as a unique ID for the mood document for that day
    String docId =
        '${mood.timestamp.year}-${mood.timestamp.month}-${mood.timestamp.day}';
    await _moodsCollection.doc(docId).set(mood.toJson());
  }

  @override
  void dispose() {
    _moodsSubscription?.cancel();
    super.dispose();
  }
}
