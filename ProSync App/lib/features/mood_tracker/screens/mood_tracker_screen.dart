import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/mood_tracker/models/mood.dart';
import 'package:prosync/features/mood_tracker/providers/mood_provider.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  String? _selectedMood;
  String? _selectedMoodAsset;
  final Set<String> _selectedReasons = {};
  final _otherReasonController = TextEditingController();

  late AnimationController _borderAnimationController;
  // The animationsInitialized flag is no longer needed
  // bool _animationsInitialized = false;

  final List<Map<String, String>> _moods = [
    {'label': 'Great', 'asset': 'assets/moods/mood_great.png'},
    {'label': 'Good', 'asset': 'assets/moods/mood_good.png'},
    {'label': 'Okay', 'asset': 'assets/moods/mood_okay.png'},
    {'label': 'Not Great', 'asset': 'assets/moods/mood_not_great.png'},
    {'label': 'Bad', 'asset': 'assets/moods/mood_bad.png'},
  ];

  final List<Map<String, dynamic>> _reasons = [
    {'label': 'Relationship', 'icon': Icons.favorite_border},
    {'label': 'Weather', 'icon': Icons.wb_sunny_outlined},
    {'label': 'Work', 'icon': Icons.work_outline},
    {'label': 'School', 'icon': Icons.school_outlined},
    {'label': 'Exercise', 'icon': Icons.fitness_center},
    {'label': 'Health', 'icon': Icons.healing_outlined},
    {'label': 'Family', 'icon': Icons.home_outlined},
    {'label': 'Hobbies', 'icon': Icons.palette_outlined},
    {'label': 'Sleep', 'icon': Icons.bedtime_outlined},
    {'label': 'Friends', 'icon': Icons.people_outline},
    {'label': 'Finances', 'icon': Icons.attach_money},
    {'label': 'Location', 'icon': Icons.location_on_outlined},
    {'label': 'Others', 'icon': Icons.more_horiz},
  ];

  @override
  void initState() {
    super.initState();
    _borderAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  // didChangeDependencies is no longer needed
  /*
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_animationsInitialized) {
      final theme = Theme.of(context);
      _borderColorAnimation = ColorTween(
        begin: theme.dividerColor.withOpacity(0.1),
        end: theme.colorScheme.primary,
      ).animate(_borderAnimationController);

      _borderWidthAnimation = Tween<double>(begin: 1.5, end: 3.0).animate(
        CurvedAnimation(
            parent: _borderAnimationController, curve: Curves.easeInOut),
      );
      _animationsInitialized = true;
    }
  }
  */

  @override
  void dispose() {
    _otherReasonController.dispose();
    _borderAnimationController.dispose();
    super.dispose();
  }

  void _onReasonSelected(String label) {
    if (label == 'Others') {
      _borderAnimationController.forward().then((_) {
        _borderAnimationController.reverse();
        setState(() {
          _currentStep = 2;
          _selectedReasons.add('Others');
        });
      });
    } else {
      setState(() {
        if (_selectedReasons.contains(label)) {
          _selectedReasons.remove(label);
        } else {
          _selectedReasons.add(label);
        }
      });
    }
  }

  void _nextStep() {
    if (_currentStep == 0 && _selectedMood != null) {
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1 || _currentStep == 2) {
      final moodProvider = Provider.of<MoodProvider>(context, listen: false);
      moodProvider.addMood(
        Mood(
          mood: _selectedMood!,
          assetPath: _selectedMoodAsset!,
          reasons: _selectedReasons,
          timestamp: DateTime.now(),
          otherReasonText: _otherReasonController.text.isNotEmpty
              ? _otherReasonController.text
              : null,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  void _previousStep() {
    if (_currentStep == 1) {
      setState(() => _currentStep = 0);
    } else if (_currentStep == 2) {
      setState(() {
        _currentStep = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon:
                      Icon(_currentStep == 0 ? Icons.close : Icons.arrow_back),
                  onPressed: _currentStep == 0
                      ? () => Navigator.of(context).pop()
                      : _previousStep,
                ),
                Expanded(
                  child: Text(
                    _currentStep == 0
                        ? 'How are you feeling?'
                        : (_currentStep == 1
                            ? "What's making you feel this way?"
                            : 'Describe the feeling'),
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 48), // Spacer
              ],
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildCurrentStepWidget(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                _currentStep == 0
                    ? (_selectedMood != null
                        ? 'I feel $_selectedMood'
                        : 'Select a mood')
                    : 'Save Mood',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStepWidget() {
    switch (_currentStep) {
      case 0:
        return _buildMoodSelection();
      case 1:
        return _buildReasonSelection();
      case 2:
        return _buildOtherReasonInput();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMoodSelection() {
    return Wrap(
      key: const ValueKey('moods'),
      alignment: WrapAlignment.spaceAround,
      spacing: 16.0,
      runSpacing: 20.0,
      children: _moods.map((mood) {
        return _MoodIcon(
          label: mood['label']!,
          assetPath: mood['asset']!,
          isSelected: _selectedMood == mood['label'],
          onTap: () {
            setState(() {
              _selectedMood = mood['label'];
              _selectedMoodAsset = mood['asset'];
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildReasonSelection() {
    return Wrap(
      key: const ValueKey('reasons'),
      spacing: 10.0,
      runSpacing: 10.0,
      alignment: WrapAlignment.center,
      children: _reasons.map((reason) {
        final isSelected = _selectedReasons.contains(reason['label']);
        return _ReasonChip(
          label: reason['label'] as String,
          icon: reason['icon'] as IconData,
          isSelected: isSelected,
          onTap: () => _onReasonSelected(reason['label'] as String),
        );
      }).toList(),
    );
  }

  Widget _buildOtherReasonInput() {
    return Column(
      key: const ValueKey('other-reason-input'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_selectedMoodAsset != null)
          Image.asset(_selectedMoodAsset!, height: 60),
        const SizedBox(height: 16),
        TextField(
          controller: _otherReasonController,
          autofocus: true,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Tell us more...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}

class _MoodIcon extends StatelessWidget {
  final String label;
  final String assetPath;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodIcon({
    required this.label,
    required this.assetPath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: Image.asset(assetPath, width: 80, height: 80),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ReasonChip({
    required this.label,
    required this.icon,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.1)
              : theme.dividerColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.dividerColor.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.iconTheme.color,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
