import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/app/providers/theme_provider.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/profile/widgets/task_achievement_card.dart';
import 'appearance_screen.dart';
import 'help_and_support_screen.dart';
import 'mood_stats_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildProfileHeader(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(context, 'Your Progress'),
                  const SizedBox(height: 16),
                  _buildProgressGrid(context),
                  const SizedBox(height: 24),
                  _buildXpBar(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context, 'Achievements'),
                  const SizedBox(height: 16),
                  _buildAchievementsGallery(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context, 'Settings'),
                  const SizedBox(height: 16),
                  _buildSettingsMenu(context, themeProvider),
                  const SizedBox(height: 100), // Padding for nav bar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.userModel?.name ?? 'User';

    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
            child: Icon(
              Icons.person,
              size: 50,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(userName, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Conquering quests, one task at a time.',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildProgressGrid(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildStatCard(
          context,
          value: authProvider.level.toString(),
          label: 'Level',
          icon: Icons.shield_outlined,
          gradient: const LinearGradient(
            colors: [
              Colors.blueAccent,
              Colors.greenAccent,
            ],
          ),
        ),
        _buildStatCard(
          context,
          value: authProvider.xp.toString(),
          label: 'XP',
          icon: Icons.star_outline,
          gradient: const LinearGradient(
            colors: [Colors.purpleAccent, Colors.blueAccent],
          ),
        ),
        _buildStatCard(
          context,
          value: '${authProvider.streak} days',
          label: 'Streak',
          icon: Icons.local_fire_department_outlined,
          gradient: const LinearGradient(
            colors: [Colors.redAccent, Colors.orangeAccent],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String value,
    required String label,
    required IconData icon,
    required Gradient gradient,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildXpBar(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();

    final currentLevelXp = authProvider.xp - authProvider.xpForCurrentLevel;
    final xpForLevel =
        authProvider.xpForNextLevel - authProvider.xpForCurrentLevel;
    final progress = xpForLevel > 0 ? currentLevelXp / xpForLevel : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Next Level', style: theme.textTheme.bodyLarge),
            Text(
              '$currentLevelXp / $xpForLevel XP',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: theme.colorScheme.surface,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsGallery(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          TaskAchievementCard(completedTasks: authProvider.completedTasks),
          _buildAchievementBadge(context, emoji: '🔥', label: '7-Day Streak'),
          _buildAchievementBadge(context, emoji: '🤝', label: 'Team Player'),
          _buildAchievementBadge(context, emoji: '🏆', label: 'Level 10'),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(
    BuildContext context, {
    required String emoji,
    required String label,
  }) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 90,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsMenu(BuildContext context, ThemeProvider themeProvider) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _buildSettingsMenuItem(
            context: context,
            leading: const Icon(Icons.palette_outlined),
            title: 'Appearance',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AppearanceScreen(),
                ),
              );
            },
          ),
          _buildSettingsMenuItem(
            context: context,
            leading: const Icon(Icons.insights_rounded),
            title: 'Mood Tracker',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MoodStatsScreen(),
                ),
              );
            },
          ),
          _buildSettingsMenuItem(
            context: context,
            leading: const Icon(Icons.help_outline),
            title: 'Help & Support',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const HelpAndSupportScreen(),
                ),
              );
            },
          ),
          _buildSettingsMenuItem(
            context: context,
            leading: const Icon(Icons.logout),
            title: 'Logout',
            isDestructive: true,
            onTap: () => authProvider.signOut(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsMenuItem({
    required BuildContext context,
    required String title,
    Widget? leading,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final color =
        isDestructive ? Colors.redAccent : theme.textTheme.bodyLarge?.color;

    Widget? finalLeading = leading;
    if (leading is Icon) {
      finalLeading = Icon(leading.icon, color: color, size: leading.size);
    }

    return ListTile(
      leading: finalLeading,
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(color: color),
      ),
      trailing:
          isDestructive ? null : const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
