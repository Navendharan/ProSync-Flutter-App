import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpAndSupportScreen extends StatefulWidget {
  const HelpAndSupportScreen({super.key});

  @override
  State<HelpAndSupportScreen> createState() => _HelpAndSupportScreenState();
}

class _HelpAndSupportScreenState extends State<HelpAndSupportScreen> {
  String _appVersion = 'Loading...';

  @override
  void initState() {
    super.initState();
    _getAppVersion();
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion =
            'Version ${packageInfo.version} (${packageInfo.buildNumber})';
      });
    }
  }

  Future<void> _launchEmail(String subject, {String? body}) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@prosyncapp.com',
      query:
          'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body ?? '')}',
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open email client.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showEmailDialog({required String title, required String subject}) {
    final messageController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: messageController,
            maxLines: 5,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Please describe your issue...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _launchEmail(subject, body: messageController.text);
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Contact Us Section
          _buildSectionHeader(context, 'Contact Us'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email Support'),
                  subtitle: const Text('Get help with any issue.'),
                  onTap: () => _showEmailDialog(
                    title: 'Email Support',
                    subject: 'ProSync Support Request',
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Report a Bug'),
                  subtitle: const Text('Let us know about a problem.'),
                  onTap: () => _showEmailDialog(
                    title: 'Report a Bug',
                    subject: 'ProSync Bug Report',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // FAQ Section
          _buildSectionHeader(context, 'Frequently Asked Questions'),
          const Card(
            child: Column(
              children: [
                _FaqTile(
                  question:
                      'What\'s the difference between a Daily Quest and a Long-Term Goal?',
                  answer:
                      'A Daily Quest is a single task for a specific day. A Long-Term Goal is a larger project that you can break down into Chapters, Topics, and Units to track your progress over time.',
                ),
                _FaqTile(
                  question: 'How do I use the Pomodoro timer?',
                  answer:
                      'On any Daily Quest or Long-Term Goal topic, tap the play icon to start the timer. This will help you focus on the task for a set period.',
                ),
                _FaqTile(
                  question: 'How do I invite friends to my Squad?',
                  answer:
                      'Inside a Squad, tap the menu icon in the top right and select "Share Squad ID". Your friend can then use this ID to join from the main Squads screen.',
                ),
                _FaqTile(
                  question: 'How do I edit or delete a task?',
                  answer:
                      'On the \'Quests\' screen, you can long-press any task or goal to enter selection mode. From there, you can select one or more items to delete. If you select a single item, an edit icon will also appear in the top bar.',
                ),
                _FaqTile(
                  question: 'What happens when I complete a Squad Quest?',
                  answer:
                      'When a shared quest is marked as complete, all assignees receive XP, and the squad\'s overall level progresses. It\'s a team effort!',
                ),
                _FaqTile(
                  question: 'Is my Mood Tracker data private?',
                  answer:
                      'Yes, your mood entries are completely private and only visible to you. They are not shared with your squads or any other users.',
                ),
                _FaqTile(
                  question: 'How does the XP and Leveling system work?',
                  answer:
                      'You gain Experience Points (XP) by completing your personal daily quests. As you accumulate XP, your personal level increases, which is displayed on your profile.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // About Section
          _buildSectionHeader(context, 'About'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('App Version'),
              subtitle: Text(_appVersion),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(question, style: Theme.of(context).textTheme.titleMedium),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
          child: Text(answer),
        ),
      ],
    );
  }
}

