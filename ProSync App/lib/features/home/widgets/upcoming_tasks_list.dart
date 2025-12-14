import 'package:flutter/material.dart';
import 'package:prosync/features/home/home_screen_data.dart';
import 'package:prosync/features/quests/models/daily_task.dart';

class UpcomingTasksList extends StatelessWidget {
  final List<DailyTask> tasks;
  const UpcomingTasksList({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Card(
        elevation: 0,
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: Text("No upcoming tasks for this day.")),
        ),
      );
    }
    return Column(
      children: tasks.map((task) => _UpcomingTaskCard(task: task)).toList(),
    );
  }
}

class _UpcomingTaskCard extends StatelessWidget {
  final DailyTask task;
  const _UpcomingTaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final gradients = isDarkMode
        ? HomeScreenData.darkCardGradients
        : HomeScreenData.lightCardGradients;
    final gradient = gradients[task.gradientIndex % gradients.length];
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(gradient: gradient),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.priority.name.toUpperCase(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: textColor.withOpacity(0.7),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
