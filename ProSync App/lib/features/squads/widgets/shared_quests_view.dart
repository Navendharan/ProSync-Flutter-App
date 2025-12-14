import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/app/widgets/skeletons.dart';
import 'package:rxdart/rxdart.dart';
import 'squad_long_quest_card.dart';
import 'squad_quest_card.dart';

class SharedQuestsView extends StatelessWidget {
  final Squad squad;
  const SharedQuestsView({super.key, required this.squad});

  @override
  Widget build(BuildContext context) {
    final squadProvider = context.watch<SquadProvider>();

    return StreamBuilder<List<dynamic>>(
      stream: CombineLatestStream.combine2(
        squadProvider.getSquadLongQuests(squad.id),
        squadProvider.getQuestsForSquad(squad.id),
        (List<SquadLongQuest> longQuests, List<SharedQuest> sharedQuests) =>
            [longQuests, sharedQuests],
      ),
      builder: (context, snapshot) {
        // We define the list of slivers here based on the state
        List<Widget> slivers = [];

        if (snapshot.connectionState == ConnectionState.waiting) {
          // Loading State: Show Skeletons
          slivers = [
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: QuestSkeleton(),
                ),
                childCount: 3, // Show 3 skeletons
              ),
            ),
          ];
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          // Empty State (No Data)
          slivers = [
            const SliverFillRemaining(
              child: Center(child: Text("No quests yet.")),
            ),
          ];
        } else {
          // Data Loaded State
          final List<SquadLongQuest> longQuests = snapshot.data![0];
          final List<SharedQuest> sharedQuests = snapshot.data![1];

          if (longQuests.isEmpty && sharedQuests.isEmpty) {
            // Empty Lists
            slivers = [
              const SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text("No quests yet. Create one to begin!",
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
              )
            ];
          } else {
            // Populate Quests
            if (longQuests.isNotEmpty) {
              slivers.add(
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return SquadLongQuestCard(
                          quest: longQuests[index],
                          squad: squad,
                          index: index,
                        );
                      },
                      childCount: longQuests.length,
                    ),
                  ),
                ),
              );
            }

            if (sharedQuests.isNotEmpty) {
              slivers.add(
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return SquadQuestCard(
                          quest: sharedQuests[index],
                          squad: squad,
                          index: index,
                        );
                      },
                      childCount: sharedQuests.length,
                    ),
                  ),
                ),
              );
            }
          }
        }

        // CRITICAL FIX: Always return a CustomScrollView.
        // This wraps the slivers in a RenderBox, which satisfies the parent widget's requirements.
        return CustomScrollView(
          slivers: slivers,
        );
      },
    );
  }
}
