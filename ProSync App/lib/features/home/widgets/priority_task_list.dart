import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/quests/models/daily_task.dart';
import 'package:prosync/features/quests/providers/daily_task_provider.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';

import '../home_screen_data.dart';

// This widget is a reusable, interactive list for displaying tasks.
class InteractiveTaskList extends StatefulWidget {
  final List<DailyTask> tasks;
  const InteractiveTaskList({super.key, required this.tasks});

  @override
  State<InteractiveTaskList> createState() => _InteractiveTaskListState();
}

class _InteractiveTaskListState extends State<InteractiveTaskList>
    with TickerProviderStateMixin {
  int? _activeIndex;
  final Map<String, AnimationController> _dragControllers = {};
  List<DailyTask> _tasks = [];

  @override
  void initState() {
    super.initState();
    _updateTasks(widget.tasks);
  }

  // Ensures the list updates if the input tasks change (e.g., date selection).
  @override
  void didUpdateWidget(covariant InteractiveTaskList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.tasks, oldWidget.tasks)) {
      _updateTasks(widget.tasks);
    }
  }

  void _updateTasks(List<DailyTask> newTasks) {
    setState(() {
      _tasks = List.from(newTasks);
      _setupControllers();
    });
  }

  // Manages animation controllers for the swipe gestures.
  void _setupControllers() {
    final newIds = _tasks.map((t) => t.id).toSet();
    _dragControllers.removeWhere((id, controller) {
      if (!newIds.contains(id)) {
        controller.dispose();
        return true;
      }
      return false;
    });

    for (var task in _tasks) {
      if (!_dragControllers.containsKey(task.id)) {
        _dragControllers[task.id] = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
          lowerBound: -1.0,
          upperBound: 1.0,
          value: 0.0,
        );
      }
    }

    _activeIndex = _tasks.isNotEmpty ? _tasks.length - 1 : null;
  }

  @override
  void dispose() {
    for (var controller in _dragControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Handles tapping a card to expand or collapse it.
  void _onCardTapped(int index) {
    setState(() {
      _activeIndex = (_activeIndex == index) ? _tasks.length - 1 : index;
    });
  }

  // Moves a card to the back of the stack after it's been swiped.
  void _onCardReordered(DailyTask task) {
    setState(() {
      _tasks.remove(task);
      _tasks.insert(0, task);
      _activeIndex = _tasks.length - 1;
      _dragControllers[task.id]?.value = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final gradients = isDarkMode
        ? HomeScreenData.darkCardGradients
        : HomeScreenData.lightCardGradients;

    if (_tasks.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            "You're all caught up!",
            style: TextStyle(fontSize: 16, color: theme.hintColor),
          ),
        ),
      );
    }

    const double cardHeight = 180.0;
    const double collapsedHeight = 40.0;
    final stackHeight = (_tasks.length - 1) * collapsedHeight + cardHeight;

    return SizedBox(
      height: stackHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(_tasks.length, (index) {
          final task = _tasks[index];
          final bool isActive = _activeIndex == index;
          final controller = _dragControllers[task.id];
          final gradient = gradients[task.gradientIndex % gradients.length];

          if (controller == null) return const SizedBox.shrink();

          double topPosition = index * collapsedHeight;
          if (_activeIndex != null && index > _activeIndex!) {
            topPosition = (index - 1) * collapsedHeight + cardHeight;
          }

          final scale = 1.0 - (_tasks.length - 1 - index) * 0.04;

          return AnimatedPositioned(
            key: ValueKey(task.id),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            top: topPosition,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _onCardTapped(index),
              onHorizontalDragUpdate: (details) {
                controller.value += details.primaryDelta! /
                    (MediaQuery.of(context).size.width / 2);
              },
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity!;
                if (controller.value.abs() > 0.5 || velocity.abs() > 500) {
                  controller
                      .animateTo(controller.value.sign, curve: Curves.easeOut)
                      .whenComplete(() => _onCardReordered(task));
                } else {
                  controller.animateTo(0.0, curve: Curves.easeOut);
                }
              },
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                        controller.value * MediaQuery.of(context).size.width,
                        0),
                    child: child,
                  );
                },
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 400),
                  scale: scale,
                  child: _InteractiveTaskCard(
                    task: task,
                    isExpanded: isActive,
                    gradient: gradient,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InteractiveTaskCard extends StatelessWidget {
  final DailyTask task;
  final bool isExpanded;
  final Gradient gradient;

  const _InteractiveTaskCard({
    required this.task,
    required this.isExpanded,
    required this.gradient,
  });

  String _formatDuration(Duration duration) {
    if (duration.inMinutes == 0) return '';
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    return "${twoDigits(duration.inHours)}h ${twoDigitMinutes}m";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final subtextColor = isDarkMode ? Colors.white70 : Colors.black54;

    return SizedBox(
      height: 180,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: gradient,
          border: Border.all(
            color: isDarkMode
                ? Colors.white.withOpacity(0.8)
                : Colors.grey.shade400,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.5)
                  : Colors.grey.shade300,
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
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
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  _buildDetailChips(context, task, textColor),
                  const SizedBox(height: 8),
                  // --- FIX: Wrapped the details section in an Expanded widget ---
                  Expanded(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: isExpanded ? 1.0 : 0.0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (task.details.isNotEmpty)
                            // --- FIX: Wrapped the Text widget in a Flexible widget ---
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Text(
                                  task.details,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: subtextColor,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                if (task.isSquadQuest) {
                  Provider.of<SquadProvider>(context, listen: false)
                      .toggleSharedQuestStatus(
                          task.squadId!, task.originalQuestId!);
                } else {
                  Provider.of<DailyTaskProvider>(context, listen: false)
                      .toggleTaskStatus(task.id);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: textColor,
                    width: 2,
                  ),
                  color: task.isDone ? textColor : Colors.transparent,
                ),
                child: task.isDone
                    ? Icon(
                        Icons.check,
                        size: 20,
                        color: (gradient as LinearGradient).colors.first,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChips(
      BuildContext context, DailyTask task, Color textColor) {
    final date = task.dueDate;
    final formattedTime = _formatDuration(task.estimatedTime);

    final chips = <Widget>[
      if (formattedTime.isNotEmpty)
        _InfoChip(
          icon: Icons.timer_outlined,
          text: formattedTime,
          textColor: textColor,
        ),
      if (date != null)
        _InfoChip(
          icon: Icons.calendar_today_outlined,
          text: DateFormat('MMM d').format(date),
          textColor: textColor,
        ),
      ...task.tags.take(2).map((tag) => _InfoChip(
            icon: Icons.tag,
            text: tag,
            textColor: textColor,
          ))
    ];

    return Wrap(
      spacing: 6.0,
      runSpacing: 4.0,
      children: chips,
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color textColor;
  final Color? backgroundColor;

  const _InfoChip({
    required this.icon,
    required this.text,
    required this.textColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? textColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor.withOpacity(0.7), size: 12),
          const SizedBox(width: 4),
          Text(
            text.capitalize(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w500,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
