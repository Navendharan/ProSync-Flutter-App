import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/features/squads/models/chat_models.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';

class ChatView extends StatefulWidget {
  final String squadId;
  const ChatView({super.key, required this.squadId});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  ChatMessage? _replyingToMessage;

  void _sendMessage() {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user == null) return;

    context.read<SquadProvider>().sendMessage(
          squadId: widget.squadId,
          text: _messageController.text,
          senderId: authProvider.user!.uid,
          senderName: authProvider.user!.displayName ?? 'Anonymous',
          replyToMessageId: _replyingToMessage?.id,
          replyToText: _replyingToMessage?.text,
          replyToSenderName: _replyingToMessage?.senderName,
        );
    _messageController.clear();
    setState(() => _replyingToMessage = null);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onReply(ChatMessage message) =>
      setState(() => _replyingToMessage = message);
  void _onCancelReply() => setState(() => _replyingToMessage = null);

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final squadProvider = context.watch<SquadProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<ChatMessage>>(
            stream: squadProvider.getChatMessages(widget.squadId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Say hi!"));
              }
              final messages = snapshot.data!;
              return ListView.builder(
                controller: _scrollController,
                reverse: true,
                padding: const EdgeInsets.all(16.0),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return _MessageBubble(
                    message: message,
                    onReply: _onReply,
                    currentUserId: authProvider.user?.uid ?? '',
                    squadId: widget.squadId,
                  );
                },
              );
            },
          ),
        ),
        _MessageInputField(
          controller: _messageController,
          onSend: _sendMessage,
          replyingToMessage: _replyingToMessage,
          onCancelReply: _onCancelReply,
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final Function(ChatMessage) onReply;
  final String currentUserId;
  final String squadId;

  const _MessageBubble(
      {required this.message,
      required this.onReply,
      required this.currentUserId,
      required this.squadId});

  @override
  Widget build(BuildContext context) {
    final isCurrentUser = message.senderId == currentUserId;

    return GestureDetector(
      onLongPress: () => _showMessageActions(
          context, message, isCurrentUser, onReply, squadId),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment:
              isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isCurrentUser)
              Consumer<SquadProvider>(
                builder: (context, squadProvider, child) {
                  final sender = squadProvider.getUserById(message.senderId);
                  return CircleAvatar(
                    backgroundColor: sender?.color ?? Colors.grey,
                    child: Text(sender?.initials ?? '?',
                        style: const TextStyle(color: Colors.white)),
                  );
                },
              ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: isCurrentUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!isCurrentUser)
                    Text(message.senderName,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  if (message.replyToMessageId != null)
                    _ReplyPreview(
                      replyToSenderName: message.replyToSenderName ?? 'User',
                      replyToText: message.replyToText ?? '',
                    ),
                  _MessageContent(
                      message: message, isCurrentUser: isCurrentUser),
                  const SizedBox(height: 4),
                  _MessageTimestamp(message: message),
                  if (message.reactions.isNotEmpty)
                    _Reactions(
                      message: message,
                      squadId: squadId,
                      currentUserId: currentUserId,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showMessageActions(BuildContext context, ChatMessage message,
    bool isCurrentUser, Function(ChatMessage) onReply, String squadId) {
  final squadProvider = context.read<SquadProvider>();
  final authProvider = context.read<AuthProvider>();

  showModalBottomSheet(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
                leading: const Icon(Icons.reply),
                title: const Text('Reply'),
                onTap: () {
                  Navigator.pop(context);
                  onReply(message);
                }),
            if (isCurrentUser)
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete'),
                onTap: () {
                  squadProvider.deleteMessage(squadId, message.id);
                  Navigator.pop(context);
                },
              ),
            const Divider(),
            _ReactionPicker(onEmojiSelected: (emoji) {
              squadProvider.toggleReaction(
                  squadId, message.id, emoji, authProvider.user!.uid);
              Navigator.pop(context);
            }),
          ],
        ),
      );
    },
  );
}

class _ReplyPreview extends StatelessWidget {
  final String replyToSenderName;
  final String replyToText;
  const _ReplyPreview(
      {required this.replyToSenderName, required this.replyToText});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(replyToSenderName,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(replyToText,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _MessageContent extends StatelessWidget {
  final ChatMessage message;
  final bool isCurrentUser;
  const _MessageContent({required this.message, required this.isCurrentUser});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? theme.colorScheme.primary
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message.text,
        style: TextStyle(
          color: isCurrentUser
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _MessageTimestamp extends StatelessWidget {
  final ChatMessage message;
  const _MessageTimestamp({required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.isEdited)
          Text('edited · ',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).hintColor)),
        Text(DateFormat('h:mm a').format(message.timestamp.toDate().toLocal()),
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).hintColor)),
      ],
    );
  }
}

class _Reactions extends StatelessWidget {
  final ChatMessage message;
  final String squadId;
  final String currentUserId;
  const _Reactions(
      {required this.message,
      required this.squadId,
      required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final squadProvider = context.read<SquadProvider>();
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Wrap(
        spacing: 4,
        children: message.reactions.entries.map((entry) {
          final emoji = entry.key;
          final userIds = List<String>.from(entry.value);
          final hasReacted = userIds.contains(currentUserId);

          return GestureDetector(
            onTap: () => squadProvider.toggleReaction(
                squadId, message.id, emoji, currentUserId),
            child: Chip(
              label: Text('$emoji ${userIds.length}'),
              backgroundColor: hasReacted
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                  : Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              labelStyle: TextStyle(
                  fontSize: 12,
                  color: hasReacted
                      ? Theme.of(context).colorScheme.primary
                      : null),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MessageInputField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final ChatMessage? replyingToMessage;
  final VoidCallback onCancelReply;

  const _MessageInputField({
    required this.controller,
    required this.onSend,
    this.replyingToMessage,
    required this.onCancelReply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor, width: 0.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (replyingToMessage != null)
              _ReplyInputPreview(
                  message: replyingToMessage!, onCancel: onCancelReply),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.multiline,
                    maxLines: 5,
                    minLines: 1,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      filled: true,
                      fillColor: theme.colorScheme.surface.withOpacity(0.8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.mic_none),
                  onPressed: () {
                    // Placeholder for audio messages
                  },
                  color: theme.iconTheme.color,
                ),
                IconButton(
                  icon: Icon(Icons.send, color: theme.colorScheme.primary),
                  onPressed: onSend,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyInputPreview extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onCancel;
  const _ReplyInputPreview({required this.message, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.reply,
              size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Replying to ${message.senderName}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary)),
                Text(message.text,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
              icon: const Icon(Icons.close, size: 16), onPressed: onCancel),
        ],
      ),
    );
  }
}

class _ReactionPicker extends StatelessWidget {
  final Function(String) onEmojiSelected;
  const _ReactionPicker({required this.onEmojiSelected});

  @override
  Widget build(BuildContext context) {
    final reactions = ['👍', '❤️', '😂', '😮', '😢', '🎉'];
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: reactions
            .map((emoji) => IconButton(
                  icon: Text(emoji, style: const TextStyle(fontSize: 24)),
                  onPressed: () => onEmojiSelected(emoji),
                ))
            .toList(),
      ),
    );
  }
}
