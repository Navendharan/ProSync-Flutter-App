import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prosync/features/quests/models/task_enums.dart';
import 'package:uuid/uuid.dart';

class Squad {
  final String id;
  final String name;
  final List<String> members;
  final int level;
  final int gradientIndex;
  final DateTime createdAt;

  Squad({
    required this.id,
    required this.name,
    required this.members,
    required this.level,
    required this.gradientIndex,
    required this.createdAt,
  });

  factory Squad.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Squad(
      id: doc.id,
      name: data['name'] ?? '',
      members: List<String>.from(data['members'] ?? []),
      level: data['level'] ?? 1,
      gradientIndex: data['gradientIndex'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp? ?? Timestamp.now()).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'members': members,
      'level': level,
      'gradientIndex': gradientIndex,
      'createdAt': createdAt,
    };
  }
}

class SharedQuest {
  String id;
  final String title;
  final String details;
  final List<String> assignees;
  bool isDone;
  TimerState timerState;
  DateTime? completedAt;
  DateTime? dueDate;
  Duration estimatedTime;
  Priority priority;
  List<String> tags;
  final DateTime createdAt;
  late int gradientIndex;

  SharedQuest({
    String? id,
    required this.title,
    this.details = '',
    required this.assignees,
    this.isDone = false,
    this.timerState = TimerState.stopped,
    this.completedAt,
    this.dueDate,
    this.estimatedTime = Duration.zero,
    this.priority = Priority.medium,
    this.tags = const [],
    DateTime? createdAt,
    this.gradientIndex = 0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory SharedQuest.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // --- FIX: Robustly parse the priority field ---
    Priority _parsePriority(dynamic p) {
      if (p is String) {
        return Priority.values.firstWhere(
          (e) => e.toString() == p,
          orElse: () => Priority.medium,
        );
      }
      return Priority.medium;
    }

    // --- FIX: Robustly parse the timer state field ---
    TimerState _parseTimerState(dynamic t) {
      if (t is String) {
        return TimerState.values.firstWhere(
          (e) => e.toString() == t,
          orElse: () => TimerState.stopped,
        );
      }
      return TimerState.stopped;
    }

    // --- FIX: Robustly parse estimated time to handle old data format ---
    final timeInMinutes =
        data['estimatedTimeMinutes'] ?? data['estimatedTime'] ?? 0;

    return SharedQuest(
      id: doc.id,
      title: data['title'] ?? '',
      details: data['details'] ?? '',
      assignees: List<String>.from(data['assignees'] ?? []),
      isDone: data['isDone'] ?? false,
      timerState: _parseTimerState(data['timerState']),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      estimatedTime: Duration(minutes: timeInMinutes),
      priority: _parsePriority(data['priority']),
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp? ?? Timestamp.now()).toDate(),
      gradientIndex: data['gradientIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'details': details,
      'assignees': assignees,
      'isDone': isDone,
      'timerState': timerState.toString(),
      'completedAt': completedAt,
      'dueDate': dueDate,
      'estimatedTimeMinutes': estimatedTime.inMinutes, // Correct key
      'priority': priority.toString(), // Correct key
      'tags': tags,
      'createdAt': createdAt,
      'gradientIndex': gradientIndex,
    };
  }
}

class SquadLongQuest {
  final String id;
  final String name;
  final String details;
  final String color;
  final List<String> assignees;
  final List<SquadChapter> chapters;

  SquadLongQuest({
    required this.id,
    required this.name,
    this.details = '',
    this.color = '#8E24AA',
    required this.assignees,
    this.chapters = const [],
  });

  double get progress {
    if (chapters.isEmpty) return 0.0;
    final totalProgress =
        chapters.map((c) => c.progress).fold(0.0, (a, b) => a + b);
    return totalProgress / chapters.length;
  }

  factory SquadLongQuest.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return SquadLongQuest(
      id: doc.id,
      name: data['name'] ?? '',
      details: data['details'] ?? '',
      color: data['color'] ?? '#8E24AA',
      assignees: List<String>.from(data['assignees'] ?? []),
      chapters: (data['chapters'] as List<dynamic>? ?? [])
          .map((chapterData) =>
              SquadChapter.fromMap(chapterData as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'details': details,
      'color': color,
      'assignees': assignees,
      'chapters': chapters.map((c) => c.toMap()).toList(),
    };
  }
}

class SquadChapter {
  String name;
  List<SquadTopic> topics;
  SquadChapter({required this.name, this.topics = const []});

  double get progress {
    if (topics.isEmpty) return 0.0;
    final completed = topics.where((t) => t.isDone).length;
    return completed / topics.length;
  }

  factory SquadChapter.fromMap(Map<String, dynamic> map) {
    return SquadChapter(
      name: map['name'] ?? '',
      topics: (map['topics'] as List<dynamic>? ?? [])
          .map((topicData) =>
              SquadTopic.fromMap(topicData as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'topics': topics.map((t) => t.toMap()).toList(),
    };
  }
}

class SquadTopic {
  String title;
  List<SquadUnit> units;
  bool isDone;

  SquadTopic({required this.title, this.units = const [], this.isDone = false});

  double get progress {
    if (units.isEmpty) return isDone ? 1.0 : 0.0;
    final completed = units.where((u) => u.isDone).length;
    return completed / units.length;
  }

  factory SquadTopic.fromMap(Map<String, dynamic> map) {
    return SquadTopic(
      title: map['title'] ?? '',
      isDone: map['isDone'] ?? false,
      units: (map['units'] as List<dynamic>? ?? [])
          .map(
              (unitData) => SquadUnit.fromMap(unitData as Map<String, dynamic>))
          .toList(),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
      'units': units.map((u) => u.toMap()).toList(),
    };
  }
}

class SquadUnit {
  String title;
  bool isDone;
  SquadUnit({required this.title, this.isDone = false});

  factory SquadUnit.fromMap(Map<String, dynamic> map) {
    return SquadUnit(
      title: map['title'] ?? '',
      isDone: map['isDone'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
    };
  }
}
