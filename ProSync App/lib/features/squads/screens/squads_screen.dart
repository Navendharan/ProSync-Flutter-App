import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/home/home_screen_data.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/squads/screens/create_squad_screen.dart';
// ADD THIS IMPORT
import 'package:prosync/app/widgets/skeletons.dart';
import 'squad_hub_screen.dart';

class SquadsScreen extends StatefulWidget {
  const SquadsScreen({super.key});

  @override
  State<SquadsScreen> createState() => _SquadsScreenState();
}

class _SquadsScreenState extends State<SquadsScreen> {
  bool _isGridView = false;

  void _showCreateSquadSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const CreateSquadScreen(),
      ),
    );
  }

  void _showJoinSquadDialog() {
    final squadIdController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Join Squad'),
          content: TextField(
            controller: squadIdController,
            decoration: const InputDecoration(hintText: "Enter Squad ID"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (squadIdController.text.isNotEmpty) {
                  try {
                    final userId = context.read<AuthProvider>().user!.uid;
                    await context
                        .read<SquadProvider>()
                        .joinSquad(squadIdController.text.trim(), userId);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Successfully joined squad!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to join squad: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Join'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Squads', style: theme.textTheme.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_outlined),
            onPressed: _showJoinSquadDialog,
            tooltip: 'Join Squad',
          ),
          IconButton(
            icon: Icon(
              _isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined,
            ),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _showCreateSquadSheet,
            tooltip: 'Create Squad',
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Please log in to see your squads.'))
          : StreamBuilder<List<Squad>>(
              stream: context.read<SquadProvider>().getSquads(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // UPDATED: Show Skeleton List instead of CircularProgressIndicator
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: 5, // Show 5 fake items
                    itemBuilder: (context, index) => const SquadSkeleton(),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text('No squads found. Create or join one!'));
                }

                final squads = snapshot.data!;
                final allMemberIds =
                    squads.expand((squad) => squad.members).toSet().toList();
                context.read<SquadProvider>().fetchAndCacheUsers(allMemberIds);

                return _isGridView
                    ? _buildGridView(squads)
                    : _buildListView(squads);
              },
            ),
    );
  }

  Widget _buildListView(List<Squad> squads) => ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: squads.length,
        itemBuilder: (context, index) =>
            _buildSquadCard(context, squads[index]),
      );

  Widget _buildGridView(List<Squad> squads) => GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.9,
        ),
        itemCount: squads.length,
        itemBuilder: (context, index) =>
            _buildSquadCard(context, squads[index]),
      );

  Widget _buildSquadCard(
    BuildContext context,
    Squad squad,
  ) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final gradients = isDarkMode
        ? HomeScreenData.darkCardGradients
        : HomeScreenData.lightCardGradients;
    final gradient = gradients[squad.gradientIndex % gradients.length];
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Hero(
      tag: 'squad-card-${squad.id}',
      child: Card(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin:
            _isGridView ? EdgeInsets.zero : const EdgeInsets.only(bottom: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: gradient,
          ),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SquadHubScreen(squad: squad),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          squad.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: textColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _LevelBadge(level: squad.level),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Members',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: textColor.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildMemberAvatarStack(
                        context,
                        squad.members,
                        isDarkMode,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMemberAvatarStack(
    BuildContext context,
    List<String> members,
    bool isDarkMode,
  ) {
    const maxAvatars = 4;
    final displayMembers = members.take(maxAvatars).toList();
    final remainingCount = members.length - maxAvatars;

    return SizedBox(
      height: 40,
      child: Stack(
        children: [
          ...List.generate(displayMembers.length, (index) {
            return Positioned(
              left: index * 30.0,
              child: Consumer<SquadProvider>(
                builder: (context, squadProvider, child) {
                  final user = squadProvider.getUserById(displayMembers[index]);
                  return CircleAvatar(
                    radius: 20,
                    backgroundColor: isDarkMode
                        ? Colors.white.withOpacity(0.2)
                        : Colors.black.withOpacity(0.1),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor:
                          user?.color ?? Theme.of(context).colorScheme.surface,
                      child: Text(
                        user?.initials ?? '?',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          if (remainingCount > 0)
            Positioned(
              left: maxAvatars * 30.0,
              child: CircleAvatar(
                radius: 20,
                backgroundColor: isDarkMode
                    ? Colors.white.withOpacity(0.2)
                    : Colors.black.withOpacity(0.1),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: Text(
                    '+$remainingCount',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final int level;
  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.15)
            : Colors.black.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Level $level',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
