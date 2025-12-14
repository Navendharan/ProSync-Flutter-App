import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/notifications/providers/notification_provider.dart';
import 'package:prosync/features/notifications/models/notification_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notificationProvider = context.watch<NotificationProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Notifications', style: theme.textTheme.headlineMedium),
              if (notificationProvider.notifications.isNotEmpty)
                TextButton(
                  onPressed: () {
                    // Confirm before clearing all
                    showDialog(
                        context: context,
                        builder: (c) => AlertDialog(
                              title: const Text("Clear All?"),
                              content: const Text(
                                  "Are you sure you want to delete all notifications?"),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text("Cancel")),
                                TextButton(
                                    onPressed: () {
                                      notificationProvider
                                          .clearAllNotifications();
                                      Navigator.pop(c);
                                    },
                                    child: const Text("Clear",
                                        style: TextStyle(color: Colors.red))),
                              ],
                            ));
                  },
                  child: const Text('Clear All'),
                ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Use StreamBuilder or just the list from provider since it listens to stream
        // Provider approach is cleaner since we already subscribe in the provider init
        if (notificationProvider.notifications.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(child: Text("No notifications yet.")),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: notificationProvider.notifications.length,
            itemBuilder: (context, index) {
              final notification = notificationProvider.notifications[index];
              return _NotificationTile(notification: notification);
            },
          ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.read<NotificationProvider>();

    IconData icon;
    Color color;

    switch (notification.type) {
      case 'squad_invite':
        icon = Icons.group_add;
        color = Colors.blue;
        break;
      case 'squad_join':
        icon = Icons.person_add;
        color = Colors.purple;
        break;
      case 'task_completed':
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case 'chat_mention':
        icon = Icons.alternate_email;
        color = Colors.orange;
        break;
      default:
        icon = Icons.notifications;
        color = theme.colorScheme.primary;
    }

    return Dismissible(
      key: Key(notification.id),
      background: Container(
          color: Colors.red,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white)),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        // TODO: Add delete single notification method in provider if needed
        // For now, marking as read is the default interaction
        provider.markNotificationAsRead(notification.id);
      },
      child: ListTile(
        onTap: () {
          if (!notification.isRead) {
            provider.markNotificationAsRead(notification.id);
          }
          // Handle navigation based on type (We will add navigation logic here later)
        },
        leading: CircleAvatar(
          backgroundColor: notification.isRead
              ? theme.disabledColor.withOpacity(0.1)
              : color.withOpacity(0.1),
          child: Icon(
            icon,
            color: notification.isRead ? theme.disabledColor : color,
          ),
        ),
        title: Text(
          notification.title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight:
                notification.isRead ? FontWeight.normal : FontWeight.bold,
            color: notification.isRead ? theme.disabledColor : null,
          ),
        ),
        subtitle: Text(
          "${notification.body} • ${timeago.format(notification.createdAt.toDate())}",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: notification.isRead ? theme.disabledColor : null,
          ),
        ),
        trailing: !notification.isRead
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    color: theme.colorScheme.primary, shape: BoxShape.circle))
            : null,
      ),
    );
  }
}
