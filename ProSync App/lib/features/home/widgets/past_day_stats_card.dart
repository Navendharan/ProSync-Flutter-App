import 'package:flutter/material.dart';
import 'package:prosync/features/quests/models/daily_task.dart';

class PastDayStatsCard extends StatelessWidget {
  final List<DailyTask> tasks;

  const PastDayStatsCard({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isDone).length;
    final completionRate = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    final totalHours =
        tasks.fold(0.0, (sum, t) => sum + t.estimatedTime.inMinutes) / 60.0;
    final loggedHours = tasks
            .where((t) => t.isDone)
            .fold(0.0, (sum, t) => sum + t.estimatedTime.inMinutes) /
        60.0;
    final effortRate = totalHours > 0 ? loggedHours / totalHours : 0.0;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Day in Review",
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatCircle(
                  label: 'Tasks Done',
                  value: completionRate,
                  displayText: '$completedTasks/$totalTasks',
                  color: Colors.green,
                ),
                _StatCircle(
                  label: 'Focus Hours',
                  value: effortRate,
                  displayText: '${loggedHours.toStringAsFixed(1)}h',
                  color: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCircle extends StatelessWidget {
  final String label;
  final double value;
  final String displayText;
  final Color color;

  const _StatCircle({
    required this.label,
    required this.value,
    required this.displayText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 8,
                backgroundColor: theme.disabledColor.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Center(
                child: Text(
                  displayText,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
