import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/app/providers/calendar_provider.dart';
import 'package:prosync/app/widgets/custom_calendar.dart';
import 'package:prosync/features/home/home_screen_data.dart';
import 'package:prosync/features/quests/screens/pomodoro_screen.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import '../models/daily_task.dart';
import '../providers/daily_task_provider.dart';
import 'package:prosync/features/quests/models/task_enums.dart'; // --- FIX: Added correct import

class DailyTasksView extends StatelessWidget {
  final Set<String> selectedTaskIds;
  final Function(String) onToggleSelection;
  final bool isSelectionMode;

  const DailyTasksView({
    super.key,
    required this.selectedTaskIds,
    required this.onToggleSelection,
    required this.isSelectionMode,
  });

  @override
  Widget build(BuildContext context) {
    final selectedDay = context.watch<CalendarProvider>().selectedDay;
    final taskProvider = context.watch<DailyTaskProvider>();
    final tasks = taskProvider.tasksForDay(selectedDay);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final gradients = isDarkMode
        ? HomeScreenData.darkCardGradients
        : HomeScreenData.lightCardGradients;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: CustomCalendar(),
        ),
        Expanded(
          child: tasks.isEmpty
              ? const Center(
                  child: Text(
                    'No tasks for this day.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 100.0),
                  itemCount: tasks.length,
                  onReorderStart: (index) {
                    if (!isSelectionMode) {
                      onToggleSelection(tasks[index].id);
                    }
                  },
                  onReorder: (oldIndex, newIndex) {
                    taskProvider.reorderTasks(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final gradient =
                        gradients[task.gradientIndex % gradients.length];
                    final isSelected = selectedTaskIds.contains(task.id);
                    return _TaskItem(
                      key: ValueKey(task.id),
                      task: task,
                      gradient: gradient,
                      isSelected: isSelected,
                      isSelectionMode: isSelectionMode,
                      onToggleSelection: () => onToggleSelection(task.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TaskItem extends StatefulWidget {
  final DailyTask task;
  final Gradient gradient;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onToggleSelection;

  const _TaskItem(
      {super.key,
      required this.task,
      required this.gradient,
      required this.isSelected,
      required this.isSelectionMode,
      required this.onToggleSelection});

  @override
  State<_TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<_TaskItem> with TickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _liftController;

  @override
  void initState() {
    super.initState();
    _liftController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void didUpdateWidget(covariant _TaskItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _liftController.forward();
      } else {
        _liftController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _liftController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    if (duration.inMinutes == 0) return '';
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    return "${twoDigits(duration.inHours)}h ${twoDigitMinutes}m";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkGradient = theme.brightness == Brightness.dark;
    final textColor = isDarkGradient ? Colors.white : Colors.black87;
    final strikethroughColor = isDarkGradient
        ? Colors.white.withOpacity(0.8)
        : Colors.black.withOpacity(0.6);
    final liftAnimation =
        CurvedAnimation(parent: _liftController, curve: Curves.easeInOut);

    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.03).animate(liftAnimation),
      child: AnimatedBuilder(
        animation: liftAnimation,
        builder: (context, child) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 4.0 + (liftAnimation.value * 8.0),
            shadowColor:
                Colors.black.withOpacity(0.3 + (liftAnimation.value * 0.2)),
            clipBehavior: Clip.antiAlias,
            child: child,
          );
        },
        child: GestureDetector(
          onTap: widget.isSelectionMode
              ? widget.onToggleSelection
              : () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: widget.gradient,
              border: widget.isSelected
                  ? Border.all(color: theme.colorScheme.primary, width: 3)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        if (widget.task.isSquadQuest) {
                          context.read<SquadProvider>().toggleSharedQuestStatus(
                              widget.task.squadId!,
                              widget.task.originalQuestId!);
                        } else {
                          context
                              .read<DailyTaskProvider>()
                              .toggleTaskStatus(widget.task.id);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: textColor, width: 2),
                          color: widget.task.isDone
                              ? textColor
                              : Colors.transparent,
                        ),
                        child: widget.task.isDone
                            ? Icon(
                                Icons.check,
                                size: 16,
                                color: (widget.gradient as LinearGradient)
                                    .colors
                                    .first,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.task.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: textColor
                              .withOpacity(widget.task.isDone ? 0.7 : 1.0),
                          fontWeight: FontWeight.bold,
                          decoration: widget.task.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationThickness: 2.5,
                          decorationColor: strikethroughColor,
                        ),
                      ),
                    ),
                    if (!widget.task.isDone) ...[
                      const SizedBox(width: 8),
                      _TimerControls(task: widget.task, textColor: textColor),
                    ]
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _isExpanded
                      ? _TaskDetails(
                          task: widget.task,
                          formatDuration: _formatDuration,
                          textColor: textColor,
                        )
                      : _CondensedInfo(
                          task: widget.task,
                          formatDuration: _formatDuration,
                          textColor: textColor,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CondensedInfo extends StatelessWidget {
  final DailyTask task;
  final String Function(Duration) formatDuration;
  final Color textColor;
  const _CondensedInfo({
    required this.task,
    required this.formatDuration,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final date = task.dueDate;
    final formattedTime = formatDuration(task.estimatedTime);
    final today = DateTime.now();
    final isOverdue =
        task.dueDate != null && task.dueDate!.isBefore(today) && !task.isDone;

    final chips = <Widget>[
      if (task.squadName != null)
        _InfoChip(
          icon: Icons.groups,
          text: task.squadName!,
          textColor: textColor,
        ),
      if (formattedTime.isNotEmpty)
        _InfoChip(
          icon: Icons.timer_outlined,
          text: formattedTime,
          textColor: textColor,
        ),
      _InfoChip(
        icon: Icons.flag_outlined,
        text: task.priority.name,
        textColor: textColor,
      ),
      if (isOverdue)
        _InfoChip(
          icon: Icons.error_outline,
          text: 'Due ${DateFormat('MMM d').format(date!)}',
          textColor: Colors.white,
          backgroundColor: Colors.redAccent.withOpacity(0.8),
        )
      else if (date != null)
        _InfoChip(
          icon: Icons.calendar_today_outlined,
          text: DateFormat('MMM d').format(date),
          textColor: textColor,
        ),
      ...task.tags.map((tag) => _InfoChip(
            icon: Icons.tag,
            text: tag,
            textColor: textColor,
          ))
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: SizedBox(
        height: 32,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: chips.length,
          itemBuilder: (context, index) => chips[index],
          separatorBuilder: (context, index) => const SizedBox(width: 8),
        ),
      ),
    );
  }
}

class _TaskDetails extends StatelessWidget {
  final DailyTask task;
  final String Function(Duration) formatDuration;
  final Color textColor;
  const _TaskDetails({
    required this.task,
    required this.formatDuration,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final date = task.dueDate;
    final formattedTime = formatDuration(task.estimatedTime);
    final today = DateTime.now();
    final isOverdue =
        task.dueDate != null && task.dueDate!.isBefore(today) && !task.isDone;

    final chips = <Widget>[
      if (formattedTime.isNotEmpty)
        _InfoChip(
          icon: Icons.timer_outlined,
          text: formattedTime,
          textColor: textColor,
        ),
      _InfoChip(
        icon: Icons.flag_outlined,
        text: task.priority.name,
        textColor: textColor,
      ),
      if (isOverdue)
        _InfoChip(
          icon: Icons.error_outline,
          text: 'Due ${DateFormat('MMM d').format(date!)}',
          textColor: Colors.white,
          backgroundColor: Colors.redAccent.withOpacity(0.8),
        )
      else if (date != null)
        _InfoChip(
          icon: Icons.calendar_today_outlined,
          text: DateFormat('MMM d').format(date),
          textColor: textColor,
        ),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (task.squadName != null) ...[
            _DetailSection(
              title: 'Squad',
              content: task.squadName!,
              textColor: textColor,
            ),
            const SizedBox(height: 16)
          ],
          if (task.details.isNotEmpty) ...[
            _DetailSection(
              title: 'Details',
              content: task.details,
              textColor: textColor,
            ),
            const SizedBox(height: 16),
          ],
          if (task.tags.isNotEmpty) ...[
            _DetailSection(
              title: 'Tags',
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: task.tags.map((tag) {
                  return _InfoChip(
                    icon: Icons.tag,
                    text: tag,
                    textColor: textColor,
                  );
                }).toList(),
              ),
              textColor: textColor,
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              itemBuilder: (context, index) => chips[index],
              separatorBuilder: (context, index) => const SizedBox(width: 8),
            ),
          )
        ],
      ),
    );
  }
}

class _TimerControls extends StatefulWidget {
  final DailyTask task;
  final Color textColor;
  const _TimerControls({required this.task, required this.textColor});

  @override
  State<_TimerControls> createState() => _TimerControlsState();
}

class _TimerControlsState extends State<_TimerControls> {
  late TimerState _timerState;

  @override
  void initState() {
    super.initState();
    _timerState = widget.task.timerState;
  }

  @override
  void didUpdateWidget(covariant _TimerControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.timerState != oldWidget.task.timerState) {
      setState(() {
        _timerState = widget.task.timerState;
      });
    }
  }

  void _setTimerState(TimerState state) {
    if (widget.task.isSquadQuest) {
      context.read<SquadProvider>().setQuestTimerState(
          widget.task.squadId!, widget.task.originalQuestId!, state);
    } else {
      context.read<DailyTaskProvider>().setTimerState(widget.task.id, state);
    }
    setState(() => _timerState = state);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget playPauseButton;
    if (_timerState == TimerState.playing) {
      playPauseButton = _TimerButton(
        icon: Icons.pause,
        onPressed: () => _setTimerState(TimerState.paused),
        textColor: widget.textColor,
      );
    } else {
      playPauseButton = _TimerButton(
        icon: Icons.play_arrow,
        onPressed: () => _setTimerState(TimerState.playing),
        textColor: widget.textColor,
      );
    }

    Widget? stopButton;
    if (_timerState != TimerState.stopped) {
      stopButton = _TimerButton(
        icon: Icons.stop,
        onPressed: () => _setTimerState(TimerState.stopped),
        textColor: widget.textColor,
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            playPauseButton,
            if (stopButton != null) ...[
              const SizedBox(width: 4),
              stopButton,
            ],
          ],
        ),
        if (_timerState != TimerState.stopped)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: SizedBox(
              height: 30,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ).copyWith(
                  backgroundColor: MaterialStateProperty.resolveWith<Color?>(
                      (states) => isDark
                          ? Colors.white.withOpacity(0.3)
                          : Theme.of(context).colorScheme.primary),
                  foregroundColor: MaterialStateProperty.resolveWith<Color?>(
                      (states) => isDark
                          ? Colors.black
                          : Theme.of(context).colorScheme.onPrimary),
                ),
                child: Text('Focus',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontSize: 12)),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PomodoroScreen(taskName: widget.task.name),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _TimerButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color textColor;
  const _TimerButton({
    required this.icon,
    required this.onPressed,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: textColor.withOpacity(0.2),
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 22,
        icon: Icon(icon, color: textColor),
        onPressed: onPressed,
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final String? content;
  final Widget? child;
  final Color textColor;
  const _DetailSection({
    required this.title,
    this.content,
    this.child,
    required this.textColor,
  }) : assert(content != null || child != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: textColor, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        if (content != null)
          Text(
            content!.isEmpty ? 'No details' : content!,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: textColor.withOpacity(0.7)),
          ),
        if (child != null) child!,
      ],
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? textColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 14),
          const SizedBox(width: 4),
          Text(
            text.capitalize(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: textColor,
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
