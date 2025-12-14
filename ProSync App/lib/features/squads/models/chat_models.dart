import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

@immutable
class ChatUser {
  final String id;
  final String name;
  final String initials;
  final Color color;
  final int xp; // --- ADDED: XP for leaderboard ---

  const ChatUser({
    required this.id,
    required this.name,
    required this.initials,
    required this.color,
    this.xp = 0, // --- ADDED: Default XP ---
  });
}

@immutable
class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final Timestamp timestamp;
  final bool isEdited;
  final String? replyToMessageId;
  final String? replyToText;
  final String? replyToSenderName;
  final Map<String, List<dynamic>> reactions;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
    this.isEdited = false,
    this.replyToMessageId,
    this.replyToText,
    this.replyToSenderName,
    this.reactions = const {},
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      text: data['text'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? 'Anonymous',
      timestamp: data['timestamp'] ?? Timestamp.now(),
      isEdited: data['isEdited'] ?? false,
      replyToMessageId: data['replyToMessageId'],
      replyToText: data['replyToText'],
      replyToSenderName: data['replyToSenderName'],
      reactions: Map<String, List<dynamic>>.from(data['reactions'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'senderId': senderId,
      'senderName': senderName,
      'timestamp': timestamp,
      'isEdited': isEdited,
      'replyToMessageId': replyToMessageId,
      'replyToText': replyToText,
      'replyToSenderName': replyToSenderName,
      'reactions': reactions,
    };
  }
}
