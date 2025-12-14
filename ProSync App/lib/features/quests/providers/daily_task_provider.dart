import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:rxdart/rxdart.dart';
import '../models/daily_task.dart';
import 'package:prosync/features/quests/models/task_enums.dart';

class DailyTaskProvider with ChangeNotifier {
  AuthProvider? authProvider;
  SquadProvider? squadProvider; // For squad tasks
  List<DailyTask> _tasks = [];
  StreamSubscription? _combinedTasksSubscription;

  DailyTaskProvider(); // Allow creating without providers initially

  List<DailyTask> get allTasks => _tasks;

  void updateUser(
      AuthProvider newAuthProvider, SquadProvider newSquadProvider) {
    if (newAuthProvider.user != authProvider?.user ||
        squadProvider != newSquadProvider) {
      authProvider = newAuthProvider;
      squadProvider = newSquadProvider;
      _subscribeToTasks();
    }
  }

  void _subscribeToTasks() {
    _combinedTasksSubscription?.cancel();

    final userId = authProvider?.user?.uid;
    if (userId == null || squadProvider == null) {
      _tasks = [];
      notifyListeners();
      return;
    }

    final personalTasksStream = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => DailyTask.fromFirestore(doc)).toList());

    final squadsStream = squadProvider!.getSquads(userId);

    final squadQuestsStream = squadsStream.switchMap((squads) {
      if (squads.isEmpty) {
        return Stream.value(<DailyTask>[]);
      }
      final streams = squads.map((squad) {
        return FirebaseFirestore.instance
            .collection('squads')
            .doc(squad.id)
            .collection('quests')
            .where('assignees', arrayContains: userId)
            .snapshots()
            .map((questSnapshot) => questSnapshot.docs.map((doc) {
                  final sharedQuest = SharedQuest.fromFirestore(doc);
                  return DailyTask(
                      id: 'squad_${sharedQuest.id}',
                      name: sharedQuest.title,
                      details: sharedQuest.details,
                      estimatedTime: sharedQuest.estimatedTime,
                      tags: sharedQuest.tags,
                      dueDate: sharedQuest.dueDate,
                      creationDate: sharedQuest.createdAt,
                      completedAt: sharedQuest.completedAt,
                      priority: sharedQuest.priority,
                      isDone: sharedQuest.isDone,
                      timerState: sharedQuest.timerState,
                      gradientIndex: sharedQuest.gradientIndex,
                      squadId: squad.id,
                      squadName: squad.name,
                      originalQuestId: sharedQuest.id);
                }).toList());
      }).toList();
      return CombineLatestStream.list(streams)
          .map((listOfLists) => listOfLists.expand((list) => list).toList());
    });

    _combinedTasksSubscription = CombineLatestStream.combine2<List<DailyTask>,
                List<DailyTask>, List<DailyTask>>(
            personalTasksStream,
            squadQuestsStream,
            (personalTasks, squadTasks) => [...personalTasks, ...squadTasks]
              ..sort((a, b) => b.creationDate.compareTo(a.creationDate)))
        .listen((combinedTasks) {
      _tasks = combinedTasks;
      notifyListeners();
    });
  }

  DocumentReference get _userDocRef => FirebaseFirestore.instance
      .collection('users')
      .doc(authProvider!.user!.uid);

  List<DailyTask> tasksForDay(DateTime day) {
    final selectedDay = DateTime(day.year, day.month, day.day);

    return _tasks.where((task) {
      final completedAt = task.completedAt != null
          ? DateTime(task.completedAt!.year, task.completedAt!.month,
              task.completedAt!.day)
          : null;

      if (task.isDone) {
        return completedAt != null && completedAt.isAtSameMomentAs(selectedDay);
      } else {
        final creationDate = DateTime(task.creationDate.year,
            task.creationDate.month, task.creationDate.day);
        final dueDate = task.dueDate != null
            ? DateTime(
                task.dueDate!.year, task.dueDate!.month, task.dueDate!.day)
            : null;

        bool isWithinLifecycle = !creationDate.isAfter(selectedDay) &&
            (dueDate == null || !dueDate.isBefore(selectedDay));

        return isWithinLifecycle;
      }
    }).toList();
  }

  int _calculateXp(DailyTask task) {
    const int baseXp = 10;
    double priorityMultiplier;
    switch (task.priority) {
      case Priority.low:
        priorityMultiplier = 1.0;
        break;
      case Priority.medium:
        priorityMultiplier = 1.5;
        break;
      case Priority.high:
        priorityMultiplier = 2.0;
        break;
    }

    // 5 XP for every hour
    final double durationBonus = (task.estimatedTime.inMinutes / 60.0) * 5;
    final double totalXp = (baseXp * priorityMultiplier) + durationBonus;

    return totalXp.round();
  }

  Future<void> addTask(DailyTask task) async {
    if (authProvider?.user == null) return;
    task.gradientIndex = Random().nextInt(10);
    task.orderIndex = _tasks.length;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(authProvider!.user!.uid)
        .collection('tasks')
        .doc(task.id)
        .set(task.toJson());
  }

  Future<void> updateTask(DailyTask task) async {
    if (authProvider?.user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(authProvider!.user!.uid)
        .collection('tasks')
        .doc(task.id)
        .update(task.toJson());
  }

  Future<void> deleteTasks(List<String> taskIds) async {
    if (authProvider?.user == null) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final id in taskIds) {
      if (id.startsWith('squad_')) {
        continue;
      }
      batch.delete(FirebaseFirestore.instance
          .collection('users')
          .doc(authProvider!.user!.uid)
          .collection('tasks')
          .doc(id));
    }
    await batch.commit();
  }

  Future<void> toggleTaskStatus(String id) async {
    if (authProvider?.user == null || squadProvider == null) return;
    final task = _tasks.firstWhereOrNull((task) => task.id == id);

    if (task != null) {
      if (task.isSquadQuest) {
        await squadProvider!
            .toggleSharedQuestStatus(task.squadId!, task.originalQuestId!);
      } else {
        final bool newStatus = !task.isDone;
        final Map<String, dynamic> updatePayload = {
          'isDone': newStatus,
          'timerState': TimerState.stopped.toString(),
          'completedAt': newStatus ? Timestamp.now() : null,
        };
        await FirebaseFirestore.instance
            .collection('users')
            .doc(authProvider!.user!.uid)
            .collection('tasks')
            .doc(id)
            .update(updatePayload);

        final int xpChange = _calculateXp(task);
        if (newStatus) {
          await authProvider!.addXp(xpChange);
        } else {
          await _userDocRef.update({'xp': FieldValue.increment(-xpChange)});
        }
        await _userDocRef.update({
          'completedTasks': FieldValue.increment(newStatus ? 1 : -1),
        });
      }
    }
  }

  Future<void> setTimerState(String id, TimerState state) async {
    if (authProvider?.user == null || squadProvider == null) return;
    final task = _tasks.firstWhereOrNull((t) => t.id == id);
    if (task == null) return;

    if (task.isSquadQuest) {
      await squadProvider!
          .setQuestTimerState(task.squadId!, task.originalQuestId!, state);
    } else {
      final Map<String, dynamic> updateData = {'timerState': state.toString()};

      if (state == TimerState.stopped) {
        if (!task.isDone) {
          updateData['isDone'] = true;
          updateData['completedAt'] = Timestamp.now();
          await _userDocRef.update({'completedTasks': FieldValue.increment(1)});
          final int xpToAdd = _calculateXp(task);
          await authProvider!.addXp(xpToAdd);
        }
      }
      await FirebaseFirestore.instance
          .collection('users')
          .doc(authProvider!.user!.uid)
          .collection('tasks')
          .doc(id)
          .update(updateData);
    }
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    if (authProvider?.user == null) return;
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final item = _tasks.removeAt(oldIndex);
    _tasks.insert(newIndex, item);

    final batch = FirebaseFirestore.instance.batch();
    for (int i = 0; i < _tasks.length; i++) {
      if (!_tasks[i].isSquadQuest) {
        final docRef = FirebaseFirestore.instance
            .collection('users')
            .doc(authProvider!.user!.uid)
            .collection('tasks')
            .doc(_tasks[i].id);
        batch.update(docRef, {'orderIndex': i});
      }
    }
    await batch.commit();
    notifyListeners();
  }

  @override
  void dispose() {
    _combinedTasksSubscription?.cancel();
    super.dispose();
  }
}
