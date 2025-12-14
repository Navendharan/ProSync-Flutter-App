import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';

class CreateSquadScreen extends StatefulWidget {
  const CreateSquadScreen({super.key});

  @override
  State<CreateSquadScreen> createState() => _CreateSquadScreenState();
}

class _CreateSquadScreenState extends State<CreateSquadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  void _createSquad() async {
    // First, validate the form to make sure the user entered a name.
    if (_formKey.currentState!.validate()) {
      // Get the required providers. We don't listen for changes here
      // because we only need to call a function.
      final squadProvider = Provider.of<SquadProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final user = authProvider.user;

      if (user != null) {
        // Call the createSquad function with the squad name and the user's ID.
        await squadProvider.createSquad(
          _nameController.text.trim(),
          user.uid,
        );
        // If the screen is still visible, close the bottom sheet.
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        // Handle the case where the user is somehow not logged in.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must be logged in to create a squad.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create a New Squad',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Squad Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a name for your squad.';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _createSquad,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Create Squad'),
            ),
          ],
        ),
      ),
    );
  }
}
