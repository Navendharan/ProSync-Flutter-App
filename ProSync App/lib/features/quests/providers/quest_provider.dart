import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/quests/models/quest_models.dart';

class QuestProvider with ChangeNotifier {
  AuthProvider? authProvider;
  List<Quest> _quests = [];
  StreamSubscription<QuerySnapshot>? _questsSubscription;

  QuestProvider({required this.authProvider}) {
    if (authProvider?.user != null) {
      _fetchQuests();
    }
  }

  List<Quest> get quests => _quests;

  void updateUser(AuthProvider newAuthProvider) {
    if (newAuthProvider.user != authProvider?.user) {
      authProvider = newAuthProvider;
      _questsSubscription?.cancel();
      if (newAuthProvider.user != null) {
        _fetchQuests();
      } else {
        _quests = [];
        notifyListeners();
      }
    }
  }

  CollectionReference get _questsCollection => FirebaseFirestore.instance
      .collection('users')
      .doc(authProvider!.user!.uid)
      .collection('quests');

  void _fetchQuests() {
    _questsSubscription =
        _questsCollection.orderBy('orderIndex').snapshots().listen((snapshot) {
      _quests = snapshot.docs.map((doc) => Quest.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  Future<void> _updateQuest(Quest quest) async {
    await _questsCollection.doc(quest.id).update(quest.toMap());
    notifyListeners();
  }

  Future<void> addQuest(String name) async {
    final newQuestDoc = _questsCollection.doc();
    final quest = Quest(
      id: newQuestDoc.id,
      name: name,
      chapters: [],
      orderIndex: _quests.length,
    );
    await newQuestDoc.set(quest.toMap());
  }

  void addChapter(Quest quest, String name) {
    quest.chapters.add(Chapter(name: name, topics: []));
    _updateQuest(quest);
  }

  void addTopic(Chapter chapter, String name) {
    chapter.topics.add(Topic(title: name, units: []));
    Quest quest = _quests.firstWhere((q) => q.chapters.contains(chapter));
    _updateQuest(quest);
  }

  void addUnit(Topic topic, String name) {
    topic.units.add(Unit(title: name));
    Quest quest = _quests
        .firstWhere((q) => q.chapters.any((c) => c.topics.contains(topic)));
    _updateQuest(quest);
  }

  void toggleTopicCompletion(Topic topic) {
    topic.isDone = !topic.isDone;
    for (var unit in topic.units) {
      unit.isDone = topic.isDone;
    }
    Quest quest = _quests
        .firstWhere((q) => q.chapters.any((c) => c.topics.contains(topic)));
    _updateQuest(quest);
  }

  void setTopicCompletion(Topic topic, bool isDone) {
    if (topic.isDone != isDone) {
      topic.isDone = isDone;
      Quest quest = _quests
          .firstWhere((q) => q.chapters.any((c) => c.topics.contains(topic)));
      _updateQuest(quest);
    }
  }

  void toggleUnitCompletion(Unit unit) {
    unit.isDone = !unit.isDone;
    Quest quest = _quests.firstWhere((q) =>
        q.chapters.any((c) => c.topics.any((t) => t.units.contains(unit))));
    _updateQuest(quest);
  }

  Future<void> reorderQuests(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final Quest item = _quests.removeAt(oldIndex);
    _quests.insert(newIndex, item);

    final batch = FirebaseFirestore.instance.batch();
    for (int i = 0; i < _quests.length; i++) {
      final docRef = _questsCollection.doc(_quests[i].id);
      batch.update(docRef, {'orderIndex': i});
    }
    await batch.commit();
    notifyListeners();
  }

  Future<void> updateQuestName(String questId, String newName) async {
    await _questsCollection.doc(questId).update({'name': newName});
  }

  Future<void> deleteQuests(List<String> questIds) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final id in questIds) {
      batch.delete(_questsCollection.doc(id));
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _questsSubscription?.cancel();
    super.dispose();
  }
}
