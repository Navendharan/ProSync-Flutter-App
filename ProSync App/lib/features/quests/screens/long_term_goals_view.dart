import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/home/home_screen_data.dart';
import 'package:prosync/features/quests/providers/quest_provider.dart';
import '../models/quest_models.dart';
import 'pomodoro_screen.dart';

enum ControlSize { regular, small }

class LongTermGoalsView extends StatelessWidget {
  final Set<String> selectedQuestIds;
  final Function(String) onToggleSelection;
  final bool isSelectionMode;

  const LongTermGoalsView({
    super.key,
    required this.selectedQuestIds,
    required this.onToggleSelection,
    required this.isSelectionMode,
  });

  @override
  Widget build(BuildContext context) {
    final questProvider = Provider.of<QuestProvider>(context);
    final quests = questProvider.quests;

    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: quests.length,
      onReorderStart: (index) {
        if (!isSelectionMode) {
          onToggleSelection(quests[index].id);
        }
      },
      onReorder: (oldIndex, newIndex) {
        questProvider.reorderQuests(oldIndex, newIndex);
      },
      footer: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Add New Goal'),
          onPressed: () => questProvider.addQuest('New Goal'),
        ),
      ),
      itemBuilder: (context, index) {
        final quest = quests[index];
        final isSelected = selectedQuestIds.contains(quest.id);

        return _SubjectCard(
          key: ValueKey(quest.id),
          quest: quest,
          index: index,
          isSelected: isSelected,
          isSelectionMode: isSelectionMode,
          onToggleSelection: () => onToggleSelection(quest.id),
        );
      },
    );
  }
}

class _SubjectCard extends StatefulWidget {
  final Quest quest;
  final int index;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onToggleSelection;

  const _SubjectCard(
      {super.key,
      required this.quest,
      required this.index,
      required this.isSelected,
      required this.isSelectionMode,
      required this.onToggleSelection});

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard>
    with TickerProviderStateMixin {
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
  void didUpdateWidget(covariant _SubjectCard oldWidget) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final secondaryTextColor = isDarkMode ? Colors.white70 : Colors.black54;
    final progressTrackColor = isDarkMode ? Colors.white24 : Colors.black12;

    final gradient = isDarkMode
        ? HomeScreenData.darkCardGradients[
            widget.index % HomeScreenData.darkCardGradients.length]
        : HomeScreenData.lightCardGradients[
            widget.index % HomeScreenData.lightCardGradients.length];

    final chapterCount = widget.quest.chapters.length;
    final chapterText =
        chapterCount == 1 ? '1 Chapter' : '$chapterCount Chapters';

    final liftAnimation =
        CurvedAnimation(parent: _liftController, curve: Curves.easeInOut);

    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.03).animate(liftAnimation),
      child: AnimatedBuilder(
          animation: liftAnimation,
          builder: (context, child) {
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 4.0 + (liftAnimation.value * 8.0),
              shadowColor:
                  Colors.black.withOpacity(0.3 + (liftAnimation.value * 0.2)),
              color: Colors.transparent,
              child: child,
            );
          },
          child: GestureDetector(
            onTap: widget.isSelectionMode
                ? widget.onToggleSelection
                : () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(20),
                border: widget.isSelected
                    ? Border.all(color: theme.colorScheme.primary, width: 3)
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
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
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  textColor.withOpacity(0.8),
                                ),
                              ),
                              Center(
                                child: Text(
                                  '${(widget.quest.progress * 100).toInt()}%',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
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
                              Text(
                                widget.quest.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              Text(
                                chapterText,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(color: secondaryTextColor),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _isExpanded ? Icons.expand_less : Icons.expand_more,
                          color: textColor,
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: _isExpanded
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Column(
                                children: [
                                  ...widget.quest.chapters.map(
                                    (chapter) => _ChapterListItem(
                                      chapter: chapter,
                                      quest: widget.quest,
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: _AddButton(
                                      label: 'Add New Chapter',
                                      textColor: textColor,
                                      textStyle: theme.textTheme.titleMedium,
                                      onPressed: () =>
                                          Provider.of<QuestProvider>(
                                        context,
                                        listen: false,
                                      ).addChapter(widget.quest, 'New Chapter'),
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
          )),
    );
  }
}

class _ChapterListItem extends StatelessWidget {
  final Chapter chapter;
  final Quest quest;
  const _ChapterListItem({required this.chapter, required this.quest});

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
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          ...chapter.topics.map((topic) => _TopicListItem(topic: topic)),
          Align(
            alignment: Alignment.centerLeft,
            child: _AddButton(
              label: 'Add New Topic',
              textColor: textColor,
              textStyle: theme.textTheme.bodyLarge?.copyWith(fontSize: 12.8),
              onPressed: () => Provider.of<QuestProvider>(
                context,
                listen: false,
              ).addTopic(chapter, 'New Topic'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicListItem extends StatefulWidget {
  final Topic topic;
  const _TopicListItem({required this.topic});

  @override
  State<_TopicListItem> createState() => _TopicListItemState();
}

class _TopicListItemState extends State<_TopicListItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final questProvider = Provider.of<QuestProvider>(context);

    // This logic is now safe inside the onTap callback.
    final isComplete = widget.topic.progress == 1.0;
    if (isComplete && !widget.topic.isDone) {
      questProvider.setTopicCompletion(widget.topic, true);
    } else if (!isComplete && widget.topic.isDone) {
      questProvider.setTopicCompletion(widget.topic, false);
    }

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
                  onPressed: () =>
                      questProvider.toggleTopicCompletion(widget.topic),
                ),
                Expanded(
                  child: Text(
                    widget.topic.title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: textColor,
                    ),
                  ),
                ),
                if (!widget.topic.isDone)
                  _StatefulTimerControls(
                    taskName: widget.topic.title,
                    textColor: textColor,
                    onStop: () {
                      if (!widget.topic.isDone) {
                        questProvider.toggleTopicCompletion(widget.topic);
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
                          (unit) =>
                              _UnitListItem(topic: widget.topic, unit: unit),
                        ),
                        Center(
                          child: _AddButton(
                            label: 'Add New Unit',
                            textColor: textColor,
                            textStyle: theme.textTheme.bodyMedium,
                            onPressed: () =>
                                questProvider.addUnit(widget.topic, 'New Unit'),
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

class _UnitListItem extends StatelessWidget {
  final Topic topic;
  final Unit unit;
  const _UnitListItem({required this.topic, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor =
        theme.brightness == Brightness.dark ? Colors.white : Colors.black87;
    final questProvider = Provider.of<QuestProvider>(context, listen: false);

    return InkWell(
      onTap: () {
        questProvider.toggleUnitCompletion(unit);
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
                    questProvider.toggleUnitCompletion(unit);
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
                      (states) =>
                          isDark ? Colors.white.withOpacity(0.3) : null),
                  foregroundColor: MaterialStateProperty.resolveWith<Color?>(
                      (states) => isDark ? Colors.black : null),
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

enum TimerState { stopped, playing, paused }

