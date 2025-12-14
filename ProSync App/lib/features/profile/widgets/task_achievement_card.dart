import 'package:flutter/material.dart';

class TaskAchievementCard extends StatelessWidget {
  final int completedTasks;

  const TaskAchievementCard({
    super.key,
    required this.completedTasks,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const milestoneSize = 50;

    // Determine if the current count is a milestone
    final bool isMilestone =
        completedTasks > 0 && completedTasks % milestoneSize == 0;

    // Calculate the progress towards the *next* milestone
    final double progress = (completedTasks % milestoneSize) / milestoneSize;

    // Define the color for the filling effect
    final Color fillColor = theme.colorScheme.primary;

    // --- STYLING ---
    // Special text style for milestone numbers (e.g., 50, 100)
    final milestoneTextStyle = theme.textTheme.headlineMedium?.copyWith(
      color: Colors.red,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
    );

    // Standard text style for regular numbers
    final countTextStyle = theme.textTheme.headlineMedium?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.bold,
    );

    // --- LOGIC FOR DISPLAYED WIDGET ---
    Widget countWidget;

    // If it's a milestone, show the total number in the special style
    if (isMilestone) {
      countWidget = Text(
        completedTasks.toString(),
        style: milestoneTextStyle,
      );
    } else {
      // Otherwise, show the progress towards the next milestone
      countWidget = Text(
        (completedTasks % milestoneSize).toString(),
        style: countTextStyle,
      );
    }

    return SizedBox(
      width: 90,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The filling "water" effect from the bottom
            Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: isMilestone ? 1.0 : progress,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        fillColor.withOpacity(0.5),
                        fillColor,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
            ),
            // The main content, centered vertically and horizontally
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // The number (either milestone or regular)
                  countWidget,
                  const SizedBox(height: 4),
                  // The "Tasks" label
                  Text(
                    'Tasks',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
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

