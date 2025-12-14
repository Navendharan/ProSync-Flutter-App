import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prosync/features/squads/models/chat_models.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/quests/models/task_enums.dart';
// Note: Removed 'firebase_auth' as auth alias since it wasn't used, cleaned up imports

class SquadProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, ChatUser> _userCache = {};

  // --- SQUAD MANAGEMENT ---

  Stream<List<Squad>> getSquads(String userId) {
    return _firestore
        .collection('squads')
        .where('members', arrayContains: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Squad.fromFirestore(doc)).toList();
    });
  }

  Future<void> createSquad(String name, String creatorId) async {
    final newSquadRef = _firestore.collection('squads').doc();
    final newSquad = Squad(
      id: newSquadRef.id,
      name: name,
      members: [creatorId],
      level: 1,
      gradientIndex: Random().nextInt(10),
      createdAt: DateTime.now(),
    );
    await newSquadRef.set(newSquad.toFirestore());
    // Initialize creator's XP
    await newSquadRef.collection('members_data').doc(creatorId).set({'xp': 0});
  }

  Future<void> joinSquad(String squadId, String userId) async {
    final squadDocRef = _firestore.collection('squads').doc(squadId);
    final squadDoc = await squadDocRef.get();

    if (!squadDoc.exists) throw Exception("Squad not found");
    final squadName = squadDoc.data()?['name'] ?? 'a Squad';

    await squadDocRef.update({
      'members': FieldValue.arrayUnion([userId])
    });
    await squadDocRef.collection('members_data').doc(userId).set({'xp': 0});

    // Notify the user they successfully joined (optional confirmation)
    await _createNotification(userId, "Welcome to $squadName!",
        "You have successfully joined the squad.", "squad_join",
        metadata: {'squadId': squadId});
  }

  Future<void> leaveSquad(String squadId, String userId) async {
    await _firestore.collection('squads').doc(squadId).update({
      'members': FieldValue.arrayRemove([userId])
    });
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('members_data')
        .doc(userId)
        .delete();
  }

  Future<void> addMemberByEmail(String squadId, String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: normalizedEmail)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      throw Exception('User with email $email not found.');
    }
    final userId = userQuery.docs.first.id;

    // Get squad name for the notification
    final squadDoc = await _firestore.collection('squads').doc(squadId).get();
    final squadName = squadDoc.data()?['name'] ?? 'a Squad';

    await _firestore.runTransaction((transaction) async {
      final squadRef = _firestore.collection('squads').doc(squadId);
      transaction.update(squadRef, {
        'members': FieldValue.arrayUnion([userId])
      });
      final memberDataRef = squadRef.collection('members_data').doc(userId);
      transaction.set(memberDataRef, {'xp': 0});
    });

    // --- TRIGGER NOTIFICATION ---
    await _createNotification(userId, "You've been added to a Squad!",
        "You are now a member of '$squadName'.", "squad_invite",
        metadata: {'squadId': squadId});
  }

  // Helper to create a notification in the user's subcollection
  Future<void> _createNotification(
      String userId, String title, String body, String type,
      {Map<String, dynamic>? metadata}) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .add({
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': Timestamp.now(),
      'metadata': metadata ?? {},
    });
  }

  // --- USER DATA --- (Kept as is)

  ChatUser? getUserById(String id) {
    return _userCache[id];
  }

  Future<void> fetchAndCacheUsers(List<String> userIds) async {
    final Set<String> idsToFetch =
        userIds.where((id) => !_userCache.containsKey(id)).toSet();
    if (idsToFetch.isEmpty) return;

    final List<String> idList = idsToFetch.toList();
    // Batch in chunks of 10
    for (var i = 0; i < idList.length; i += 10) {
      final chunk = idList.sublist(i, min(i + 10, idList.length));
      final querySnapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final name = data['name'] ??
            data['displayName'] ??
            'Unknown'; // Handle both naming conventions
        _userCache[doc.id] = ChatUser(
          id: doc.id,
          name: name,
          initials: name.isNotEmpty ? name[0].toUpperCase() : '?',
          color: Colors.primaries[doc.id.hashCode % Colors.primaries.length],
          xp: data['xp'] ?? 0,
        );
      }
    }
    notifyListeners();
  }

  // --- LEADERSBOARD ---

  Stream<List<ChatUser>> getSquadLeaderboard(String squadId) {
    return _firestore
        .collection('squads')
        .doc(squadId)
        .collection('members_data')
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) return [];

      final memberIds = snapshot.docs.map((d) => d.id).toList();
      await fetchAndCacheUsers(memberIds);

      final leaderboard = snapshot.docs
          .map((doc) {
            final user = _userCache[doc.id];
            if (user == null) return null;
            // Create a new ChatUser with the specific XP for this squad context
            return ChatUser(
                id: user.id,
                name: user.name,
                initials: user.initials,
                color: user.color,
                xp: doc.data()['xp'] ?? 0);
          })
          .whereType<ChatUser>()
          .toList();

      leaderboard.sort((a, b) => b.xp.compareTo(a.xp));
      return leaderboard;
    });
  }

  // --- SHARED QUESTS --- (Kept as is, but using updated notification helper if we wanted to notify on assignment)

  Stream<List<SharedQuest>> getQuestsForSquad(String squadId) {
    return _firestore
        .collection('squads')
        .doc(squadId)
        .collection('quests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => SharedQuest.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> createSharedQuest(String squadId, SharedQuest quest) async {
    quest.gradientIndex = Random().nextInt(10);
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('quests')
        .add(quest.toFirestore());

    // Notify assignees? (Optional enhancement for later)
  }

  Future<void> updateSharedQuest(String squadId, SharedQuest quest) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('quests')
        .doc(quest.id)
        .update(quest.toFirestore());
  }

  Future<void> deleteSharedQuest(String squadId, String questId) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('quests')
        .doc(questId)
        .delete();
  }

  Future<void> toggleSharedQuestStatus(String squadId, String questId) async {
    final docRef = _firestore
        .collection('squads')
        .doc(squadId)
        .collection('quests')
        .doc(questId);
    final doc = await docRef.get();
    if (doc.exists) {
      final quest = SharedQuest.fromFirestore(doc);
      final newStatus = !quest.isDone;

      // Calculate XP change
      const xpPerTask = 50;
      final xpChange = newStatus ? xpPerTask : -xpPerTask;

      // Update XP for all assignees
      for (var userId in quest.assignees) {
        final memberRef = _firestore
            .collection('squads')
            .doc(squadId)
            .collection('members_data')
            .doc(userId);
        await memberRef.update({'xp': FieldValue.increment(xpChange)});
      }

      await docRef.update({
        'isDone': newStatus,
        'completedAt': newStatus ? Timestamp.now() : null,
      });
    }
  }

  // FIX: Changed return type to Future<void> and added async/await
  Future<void> setQuestTimerState(
      String squadId, String questId, TimerState state) async {
    final docRef = _firestore
        .collection('squads')
        .doc(squadId)
        .collection('quests')
        .doc(questId);

    Map<String, dynamic> updates = {'timerState': state.toString()};
    if (state == TimerState.stopped) {
      updates['completedAt'] = Timestamp.now();
    }
    await docRef.update(updates);
  }

  // --- SQUAD LONG QUESTS --- (Kept largely as is)

  Future<void> createSquadLongQuest(
      String squadId, SquadLongQuest quest) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('longQuests')
        .add(quest.toFirestore());
  }

  Stream<List<SquadLongQuest>> getSquadLongQuests(String squadId) {
    return _firestore
        .collection('squads')
        .doc(squadId)
        .collection('longQuests')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SquadLongQuest.fromFirestore(doc))
            .toList());
  }

  Future<void> updateSquadLongQuest(
      String squadId, SquadLongQuest quest) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('longQuests')
        .doc(quest.id)
        .update(quest.toFirestore());
  }

  Future<void> deleteSquadLongQuest(String squadId, String questId) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('longQuests')
        .doc(questId)
        .delete();
  }

  Future<void> updateSquadLongQuestName(
      String squadId, String questId, String newName) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('longQuests')
        .doc(questId)
        .update({'name': newName});
  }

  Future<void> addChapterToSquadLongQuest(
      String squadId, SquadLongQuest quest, String chapterName) async {
    quest.chapters.add(SquadChapter(name: chapterName));
    await updateSquadLongQuest(squadId, quest);
  }

  Future<void> addTopicToSquadChapter(String squadId, SquadLongQuest quest,
      SquadChapter chapter, String topicName) async {
    chapter.topics.add(SquadTopic(title: topicName));
    await updateSquadLongQuest(squadId, quest);
  }

  Future<void> addUnitToSquadTopic(String squadId, SquadLongQuest quest,
      SquadTopic topic, String unitName) async {
    topic.units.add(SquadUnit(title: unitName));
    await updateSquadLongQuest(squadId, quest);
  }

  Future<void> toggleSquadTopic(
      String squadId, SquadLongQuest quest, SquadTopic topic) async {
    topic.isDone = !topic.isDone;
    // Mark units as done too
    for (var unit in topic.units) unit.isDone = topic.isDone;

    // Award XP if done
    if (topic.isDone) {
      for (var userId in quest.assignees) {
        final memberRef = _firestore
            .collection('squads')
            .doc(squadId)
            .collection('members_data')
            .doc(userId);
        memberRef.update({'xp': FieldValue.increment(20)}); // 20 XP for topic
      }
    }
    await updateSquadLongQuest(squadId, quest);
  }

  Future<void> toggleSquadUnit(
      String squadId, SquadLongQuest quest, SquadUnit unit) async {
    unit.isDone = !unit.isDone;
    if (unit.isDone) {
      for (var userId in quest.assignees) {
        final memberRef = _firestore
            .collection('squads')
            .doc(squadId)
            .collection('members_data')
            .doc(userId);
        memberRef.update({'xp': FieldValue.increment(5)}); // 5 XP for unit
      }
    }
    await updateSquadLongQuest(squadId, quest);
  }

  // --- CHAT --- (Kept as is)

  Stream<List<ChatMessage>> getChatMessages(String squadId) {
    return _firestore
        .collection('squads')
        .doc(squadId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatMessage.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> sendMessage({
    required String squadId,
    required String text,
    required String senderId,
    required String senderName,
    String? replyToMessageId,
    String? replyToText,
    String? replyToSenderName,
  }) async {
    if (text.trim().isEmpty) return;
    final newMessage = ChatMessage(
      id: '',
      text: text.trim(),
      senderId: senderId,
      senderName: senderName,
      timestamp: Timestamp.now(),
      replyToMessageId: replyToMessageId,
      replyToText: replyToText,
      replyToSenderName: replyToSenderName,
    );
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('messages')
        .add(newMessage.toFirestore());
  }

  Future<void> deleteMessage(String squadId, String messageId) async {
    await _firestore
        .collection('squads')
        .doc(squadId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  Future<void> toggleReaction(
      String squadId, String messageId, String emoji, String userId) async {
    final docRef = _firestore
        .collection('squads')
        .doc(squadId)
        .collection('messages')
        .doc(messageId);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) throw Exception("Message does not exist!");
      final messageData = snapshot.data()!;
      final reactions =
          Map<String, List<dynamic>>.from(messageData['reactions'] ?? {});
      final userList = List<String>.from(reactions[emoji] ?? []);
      if (userList.contains(userId)) {
        userList.remove(userId);
      } else {
        userList.add(userId);
      }
      if (userList.isEmpty) {
        reactions.remove(emoji);
      } else {
        reactions[emoji] = userList;
      }
      transaction.update(docRef, {'reactions': reactions});
    });
  }
}
