import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class Mood {
  final String mood;
  final String assetPath;
  final Set<String> reasons;
  final String? otherReasonText;
  final DateTime timestamp;

  const Mood({
    required this.mood,
    required this.assetPath,
    required this.reasons,
    this.otherReasonText,
    required this.timestamp,
  });

  // Factory constructor to create a Mood from a Firestore document
  factory Mood.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Mood(
      mood: data['mood'] ?? 'Okay',
      assetPath: data['assetPath'] ?? 'assets/moods/mood_okay.png',
      reasons: Set<String>.from(data['reasons'] ?? []),
      otherReasonText: data['otherReasonText'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  // Method to convert a Mood instance to a map for Firestore
  Map<String, dynamic> toJson() {
    return {
      'mood': mood,
      'assetPath': assetPath,
      'reasons': reasons.toList(),
      'otherReasonText': otherReasonText,
      'timestamp': timestamp,
    };
  }
}
