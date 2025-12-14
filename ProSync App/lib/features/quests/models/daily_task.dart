import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prosync/features/quests/models/task_enums.dart';
import 'package:uuid/uuid.dart';

class DailyTask {
  final String id;
  String name;
  String details;
  Duration estimatedTime;
  List<String> tags;
  DateTime? dueDate;
  final DateTime creationDate;
  DateTime? completedAt;
  Priority priority;
  bool isDone;
  TimerState timerState;
  late int gradientIndex;
  int orderIndex;
  // --- NEW: Fields to link to a squad quest ---
  final String? squadId;
  final String? squadName;
  final String? originalQuestId;

  // --- NEW: Getter to easily check if it's a squad quest ---
  bool get isSquadQuest => squadId != null;

  DailyTask({
    String? id,
    required this.name,
    this.details = '',
    this.estimatedTime = Duration.zero,
    this.tags = const [],
    this.dueDate,
    DateTime? creationDate,
    this.completedAt,
    this.priority = Priority.medium,
    this.isDone = false,
    this.timerState = TimerState.stopped,
    this.gradientIndex = 0,
    this.orderIndex = 0,
    this.squadId,
    this.squadName,
    this.originalQuestId,
  })  : id = id ?? const Uuid().v4(),
        creationDate = creationDate ?? DateTime.now();

  factory DailyTask.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DailyTask(
      id: doc.id,
      name: data['name'] ?? '',
      details: data['details'] ?? '',
      estimatedTime: Duration(minutes: data['estimatedTimeMinutes'] ?? 0),
      tags: List<String>.from(data['tags'] ?? []),
      dueDate: data['dueDate'] != null
          ? (data['dueDate'] as Timestamp).toDate()
          : null,
      creationDate: (data['creationDate'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      priority: Priority.values.firstWhere(
          (e) => e.toString() == data['priority'],
          orElse: () => Priority.medium),
      isDone: data['isDone'] ?? false,
      timerState: TimerState.values.firstWhere(
          (e) => e.toString() == data['timerState'],
          orElse: () => TimerState.stopped),
      gradientIndex: data['gradientIndex'] ?? 0,
      orderIndex: data['orderIndex'] ?? 0,
      // --- NEW: Read squad fields from Firestore ---
      squadId: data['squadId'],
      squadName: data['squadName'],
      originalQuestId: data['originalQuestId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'details': details,
      'estimatedTimeMinutes': estimatedTime.inMinutes,
      'tags': tags,
      'dueDate': dueDate,
      'creationDate': creationDate,
      'completedAt': completedAt,
      'priority': priority.toString(),
      'isDone': isDone,
      'timerState': timerState.toString(),
      'gradientIndex': gradientIndex,
      'orderIndex': orderIndex,
      // --- NEW: Write squad fields to Firestore ---
      'squadId': squadId,
      'squadName': squadName,
      'originalQuestId': originalQuestId,
    };
  }
}
