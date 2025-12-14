import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/quests/models/task_enums.dart';

class EditSharedQuestScreen extends StatefulWidget {
  final SharedQuest quest;
  final Squad squad;
  const EditSharedQuestScreen(
      {super.key, required this.quest, required this.squad});

  @override
  State<EditSharedQuestScreen> createState() => _EditSharedQuestScreenState();
}

class _EditSharedQuestScreenState extends State<EditSharedQuestScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _detailsController;
  late TextEditingController _tagsController;
  late TextEditingController _hoursController;
  late TextEditingController _minutesController;
  final Set<String> _selectedMembers = {};

  DateTime? _selectedDate;
  late Priority _priority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.quest.title);
    _detailsController = TextEditingController(text: widget.quest.details);
    _tagsController = TextEditingController(text: widget.quest.tags.join(', '));
    _hoursController = TextEditingController(
        text: widget.quest.estimatedTime.inHours.toString());
    _minutesController = TextEditingController(
        text: (widget.quest.estimatedTime.inMinutes % 60).toString());
    _selectedDate = widget.quest.dueDate;
    _priority = widget.quest.priority;
    _selectedMembers.addAll(widget.quest.assignees);
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      final hours = int.tryParse(_hoursController.text) ?? 0;
      final minutes = int.tryParse(_minutesController.text) ?? 0;
      final estimatedTime = Duration(hours: hours, minutes: minutes);

      final updatedTask = SharedQuest(
        id: widget.quest.id,
        title: _titleController.text,
        details: _detailsController.text,
        assignees: _selectedMembers.toList(),
        dueDate: _selectedDate,
        priority: _priority,
        estimatedTime: estimatedTime,
        tags: tags,
        createdAt: widget.quest.createdAt,
        gradientIndex: widget.quest.gradientIndex,
        isDone: widget.quest.isDone,
        timerState: widget.quest.timerState,
        completedAt: widget.quest.completedAt,
      );

      context
          .read<SquadProvider>()
          .updateSharedQuest(widget.squad.id, updatedTask);
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _tagsController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Shared Quest'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveTask,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(theme, 'What is the Quest?'),
              TextFormField(
                controller: _titleController,
                decoration: inputDecoration.copyWith(
                  hintText: 'e.g., Design new landing page',
                ),
                validator: (value) =>
                    value!.isEmpty ? 'A title is required' : null,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Priority'),
              _buildPrioritySelector(theme),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Due Date'),
              _buildDueDateSelector(inputDecoration, theme),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Estimated Time'),
              _buildTimeInput(inputDecoration),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Tags'),
              TextFormField(
                controller: _tagsController,
                decoration: inputDecoration.copyWith(
                  hintText: 'e.g., #design, #work',
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Details (Optional)'),
              TextFormField(
                controller: _detailsController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Add notes or a description...',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Assign To'),
              _buildMemberSelector(theme),
              const SizedBox(height: 40),
              _buildSaveButton(theme),
            ],
          ),
        ),
      ),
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
        onPressed: _saveTask,
        child: Text(
          'Save Changes',
          style: theme.textTheme.titleMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
