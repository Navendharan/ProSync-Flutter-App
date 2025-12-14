import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/notifications/providers/notification_provider.dart';
import 'package:prosync/features/notifications/screens/notifications_screen.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';

class HomeHeader extends StatelessWidget {
  final VoidCallback onProfileTapped;
  const HomeHeader({super.key, required this.onProfileTapped});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.user?.displayName ?? 'User';

    // Watch the notification provider for changes
    final notificationProvider = context.watch<NotificationProvider>();
    final unreadCount = notificationProvider.unreadCount;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _getGreeting(),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              userName,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
        Row(
          children: [
            PopupMenuButton(
              icon: Badge(
                label: Text(unreadCount.toString()),
                isLabelVisible: unreadCount > 0,
                child: Icon(
                  Icons.notifications_none_outlined,
                  color: theme.iconTheme.color,
                  size: 28,
                ),
              ),
              offset: const Offset(0, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              // Constraints to make the popup look like a dropdown sheet
              constraints: const BoxConstraints(
                minWidth: 350,
                maxWidth: 350,
                maxHeight: 500, // Limit height so it scrolls
              ),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  enabled: false, // Disable tap on the container itself
                  padding: EdgeInsets.zero,
                  child: NotificationsScreen(),
                ),
              ],
            ),
            const SizedBox(width: 16), // Add spacing
            GestureDetector(
              onTap: onProfileTapped,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  Icons.person_outline,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
