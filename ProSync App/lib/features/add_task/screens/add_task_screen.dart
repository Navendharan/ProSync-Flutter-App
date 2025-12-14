import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/quests/models/daily_task.dart';
import 'package:prosync/features/quests/providers/daily_task_provider.dart';
import 'package:prosync/features/quests/providers/quest_provider.dart';
import 'package:prosync/features/quests/models/task_enums.dart'; // --- FIX: Added correct import

class AddTaskScreen extends StatefulWidget {
  final ScrollController scrollController;
  const AddTaskScreen({super.key, required this.scrollController});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _detailsController = TextEditingController();
  final _tagsController = TextEditingController();
  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();

  DateTime? _selectedDate;
  Priority _priority = Priority.medium;
  bool _showSubtasks = false;
  final List<TextEditingController> _subtaskControllers = [];
  String? _selectedQuest;

  void _saveTask() {
    // Trigger validation on all fields
    if (_formKey.currentState!.validate()) {
      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      final hours = int.tryParse(_hoursController.text) ?? 0;
      final minutes = int.tryParse(_minutesController.text) ?? 0;
      final estimatedTime = Duration(hours: hours, minutes: minutes);

      final newTask = DailyTask(
        name: _nameController.text,
        details: _detailsController.text,
        dueDate: _selectedDate,
        priority: _priority,
        estimatedTime: estimatedTime,
        tags: tags,
      );

      context.read<DailyTaskProvider>().addTask(newTask);
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _detailsController.dispose();
    _tagsController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    for (var controller in _subtaskControllers) {
      controller.dispose();
    }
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
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.2)
              : Colors.grey.withOpacity(0.4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
      ),
      // Adding error styles for better feedback
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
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
        Text('Add New Quest', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(theme, 'What is the Quest?'),
              TextFormField(
                controller: _nameController,
                decoration: inputDecoration.copyWith(
                  hintText: 'e.g., Prepare for client meeting',
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a name'
                    : null,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Priority'),
              _buildPrioritySelector(theme),
              const SizedBox(height: 24),
              // --- UPDATED: Title changed to reflect compulsory field ---
              _buildSectionTitle(theme, 'Due Date'),
              _buildDueDateSelector(inputDecoration, theme),
              const SizedBox(height: 24),
              // --- UPDATED: Title changed to reflect compulsory field ---
              _buildSectionTitle(theme, 'Estimated Time'),
              _buildTimeInput(inputDecoration),
              const SizedBox(height: 24),
              // --- UPDATED: Title changed to reflect compulsory field ---
              _buildSectionTitle(theme, 'Tags'),
              TextFormField(
                controller: _tagsController,
                decoration: inputDecoration.copyWith(
                  hintText: 'e.g., #design, #work, #urgent',
                ),
                // --- NEW: Validator for tags ---
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please add at least one tag';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Link to Long-Term Goal (Optional)'),
              _buildQuestLinker(inputDecoration, theme),
              const SizedBox(height: 24),
              _buildSectionTitle(theme, 'Details (Optional)'),
              TextFormField(
                controller: _detailsController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Add notes, links, or a description...',
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              _buildSubtasks(inputDecoration, theme),
              const SizedBox(height: 40),
              _buildSaveButton(theme),
            ],
          ),
        ),
      ],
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

  Widget _buildTimeInput(InputDecoration decoration) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _hoursController,
            decoration: decoration.copyWith(hintText: 'Hours'),
            keyboardType: TextInputType.number,
            // --- NEW: Validator for time ---
            validator: (value) {
              final hours = int.tryParse(_hoursController.text) ?? 0;
              final minutes = int.tryParse(_minutesController.text) ?? 0;
              if (hours == 0 && minutes == 0) {
                return 'Required';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: TextFormField(
            controller: _minutesController,
            decoration: decoration.copyWith(hintText: 'Minutes'),
            keyboardType: TextInputType.number,
            // --- NEW: Validator for time ---
            validator: (value) {
              final hours = int.tryParse(_hoursController.text) ?? 0;
              final minutes = int.tryParse(_minutesController.text) ?? 0;
              if (hours == 0 && minutes == 0) {
                return 'Required';
              }
              return null;
            },
          ),
        ),
      ],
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
      // --- NEW: Validator for due date ---
      validator: (value) {
        if (_selectedDate == null) {
          return 'Please select a due date';
        }
        return null;
      },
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
        final priorityLabel = entry.key;
        final priorityEnum = entry.value['enum'] as Priority;
        final color = entry.value['color'] as Color;
        final isSelected = _priority == priorityEnum;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _priority = priorityEnum),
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
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                ),
              ),
              child: Text(
                priorityLabel,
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

  Widget _buildQuestLinker(InputDecoration decoration, ThemeData theme) {
    return Consumer<QuestProvider>(
      builder: (context, questProvider, child) {
        return DropdownButtonFormField<String>(
          value: _selectedQuest,
          decoration: decoration.copyWith(hintText: 'Link to a goal'),
          items: questProvider.quests.map((quest) {
            return DropdownMenuItem(value: quest.name, child: Text(quest.name));
          }).toList(),
          onChanged: (value) => setState(() => _selectedQuest = value),
        );
      },
    );
  }

  Widget _buildSubtasks(InputDecoration decoration, ThemeData theme) {
    if (!_showSubtasks) {
      return TextButton.icon(
        icon: const Icon(Icons.add),
        label: const Text('Add Sub-tasks (Optional)'),
        onPressed: () {
          setState(() {
            _showSubtasks = true;
            if (_subtaskControllers.isEmpty) {
              _subtaskControllers.add(TextEditingController());
            }
          });
        },
      );
    }
    return Column(
      children: [
        ..._subtaskControllers.asMap().entries.map((entry) {
          int index = entry.key;
          TextEditingController controller = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    decoration:
                        decoration.copyWith(hintText: 'Sub-task ${index + 1}'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline,
                      color: Colors.redAccent),
                  onPressed: () {
                    setState(() {
                      _subtaskControllers.removeAt(index);
                      if (_subtaskControllers.isEmpty) _showSubtasks = false;
                    });
                  },
                ),
              ],
            ),
          );
        }),
        TextButton.icon(
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Add Another Sub-task'),
          onPressed: () {
            setState(() => _subtaskControllers.add(TextEditingController()));
          },
        ),
      ],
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
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: _saveTask,
        child: Text(
          'Add Quest',
          style: theme.textTheme.titleMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
