import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/app/widgets/page_flip_builder.dart';
import 'package:prosync/features/quests/models/daily_task.dart';
import 'package:prosync/features/quests/providers/daily_task_provider.dart';
import 'package:prosync/features/quests/providers/quest_provider.dart';
import 'daily_tasks_view.dart';
import 'edit_task_screen.dart';
import 'long_term_goals_view.dart';

class QuestsScreen extends StatefulWidget {
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;

  const QuestsScreen({
    super.key,
    required this.onSwipeLeft,
    required this.onSwipeRight,
  });

  @override
  State<QuestsScreen> createState() => QuestsScreenState();
}

class QuestsScreenState extends State<QuestsScreen> {
  final pageFlipKey = GlobalKey<PageFlipBuilderState>();
  bool _isDailyView = true;
  Set<String> _selectedIds = {};

  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  void resetToDailyView() {
    if (!_isDailyView) {
      pageFlipKey.currentState?.flip();
    }
  }

  void _onToggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
    });
  }

  Future<void> _onDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Quests?'),
        content: Text(
            'Are you sure you want to delete ${_selectedIds.length} selected item(s)? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      if (_isDailyView) {
        await context
            .read<DailyTaskProvider>()
            .deleteTasks(_selectedIds.toList());
      } else {
        await context
            .read<QuestProvider>()
            .deleteQuests(_selectedIds.toList());
      }
      _clearSelection();
    }
  }

  void _onEdit() {
    if (_selectedIds.length != 1) return;
    final id = _selectedIds.first;

    if (_isDailyView) {
      final task =
          context.read<DailyTaskProvider>().allTasks.firstWhere((t) => t.id == id);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => EditTaskScreen(task: task),
        ),
      );
    } else {
      final quest =
          context.read<QuestProvider>().quests.firstWhere((q) => q.id == id);
      _showEditQuestDialog(quest);
    }
  }

  void _showEditQuestDialog(quest) {
    final nameController = TextEditingController(text: quest.name);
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
                context
                    .read<QuestProvider>()
                    .updateQuestName(quest.id, nameController.text.trim());
                Navigator.of(context).pop();
                _clearSelection();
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
    return Scaffold(
      appBar: _isSelectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
              ),
              title: Text('${_selectedIds.length} selected'),
              actions: [
                if (_selectedIds.length == 1)
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: _onEdit,
                  ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _onDelete,
                ),
              ],
            )
          : AppBar(
              title: _CustomSegmentedControl(
                isDailySelected: _isDailyView,
                onTap: (isDaily) {
                  if (isDaily != _isDailyView) {
                    pageFlipKey.currentState?.flip();
                  }
                },
              ),
              centerTitle: true,
            ),
      body: PageFlipBuilder(
        key: pageFlipKey,
        interactiveFlipEnabled: true,
        onFlipComplete: (isFront) {
          setState(() {
            _isDailyView = isFront;
            _clearSelection();
          });
        },
        onHorizontalDragLeft: widget.onSwipeLeft,
        onHorizontalDragRight: widget.onSwipeRight,
        frontBuilder: (_) => DailyTasksView(
          selectedTaskIds: _selectedIds,
          onToggleSelection: _onToggleSelection,
          isSelectionMode: _isSelectionMode,
        ),
        backBuilder: (_) => LongTermGoalsView(
          selectedQuestIds: _selectedIds,
          onToggleSelection: _onToggleSelection,
          isSelectionMode: _isSelectionMode,
        ),
      ),
    );
  }
}

class _CustomSegmentedControl extends StatelessWidget {
  final bool isDailySelected;
  final Function(bool) onTap;

  const _CustomSegmentedControl({
    required this.isDailySelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(24.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegmentedTab(
            label: 'Daily',
            isSelected: isDailySelected,
            onTap: () => onTap(true),
          ),
          _SegmentedTab(
            label: 'Long-Term',
            isSelected: !isDailySelected,
            onTap: () => onTap(false),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentedTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

