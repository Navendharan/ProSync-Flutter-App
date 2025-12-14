import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/squads/models/squad_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/squads/screens/create_quest_screen.dart';
import 'package:prosync/features/squads/widgets/chat_view.dart';
import 'package:prosync/features/squads/widgets/shared_quests_view.dart';
import 'package:prosync/features/squads/models/chat_models.dart';

class SquadHubScreen extends StatefulWidget {
  final Squad squad;

  const SquadHubScreen({
    super.key,
    required this.squad,
  });

  @override
  State<SquadHubScreen> createState() => _SquadHubScreenState();
}

class _SquadHubScreenState extends State<SquadHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    // Optimized call using the new batching logic in SquadProvider
    Provider.of<SquadProvider>(context, listen: false)
        .fetchAndCacheUsers(widget.squad.members);
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index != _currentTabIndex) {
        setState(() {
          _currentTabIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCreateQuestSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.6)
                : Colors.white.withOpacity(0.7),
            child: DraggableScrollableSheet(
              initialChildSize: 0.9,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (context, scrollController) => CreateQuestScreen(
                squad: widget.squad,
                scrollController: scrollController,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddMemberDialog() {
    final emailController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Member'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailController,
                  decoration:
                      const InputDecoration(hintText: "Enter user's email"),
                  keyboardType: TextInputType.emailAddress,
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: CircularProgressIndicator(),
                  )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (emailController.text.isNotEmpty) {
                          setState(() => isLoading = true);
                          try {
                            await context
                                .read<SquadProvider>()
                                .addMemberByEmail(widget.squad.id,
                                    emailController.text.trim());
                            if (mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Member added successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed: ${e.toString()}'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => isLoading = false);
                          }
                        }
                      },
                child: const Text('Add'),
              ),
            ],
          );
        });
      },
    );
  }

  void _showSquadIdDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Squad ID'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Share this ID with friends so they can join:"),
              const SizedBox(height: 10),
              SelectableText(
                widget.squad.id,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.squad.id));
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Squad ID copied to clipboard!'),
                  ),
                );
              },
              child: const Text('Copy ID'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _leaveSquad() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Squad?'),
        content: const Text(
            'Are you sure you want to leave this squad? You will lose access to quests and chat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final userId = context.read<AuthProvider>().user!.uid;
      await context.read<SquadProvider>().leaveSquad(widget.squad.id, userId);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Hero(
        tag: 'squad-card-${widget.squad.id}',
        child: Material(
          type: MaterialType.transparency,
          child: NestedScrollView(
            headerSliverBuilder:
                (BuildContext context, bool innerBoxIsScrolled) {
              return <Widget>[
                SliverAppBar(
                  title: Text(widget.squad.name,
                      style: theme.textTheme.headlineMedium),
                  pinned: true,
                  floating: true,
                  forceElevated: innerBoxIsScrolled,
                  actions: [
                    PopupMenuButton<int>(
                      onSelected: (item) {
                        if (item == 0) {
                          _showAddMemberDialog();
                        } else if (item == 1) {
                          _showSquadIdDialog();
                        } else if (item == 2) {
                          _leaveSquad();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem<int>(
                          value: 0,
                          child: Text('Add Member'),
                        ),
                        const PopupMenuItem<int>(
                          value: 1,
                          child: Text('Share Squad ID'),
                        ),
                        const PopupMenuItem<int>(
                          value: 2,
                          child: Text('Leave Squad'),
                        ),
                      ],
                    ),
                  ],
                  bottom: TabBar(
                    controller: _tabController,
                    indicator: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: isDarkMode
                          ? theme.colorScheme.primary.withOpacity(0.3)
                          : theme.colorScheme.primary.withOpacity(0.1),
                    ),
                    indicatorPadding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: theme.colorScheme.primary,
                    unselectedLabelColor: theme.hintColor,
                    tabs: const [
                      Tab(text: 'Quests'),
                      Tab(text: 'Chat'),
                      Tab(text: 'Ranks'),
                    ],
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                SharedQuestsView(squad: widget.squad),
                ChatView(squadId: widget.squad.id),
                _buildLeaderboardView(context),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _currentTabIndex == 0
          ? FloatingActionButton(
              onPressed: _showCreateQuestSheet,
              elevation: 4.0,
              shape: const CircleBorder(),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.add, color: Colors.white),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildLeaderboardView(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<List<ChatUser>>(
      stream:
          context.read<SquadProvider>().getSquadLeaderboard(widget.squad.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No members to rank yet."));
        }
        final members = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: members.length,
          itemBuilder: (context, index) {
            final user = members[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: user.color.withOpacity(0.2),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: user.color),
                  ),
                ),
                title: Text(user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: Text(
                  '${user.xp} XP',
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
