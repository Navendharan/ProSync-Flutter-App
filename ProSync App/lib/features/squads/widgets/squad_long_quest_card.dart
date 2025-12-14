import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/home/home_screen_data.dart';
import 'package:prosync/features/quests/models/task_enums.dart';
import 'package:prosync/features/quests/screens/pomodoro_screen.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';

class SquadLongQuestCard extends StatefulWidget {
  final SquadLongQuest quest;
  final Squad squad;
  final int index;
  const SquadLongQuestCard(
      {super.key,
      required this.quest,
      required this.squad,
      required this.index});

  @override
  State<SquadLongQuestCard> createState() => _SquadLongQuestCardState();
}

class _SquadLongQuestCardState extends State<SquadLongQuestCard> {
  bool _isExpanded = false;

  Future<String?> _showNameInputDialog(
      BuildContext context, String title) async {
    final nameController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Navigator.of(context).pop(nameController.text);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Color _hexToColor(String code) {
    try {
      return Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
    } catch (e) {
      return Colors.deepPurple;
    }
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
              title: const Text('Edit Name'),
              onTap: () {
                Navigator.pop(context);
                _showEditNameDialog();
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
                    title: const Text('Delete Long Quest?'),
                    content: const Text(
                        'Are you sure you want to delete this entire quest and all its contents? This action cannot be undone.'),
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
                  squadProvider.deleteSquadLongQuest(
                      widget.squad.id, widget.quest.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNameDialog() {
    final nameController = TextEditingController(text: widget.quest.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Goal Name'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Goal Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                context.read<SquadProvider>().updateSquadLongQuestName(
                    widget.squad.id,
                    widget.quest.id,
                    nameController.text.trim());
                Navigator.of(context).pop();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final secondaryTextColor = isDarkMode ? Colors.white70 : Colors.black54;
    final progressTrackColor = isDarkMode ? Colors.white24 : Colors.black12;

    // --- FIX: Use vibrant gradients from HomeScreenData ---
    final gradient = isDarkMode
        ? HomeScreenData.darkCardGradients[
            widget.index % HomeScreenData.darkCardGradients.length]
        : HomeScreenData.lightCardGradients[
            widget.index % HomeScreenData.lightCardGradients.length];

    // --- FIX: Keep the solid color for the progress bar ---
    final questColor = _hexToColor(widget.quest.color);

    final chapterCount = widget.quest.chapters.length;
    final chapterText =
        chapterCount == 1 ? '1 Chapter' : '$chapterCount Chapters';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.2),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        onLongPress: _showActions,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(gradient: gradient),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: widget.quest.progress,
                          strokeWidth: 6,
                          backgroundColor: progressTrackColor,
                          // --- FIX: Use solid quest color for progress ---
                          valueColor: AlwaysStoppedAnimation<Color>(questColor),
                        ),
                        Center(
                          child: Text(
                            '${(widget.quest.progress * 100).toInt()}%',
                            style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold, color: textColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.quest.name,
                            style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold, color: textColor)),
                        Text(chapterText,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: secondaryTextColor)),
                      ],
                    ),
                  ),
                  Icon(_isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: textColor),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _isExpanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.quest.details.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Text(
                                  widget.quest.details,
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(color: secondaryTextColor),
                                ),
                              ),
                            ...widget.quest.chapters.map(
                              (chapter) => _SquadChapterListItem(
                                chapter: chapter,
                                quest: widget.quest,
                                squadId: widget.squad.id,
                                showNameDialog: _showNameInputDialog,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _AddButton(
                                label: 'Add New Chapter',
                                textColor: textColor,
                                textStyle: theme.textTheme.titleMedium,
                                onPressed: () async {
                                  final name = await _showNameInputDialog(
                                      context, 'New Chapter Name');
                                  if (name != null && context.mounted) {
                                    context
                                        .read<SquadProvider>()
                                        .addChapterToSquadLongQuest(
                                          widget.squad.id,
                                          widget.quest,
                                          name,
                                        );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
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

class _SquadChapterListItem extends StatelessWidget {
  final SquadChapter chapter;
  final SquadLongQuest quest;
  final String squadId;
  final Future<String?> Function(BuildContext, String) showNameDialog;

  const _SquadChapterListItem(
      {required this.chapter,
      required this.quest,
      required this.squadId,
      required this.showNameDialog});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 4.0),
      decoration: BoxDecoration(
        color: textColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapter.name,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold, color: textColor),
          ),
          ...chapter.topics.map((topic) => _SquadTopicListItem(
              topic: topic,
              quest: quest,
              squadId: squadId,
              showNameDialog: showNameDialog)),
          Align(
            alignment: Alignment.centerLeft,
            child: _AddButton(
              label: 'Add New Topic',
              textColor: textColor,
              textStyle: theme.textTheme.bodyLarge?.copyWith(fontSize: 12.8),
              onPressed: () async {
                final name = await showNameDialog(context, 'New Topic Name');
                if (name != null && context.mounted) {
                  context.read<SquadProvider>().addTopicToSquadChapter(
                        squadId,
                        quest,
                        chapter,
                        name,
                      );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SquadTopicListItem extends StatefulWidget {
  final SquadTopic topic;
  final SquadLongQuest quest;
  final String squadId;
  final Future<String?> Function(BuildContext, String) showNameDialog;

  const _SquadTopicListItem(
      {required this.topic,
      required this.quest,
      required this.squadId,
      required this.showNameDialog});

  @override
  State<_SquadTopicListItem> createState() => _SquadTopicListItemState();
}

class _SquadTopicListItemState extends State<_SquadTopicListItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final squadProvider = context.read<SquadProvider>();

    return Container(
      margin: const EdgeInsets.only(left: 8.0, top: 8.0, bottom: 4.0),
      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    widget.topic.isDone
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: widget.topic.isDone
                        ? (isDarkMode ? Colors.white : theme.primaryColor)
                        : theme.disabledColor,
                  ),
                  onPressed: () => squadProvider.toggleSquadTopic(
                      widget.squadId, widget.quest, widget.topic),
                ),
                Expanded(
                    child: Text(widget.topic.title,
                        style: TextStyle(color: textColor))),
                if (!widget.topic.isDone)
                  _StatefulTimerControls(
                    taskName: widget.topic.title,
                    textColor: textColor,
                    onStop: () {
                      if (!widget.topic.isDone) {
                        squadProvider.toggleSquadTopic(
                            widget.squadId, widget.quest, widget.topic);
                      }
                    },
                  ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? Padding(
                    padding: const EdgeInsets.only(left: 32.0, top: 8.0),
                    child: Column(
                      children: [
                        ...widget.topic.units.map(
                          (unit) => _SquadUnitListItem(
                              unit: unit,
                              quest: widget.quest,
                              squadId: widget.squadId),
                        ),
                        Center(
                          child: _AddButton(
                            label: 'Add New Unit',
                            textColor: textColor,
                            textStyle: theme.textTheme.bodyMedium,
                            onPressed: () async {
                              final name = await widget.showNameDialog(
                                  context, 'New Unit Name');
                              if (name != null && context.mounted) {
                                squadProvider.addUnitToSquadTopic(
                                    widget.squadId,
                                    widget.quest,
                                    widget.topic,
                                    name);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _SquadUnitListItem extends StatelessWidget {
  final SquadUnit unit;
  final SquadLongQuest quest;
  final String squadId;
  const _SquadUnitListItem(
      {required this.unit, required this.quest, required this.squadId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor =
        theme.brightness == Brightness.dark ? Colors.white : Colors.black87;
    final questProvider = context.read<SquadProvider>();

    return InkWell(
      onTap: () {
        questProvider.toggleSquadUnit(squadId, quest, unit);
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: textColor.withOpacity(0.7), width: 2),
                color: unit.isDone
                    ? textColor.withOpacity(0.7)
                    : Colors.transparent,
              ),
              child: unit.isDone
                  ? Icon(Icons.check, size: 14, color: theme.cardColor)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                unit.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  decoration: unit.isDone
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ),
            if (!unit.isDone)
              _StatefulTimerControls(
                size: ControlSize.small,
                taskName: unit.title,
                textColor: textColor,
                onStop: () {
                  if (!unit.isDone) {
                    questProvider.toggleSquadUnit(squadId, quest, unit);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color textColor;
  final TextStyle? textStyle;

  const _AddButton({
    required this.label,
    required this.onPressed,
    required this.textColor,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.only(top: 8.0, bottom: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: textColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: textColor, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: textStyle?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ) ??
                  TextStyle(color: textColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

enum ControlSize { regular, small }

class _StatefulTimerControls extends StatefulWidget {
  final String taskName;
  final Color textColor;
  final VoidCallback? onStop;
  final ControlSize size;

  const _StatefulTimerControls({
    required this.taskName,
    required this.textColor,
    this.onStop,
    this.size = ControlSize.regular,
  });

  @override
  State<_StatefulTimerControls> createState() => _StatefulTimerControlsState();
}

class _StatefulTimerControlsState extends State<_StatefulTimerControls> {
  TimerState _timerState = TimerState.stopped;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final double focusHeight = widget.size == ControlSize.regular ? 30 : 24;
    final double focusFontSize = widget.size == ControlSize.regular ? 12 : 10;
    final double buttonRadius = widget.size == ControlSize.regular ? 12 : 10;

    Widget playPauseButton;
    if (_timerState == TimerState.playing) {
      playPauseButton = _TimerButton(
        icon: Icons.pause,
        onPressed: () => setState(() => _timerState = TimerState.paused),
        textColor: widget.textColor,
        size: widget.size,
      );
    } else {
      playPauseButton = _TimerButton(
        icon: Icons.play_arrow,
        onPressed: () => setState(() => _timerState = TimerState.playing),
        textColor: widget.textColor,
        size: widget.size,
      );
    }

    Widget? stopButton;
    if (_timerState != TimerState.stopped) {
      stopButton = _TimerButton(
        icon: Icons.stop,
        onPressed: () {
          widget.onStop?.call();
          setState(() => _timerState = TimerState.stopped);
        },
        textColor: widget.textColor,
        size: widget.size,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            playPauseButton,
            if (stopButton != null) ...[const SizedBox(width: 4), stopButton],
          ],
        ),
        if (_timerState != TimerState.stopped &&
            widget.size == ControlSize.regular)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: SizedBox(
              height: focusHeight,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(buttonRadius),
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
                        ?.copyWith(fontSize: focusFontSize)),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PomodoroScreen(taskName: widget.taskName),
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
  final ControlSize size;

  const _TimerButton({
    required this.icon,
    required this.onPressed,
    required this.textColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final double radius = size == ControlSize.regular ? 18 : 14;
    final double iconSize = size == ControlSize.regular ? 22 : 18;

    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: textColor.withOpacity(0.2),
          foregroundColor: textColor,
          elevation: 2,
        ),
        child: Icon(icon, size: iconSize),
      ),
    );
  }
}
