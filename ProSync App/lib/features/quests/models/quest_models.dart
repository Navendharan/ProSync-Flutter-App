import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prosync/features/quests/models/task_enums.dart';

class Unit {
  String title;
  bool isDone;
  TimerState timerState;
  Duration loggedTime;
  DateTime? lastStartTime;

  Unit(
      {required this.title,
      this.isDone = false,
      this.timerState = TimerState.stopped,
      this.loggedTime = Duration.zero,
      this.lastStartTime});

  factory Unit.fromMap(Map<String, dynamic> map) {
    return Unit(
      title: map['title'] ?? '',
      isDone: map['isDone'] ?? false,
      timerState: TimerState.values.firstWhere(
        (e) => e.toString() == map['timerState'],
        orElse: () => TimerState.stopped,
      ),
      loggedTime: Duration(seconds: map['loggedTimeSeconds'] ?? 0),
      lastStartTime: (map['lastStartTime'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
      'timerState': timerState.toString(),
      'loggedTimeSeconds': loggedTime.inSeconds,
      'lastStartTime': lastStartTime,
    };
  }
}

class Topic {
  String title;
  List<Unit> units;
  bool isDone;
  TimerState timerState;
  Duration loggedTime;
  DateTime? lastStartTime;

  Topic(
      {required this.title,
      this.units = const [],
      this.isDone = false,
      this.timerState = TimerState.stopped,
      this.loggedTime = Duration.zero,
      this.lastStartTime});

  double get progress {
    if (units.isEmpty) return isDone ? 1.0 : 0.0;
    final completed = units.where((u) => u.isDone).length;
    return completed / units.length;
  }

  factory Topic.fromMap(Map<String, dynamic> map) {
    return Topic(
      title: map['title'] ?? '',
      units: (map['units'] as List<dynamic>?)
              ?.map((unitMap) => Unit.fromMap(unitMap))
              .toList() ??
          [],
      isDone: map['isDone'] ?? false,
      timerState: TimerState.values.firstWhere(
        (e) => e.toString() == map['timerState'],
        orElse: () => TimerState.stopped,
      ),
      loggedTime: Duration(seconds: map['loggedTimeSeconds'] ?? 0),
      lastStartTime: (map['lastStartTime'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'units': units.map((u) => u.toMap()).toList(),
      'isDone': isDone,
      'timerState': timerState.toString(),
      'loggedTimeSeconds': loggedTime.inSeconds,
      'lastStartTime': lastStartTime,
    };
  }
}

class Chapter {
  String name;
  List<Topic> topics;
  Chapter({required this.name, this.topics = const []});

  double get progress {
    if (topics.isEmpty) return 0.0;
    final totalProgress =
        topics.map((t) => t.progress).fold(0.0, (a, b) => a + b);
    return totalProgress / topics.length;
  }

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      name: map['name'] ?? '',
      topics: (map['topics'] as List<dynamic>?)
              ?.map((topicMap) => Topic.fromMap(topicMap))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'topics': topics.map((t) => t.toMap()).toList(),
    };
  }
}

class Quest {
  final String id;
  String name;
  List<Chapter> chapters;
  final int orderIndex;

  Quest(
      {required this.id,
      required this.name,
      this.chapters = const [],
      required this.orderIndex});

  double get progress {
    if (chapters.isEmpty) return 0.0;
    final totalProgress =
        chapters.map((c) => c.progress).fold(0.0, (a, b) => a + b);
    return totalProgress / chapters.length;
  }

  factory Quest.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Quest(
      id: doc.id,
      name: data['name'] ?? 'Untitled Quest',
      chapters: (data['chapters'] as List<dynamic>?)
              ?.map((chapterMap) =>
                  Chapter.fromMap(chapterMap as Map<String, dynamic>))
              .toList() ??
          [],
      orderIndex: data['orderIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'chapters': chapters.map((c) => c.toMap()).toList(),
      'orderIndex': orderIndex,
    };
  }
}
