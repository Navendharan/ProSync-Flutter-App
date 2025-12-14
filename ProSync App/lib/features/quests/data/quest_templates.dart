// This file contains the pre-loaded templates for quests and roadmaps.

class QuestTemplate {
  final String name;
  final String category;
  final List<String> tasks;

  const QuestTemplate({
    required this.name,
    required this.category,
    required this.tasks,
  });
}

// This is where you can define all your pre-loaded roadmaps.
// You can add as many as you like.
final List<QuestTemplate> questTemplates = [
  const QuestTemplate(
    name: 'Learn Flutter Basics',
    category: 'Skill Development',
    tasks: [
      'Set up Flutter development environment',
      'Understand Widgets and the widget tree',
      'Learn about StatelessWidget vs. StatefulWidget',
      'Build a simple "Hello World" app',
      'Explore layout widgets (Row, Column, Stack)',
      'Add basic user interaction with buttons',
    ],
  ),
  const QuestTemplate(
    name: 'Morning Routine',
    category: 'Personal Habits',
    tasks: [
      'Drink a glass of water',
      'Stretch for 10 minutes',
      'Meditate for 5 minutes',
      'Review daily goals',
      'Eat a healthy breakfast',
    ],
  ),
  const QuestTemplate(
    name: 'Prepare for Mid-Term Exams',
    category: 'Academics',
    tasks: [
      'Review all class notes for Chapter 1',
      'Complete practice problems for Chapter 2',
      'Create flashcards for key concepts',
      'Attend study group session',
      'Take a full practice exam',
      'Get a good night\'s sleep before the exam',
    ],
  ),
];
