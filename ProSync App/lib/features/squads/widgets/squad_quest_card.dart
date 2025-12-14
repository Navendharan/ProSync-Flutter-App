import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/home/home_screen_data.dart';
import 'package:prosync/features/quests/models/task_enums.dart';
import 'package:prosync/features/quests/screens/pomodoro_screen.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/squads/screens/edit_shared_quest_screen.dart';

class SquadQuestCard extends StatefulWidget {
  final SharedQuest quest;
  final Squad squad;
  final int index;

  const SquadQuestCard({
    super.key,
    required this.quest,
    required this.squad,
    required this.index,
  });

  @override
  State<SquadQuestCard> createState() => _SquadQuestCardState();
}

class _SquadQuestCardState extends State<SquadQuestCard> {
  bool _isExpanded = false;
  bool _showTimerControls = false;

  String _formatDuration(Duration duration) {
    if (duration.inMinutes == 0) return '';
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    return "${twoDigits(duration.inHours)}h ${twoDigitMinutes}m";
  }

  void _showActions() {
    final squadProvider = context.read<SquadProvider>();
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EditSharedQuestScreen(
                      quest: widget.quest,
                      squad: widget.squad,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Quest?'),
                    content: const Text(
                        'Are you sure you want to delete this quest? This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  squadProvider.deleteSharedQuest(
                      widget.squad.id, widget.quest.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final squadProvider = context.read<SquadProvider>();
    final isDarkMode = theme.brightness == Brightness.dark;
    final gradients = isDarkMode
        ? HomeScreenData.darkCardGradients
        : HomeScreenData.lightCardGradients;
    final gradient = gradients[widget.quest.gradientIndex % gradients.length];
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final strikethroughColor = isDarkMode
        ? Colors.white.withOpacity(0.8)
        : Colors.black.withOpacity(0.6);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.2),
      clipBehavior: Clip.antiAlias,
      child: GestureDetector(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        onLongPress: _showActions,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(gradient: gradient),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => squadProvider.toggleSharedQuestStatus(
                        widget.squad.id, widget.quest.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: textColor, width: 2),
                        color: widget.quest.isDone
                            ? textColor
                            : Colors.transparent,
                      ),
                      child: widget.quest.isDone
                          ? Icon(Icons.check,
                              size: 16,
                              color: (gradient as LinearGradient).colors.first)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.quest.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: textColor
                                .withOpacity(widget.quest.isDone ? 0.7 : 1.0),
                            fontWeight: FontWeight.bold,
                            decoration: widget.quest.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationThickness: 2.5,
                            decorationColor: strikethroughColor,
                          ),
                        ),
                        if (!_isExpanded) const SizedBox(height: 8),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: _isExpanded
                              ? const SizedBox.shrink()
                              : _CondensedInfo(
                                  quest: widget.quest,
                                  formatDuration: _formatDuration,
                                  textColor: textColor,
                                ),
                        )
                      ],
                    ),
                  ),
                  if (!widget.quest.isDone) ...[
                    const SizedBox(width: 8),
                    _TimerControls(
                      quest: widget.quest,
                      squadId: widget.squad.id,
                      textColor: textColor,
                      showControls: _showTimerControls,
                      onToggleControls: () => setState(
                          () => _showTimerControls = !_showTimerControls),
                    ),
                  ]
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _isExpanded
                    ? _TaskDetails(
                        quest: widget.quest,
                        formatDuration: _formatDuration,
                        textColor: textColor,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CondensedInfo extends StatelessWidget {
  final SharedQuest quest;
  final String Function(Duration) formatDuration;
  final Color textColor;
  const _CondensedInfo({
    required this.quest,
    required this.formatDuration,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final date = quest.dueDate;
    final formattedTime = formatDuration(quest.estimatedTime);
    final today = DateTime.now();
    final isOverdue = quest.dueDate != null &&
        quest.dueDate!.isBefore(today) &&
        !quest.isDone;

    final chips = <Widget>[
      if (formattedTime.isNotEmpty)
        _InfoChip(
          icon: Icons.timer_outlined,
          text: formattedTime,
          textColor: textColor,
        ),
      _InfoChip(
        icon: Icons.flag_outlined,
        text: quest.priority.name,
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
      ...quest.tags.map((tag) => _InfoChip(
            icon: Icons.tag,
            text: tag,
            textColor: textColor,
          ))
    ];

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: chips.length,
        itemBuilder: (context, index) => chips[index],
        separatorBuilder: (context, index) => const SizedBox(width: 8),
      ),
    );
  }
}

class _TaskDetails extends StatelessWidget {
  final SharedQuest quest;
  final String Function(Duration) formatDuration;
  final Color textColor;
  const _TaskDetails({
    required this.quest,
    required this.formatDuration,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quest.details.isNotEmpty) ...[
            _DetailSection(
              title: 'Details',
              content: quest.details,
              textColor: textColor,
            ),
            const SizedBox(height: 16),
          ],
          if (quest.tags.isNotEmpty) ...[
            _DetailSection(
              title: 'Tags',
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: quest.tags.map((tag) {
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
          _DetailSection(
            title: 'Assignees',
            child: Wrap(
              spacing: 8,
              children: quest.assignees.map((id) {
                final user = context.read<SquadProvider>().getUserById(id);
                return Chip(
                  avatar: CircleAvatar(
                      backgroundColor: user?.color,
                      child: Text(user?.initials ?? '?')),
                  label: Text(user?.name ?? '...'),
                );
              }).toList(),
            ),
            textColor: textColor,
          ),
          const SizedBox(height: 16),
          _CondensedInfo(
            quest: quest,
            formatDuration: formatDuration,
            textColor: textColor,
          )
        ],
      ),
    );
  }
}

class _TimerControls extends StatelessWidget {
  final SharedQuest quest;
  final String squadId;
  final Color textColor;
  final bool showControls;
  final VoidCallback onToggleControls;

  const _TimerControls({
    required this.quest,
    required this.squadId,
    required this.textColor,
    required this.showControls,
    required this.onToggleControls,
  });

  @override
  Widget build(BuildContext context) {
    final squadProvider = context.read<SquadProvider>();

    if (showControls) {
      return Column(
        children: [
          Row(
            children: [
              _TimerButton(
                icon: quest.timerState == TimerState.playing
                    ? Icons.pause
                    : Icons.play_arrow,
                onPressed: () {
                  final newState = quest.timerState == TimerState.playing
                      ? TimerState.paused
                      : TimerState.playing;
                  squadProvider.setQuestTimerState(squadId, quest.id, newState);
                },
                textColor: textColor,
              ),
              const SizedBox(width: 4),
              _TimerButton(
                icon: Icons.stop,
                onPressed: () {
                  squadProvider.setQuestTimerState(
                      squadId, quest.id, TimerState.stopped);
                  onToggleControls();
                },
                textColor: textColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 30,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Focus',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontSize: 12)),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PomodoroScreen(taskName: quest.title),
              )),
            ),
          )
        ],
      );
    }

    return _TimerButton(
      icon: Icons.play_arrow,
      onPressed: onToggleControls,
      textColor: textColor,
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
