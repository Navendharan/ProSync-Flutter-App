import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/quests/models/task_enums.dart';

enum QuestType { task, longQuest }

class CreateQuestScreen extends StatefulWidget {
  final Squad squad;
  final ScrollController scrollController;
  const CreateQuestScreen(
      {super.key, required this.squad, required this.scrollController});

  @override
  State<CreateQuestScreen> createState() => _CreateQuestScreenState();
}

class _CreateQuestScreenState extends State<CreateQuestScreen> {
  final _formKey = GlobalKey<FormState>();
  QuestType _questType = QuestType.task;

  // Shared Controllers
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final Set<String> _selectedMembers = {};

  // Task-specific Controllers
  final _tagsController = TextEditingController();
  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();
  DateTime? _selectedDate;
  Priority _priority = Priority.medium;

  // Long Quest-specific
  String _selectedColor = '#8E24AA';
  final List<Map<String, String>> _colorPalette = [
    {'name': 'Purple', 'hex': '#8E24AA'},
    {'name': 'Blue', 'hex': '#1E88E5'},
    {'name': 'Green', 'hex': '#43A047'},
    {'name': 'Orange', 'hex': '#F4511E'},
    {'name': 'Red', 'hex': '#D81B60'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _tagsController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _createQuest() {
    if (_formKey.currentState!.validate()) {
      final squadProvider = context.read<SquadProvider>();
      if (_selectedMembers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please assign this to at least one member.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (_questType == QuestType.task) {
        final newQuest = SharedQuest(
          title: _titleController.text.trim(),
          details: _detailsController.text.trim(),
          assignees: _selectedMembers.toList(),
          dueDate: _selectedDate,
          estimatedTime: Duration(
            hours: int.tryParse(_hoursController.text) ?? 0,
            minutes: int.tryParse(_minutesController.text) ?? 0,
          ),
          priority: _priority,
          tags: _tagsController.text
              .split(',')
              .map((t) => t.trim())
              .where((t) => t.isNotEmpty)
              .toList(),
        );
        squadProvider.createSharedQuest(widget.squad.id, newQuest);
      } else {
        final newLongQuest = SquadLongQuest(
          id: '',
          name: _titleController.text.trim(),
          details: _detailsController.text.trim(),
          assignees: _selectedMembers.toList(),
          color: _selectedColor,
          chapters: [],
        );
        squadProvider.createSquadLongQuest(widget.squad.id, newLongQuest);
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: theme.colorScheme.surface.withOpacity(0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.2)
              : Colors.grey.withOpacity(0.4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: theme.colorScheme.error, width: 2),
      ),
    );

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(20.0),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 5,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        Text('Add Shared Quest', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuestTypeSelector(theme),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'What is the Quest?'),
              TextFormField(
                controller: _titleController,
                decoration: inputDecoration.copyWith(
                  hintText: _questType == QuestType.task
                      ? 'e.g., Design new landing page'
                      : 'e.g., Q4 Marketing Campaign',
                ),
                validator: (value) =>
                    value!.isEmpty ? 'A title is required' : null,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Details / Description'),
              TextFormField(
                controller: _detailsController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Add notes or a description...',
                ),
                maxLines: 3,
                validator: (value) {
                  if (_questType == QuestType.longQuest &&
                      (value == null || value.isEmpty)) {
                    return 'A description is required for a long quest.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                child: _questType == QuestType.task
                    ? _buildTaskForm(inputDecoration, theme)
                    : _buildLongQuestForm(theme),
              ),
              _buildSectionTitle(theme, 'Assign To'),
              _buildMemberSelector(theme),
              const SizedBox(height: 40),
              _buildSaveButton(theme),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildQuestTypeSelector(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ToggleButtons(
        isSelected: [
          _questType == QuestType.task,
          _questType == QuestType.longQuest
        ],
        onPressed: (index) {
          setState(() {
            _questType = index == 0 ? QuestType.task : QuestType.longQuest;
          });
        },
        borderRadius: BorderRadius.circular(20),
        selectedColor: Colors.white,
        fillColor: theme.colorScheme.primary,
        renderBorder: false,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Single Task', style: theme.textTheme.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Long Quest', style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskForm(InputDecoration inputDecoration, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(theme, 'Priority'),
        _buildPrioritySelector(theme),
        const SizedBox(height: 24),
        _buildSectionTitle(theme, 'Due Date (Optional)'),
        _buildDueDateSelector(inputDecoration, theme),
        const SizedBox(height: 24),
        _buildSectionTitle(theme, 'Estimated Time (Optional)'),
        _buildTimeInput(inputDecoration),
        const SizedBox(height: 24),
        _buildSectionTitle(theme, 'Tags (Optional)'),
        TextFormField(
          controller: _tagsController,
          decoration: inputDecoration.copyWith(
            hintText: 'e.g., #design, #work',
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildLongQuestForm(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(theme, 'Progress Color'),
        _buildColorPalette(theme),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMemberSelector(ThemeData theme) {
    final squadProvider = context.watch<SquadProvider>();
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: widget.squad.members.map((memberId) {
        final isSelected = _selectedMembers.contains(memberId);
        final user = squadProvider.getUserById(memberId);
        return FilterChip(
          label: Text(user?.name ?? '...'),
          selected: isSelected,
          onSelected: (bool selected) {
            setState(() {
              if (selected) {
                _selectedMembers.add(memberId);
              } else {
                _selectedMembers.remove(memberId);
              }
            });
          },
          avatar: CircleAvatar(
            backgroundColor: user?.color ?? Colors.grey,
            child: Text(
              user?.initials ?? '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildColorPalette(ThemeData theme) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _colorPalette.length,
        itemBuilder: (context, index) {
          final colorInfo = _colorPalette[index];
          final color = Color(
              int.parse(colorInfo['hex']!.substring(1, 7), radix: 16) +
                  0xFF000000);
          final isSelected = _selectedColor == colorInfo['hex'];
          return GestureDetector(
            onTap: () => setState(() => _selectedColor = colorInfo['hex']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: theme.colorScheme.onSurface, width: 3)
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white)
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDueDateSelector(InputDecoration decoration, ThemeData theme) {
    return TextFormField(
      readOnly: true,
      decoration: decoration.copyWith(
        hintText: 'Select a date',
        suffixIcon: Icon(
          Icons.calendar_today,
          color: theme.colorScheme.secondary,
        ),
      ),
      controller: TextEditingController(
        text: _selectedDate == null
            ? ''
            : DateFormat.yMMMd().format(_selectedDate!),
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime(2101),
        );
        if (picked != null && picked != _selectedDate) {
          setState(() => _selectedDate = picked);
        }
      },
    );
  }

  Widget _buildTimeInput(InputDecoration decoration) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _hoursController,
            decoration: decoration.copyWith(hintText: 'Hours'),
            keyboardType: TextInputType.number,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: TextFormField(
            controller: _minutesController,
            decoration: decoration.copyWith(hintText: 'Minutes'),
            keyboardType: TextInputType.number,
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritySelector(ThemeData theme) {
    final priorities = {
      'Low': {'enum': Priority.low, 'color': Colors.green},
      'Medium': {'enum': Priority.medium, 'color': Colors.blue},
      'High': {'enum': Priority.high, 'color': Colors.orange},
    };

    return Row(
      children: priorities.entries.map((entry) {
        final isSelected = _priority == entry.value['enum'];
        final color = entry.value['color'] as Color;
        return Expanded(
          child: GestureDetector(
            onTap: () =>
                setState(() => _priority = entry.value['enum'] as Priority),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [color.withOpacity(0.7), color],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected
                    ? null
                    : theme.colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: isSelected ? color : Colors.transparent),
              ),
              child: Text(
                entry.key,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : theme.textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style:
            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSaveButton(ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: _createQuest,
        child: Text(
          'Add Quest',
          style: theme.textTheme.titleMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
