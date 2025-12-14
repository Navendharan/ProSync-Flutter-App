import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import '../home_screen_data.dart';

class SquadWatchlist extends StatelessWidget {
  const SquadWatchlist({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final squadProvider = context.watch<SquadProvider>();
    final userId = context.watch<AuthProvider>().user?.uid;

    if (userId == null) {
      return const SizedBox.shrink(); // Don't build if user is not logged in
    }

    return SizedBox(
      height: 120,
      // StreamBuilder to get the list of squads the user is in
      child: StreamBuilder<List<Squad>>(
        stream: squadProvider.getSquads(userId),
        builder: (context, squadSnapshot) {
          if (!squadSnapshot.hasData || squadSnapshot.data!.isEmpty) {
            return const Center(child: Text("No squads yet."));
          }
          final squads = squadSnapshot.data!;

          // ListView for the horizontal list of squad activity cards
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: squads.length,
            itemBuilder: (context, index) {
              final squad = squads[index];
              final gradient = isDarkMode
                  ? HomeScreenData.darkCardGradients[squad.gradientIndex %
                      HomeScreenData.darkCardGradients.length]
                  : HomeScreenData.lightCardGradients[squad.gradientIndex %
                      HomeScreenData.lightCardGradients.length];
              final textColor = isDarkMode ? Colors.white : Colors.black87;

              // Nested StreamBuilder to get the most recent quest for each squad
              return StreamBuilder<List<SharedQuest>>(
                stream: squadProvider.getQuestsForSquad(squad.id),
                builder: (context, questSnapshot) {
                  SharedQuest? mostRecentQuest;
                  if (questSnapshot.hasData && questSnapshot.data!.isNotEmpty) {
                    mostRecentQuest = questSnapshot.data!.first;
                  }

                  // Find the user to display as the assignee
                  final assignee = mostRecentQuest != null &&
                          mostRecentQuest.assignees.isNotEmpty
                      ? squadProvider
                          .getUserById(mostRecentQuest.assignees.first)
                      : null;

                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.only(right: 12),
                    child: Container(
                      width: 150,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: gradient,
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withOpacity(0.5)
                                : Colors.grey.shade300,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Display assignee's avatar and squad name
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: assignee?.color ??
                                    textColor.withOpacity(0.2),
                                child: Text(
                                  assignee?.initials ?? '?',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  squad.name,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: textColor.withOpacity(0.8)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            ],
                          ),
                          const Spacer(),
                          // Display the most recent quest's title
                          Text(
                            mostRecentQuest?.title ?? "No recent activity",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
