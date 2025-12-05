import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/message.dart';
import '../models/playlist.dart';
import '../models/queue_item.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'add_track_screen.dart';

class PlaylistRoomScreen extends StatefulWidget {
  const PlaylistRoomScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  State<PlaylistRoomScreen> createState() => _PlaylistRoomScreenState();
}

class _PlaylistRoomScreenState extends State<PlaylistRoomScreen> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final user = context.read<AuthService>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlist Room'),
        actions: [
          StreamBuilder<Playlist?>(
            stream: firestore.streamPlaylist(widget.playlistId),
            builder: (context, snapshot) {
              final playlist = snapshot.data;
              final canDelete =
                  playlist != null &&
                  user != null &&
                  playlist.ownerUid == user.uid;
              if (!canDelete) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    _confirmDelete(context, firestore, user!);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Playlist'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddTrackScreen(playlistId: widget.playlistId),
          ),
        ),
        icon: const Icon(Icons.search),
        label: const Text('Add song'),
      ),
      body: StreamBuilder<Playlist?>(
        stream: firestore.streamPlaylist(widget.playlistId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final playlist = snapshot.data;
          if (playlist == null) {
            return const Center(child: Text('Playlist not found'));
          }
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playlist.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Code: ${playlist.code}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: StreamBuilder<List<QueueItem>>(
                    stream: firestore.streamQueue(widget.playlistId),
                    builder: (context, queueSnapshot) {
                      if (queueSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final queueItems = queueSnapshot.data ?? [];
                      final nowPlaying = _resolveNowPlaying(queueItems);
                      return Column(
                        children: [
                          _NowPlayingCard(item: nowPlaying),
                          const SizedBox(height: 8),
                          Expanded(
                            child: queueItems.isEmpty
                                ? const Center(
                                    child: Text('Queue is empty. Add a track!'),
                                  )
                                : ListView.builder(
                                    itemCount: queueItems.length,
                                    itemBuilder: (context, index) {
                                      final item = queueItems[index];
                                      return Card(
                                        child: ListTile(
                                          leading: CircleAvatar(
                                            backgroundImage:
                                                item.imageUrl.isNotEmpty
                                                ? NetworkImage(item.imageUrl)
                                                : null,
                                            child: item.imageUrl.isEmpty
                                                ? const Icon(Icons.music_note)
                                                : null,
                                          ),
                                          title: Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          titleTextStyle: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${item.artist} • ${item.album}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                'Mood: ${item.moodTag}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                          trailing: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                visualDensity:
                                                    VisualDensity.compact,
                                                constraints:
                                                    const BoxConstraints(
                                                      minWidth: 32,
                                                      minHeight: 32,
                                                    ),
                                                icon: const Icon(
                                                  Icons.arrow_upward,
                                                ),
                                                onPressed: () =>
                                                    firestore.voteOnQueueItem(
                                                      playlistId:
                                                          widget.playlistId,
                                                      queueItemId: item.id,
                                                      delta: 1,
                                                    ),
                                              ),
                                              Text(item.votes.toString()),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                visualDensity:
                                                    VisualDensity.compact,
                                                constraints:
                                                    const BoxConstraints(
                                                      minWidth: 32,
                                                      minHeight: 32,
                                                    ),
                                                icon: const Icon(
                                                  Icons.arrow_downward,
                                                ),
                                                onPressed: () =>
                                                    firestore.voteOnQueueItem(
                                                      playlistId:
                                                          widget.playlistId,
                                                      queueItemId: item.id,
                                                      delta: -1,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Chat'),
                      const SizedBox(height: 8),
                      Expanded(
                        child: StreamBuilder<List<ChatMessage>>(
                          stream: firestore.streamMessages(widget.playlistId),
                          builder: (context, chatSnapshot) {
                            final messages = chatSnapshot.data ?? [];
                            return ListView.builder(
                              reverse: false,
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index];
                                return ListTile(
                                  dense: true,
                                  title: Text(message.displayName),
                                  subtitle: Text(message.text),
                                  trailing: Text(
                                    '${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              decoration: const InputDecoration(
                                hintText: 'Say something',
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: user == null
                                ? null
                                : () async {
                                    final text = _messageController.text.trim();
                                    if (text.isEmpty) return;
                                    _messageController.clear();
                                    await firestore.sendMessage(
                                      playlistId: widget.playlistId,
                                      message: ChatMessage(
                                        id: '',
                                        uid: user.uid,
                                        displayName: user.displayName ?? 'User',
                                        text: text,
                                        createdAt: DateTime.now(),
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  QueueItem? _resolveNowPlaying(List<QueueItem> queue) {
    if (queue.isEmpty) return null;
    final playing = queue.where((q) => q.status == 'playing');
    if (playing.isNotEmpty) return playing.first;
    return queue.first;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    FirestoreService firestore,
    User requester,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete playlist?'),
          content: const Text(
            'This will permanently delete the playlist, queue, and chat history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await firestore.deletePlaylist(
        playlistId: widget.playlistId,
        requesterUid: requester.uid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Playlist deleted')));
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
    }
  }
}

class _NowPlayingCard extends StatelessWidget {
  const _NowPlayingCard({required this.item});

  final QueueItem? item;

  @override
  Widget build(BuildContext context) {
    if (item == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.pause_circle),
            SizedBox(width: 8),
            Text('Nothing playing yet'),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundImage: item!.imageUrl.isNotEmpty
                ? NetworkImage(item!.imageUrl)
                : null,
            child: item!.imageUrl.isEmpty ? const Icon(Icons.music_note) : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item!.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(item!.artist),
                Text('Mood: ${item!.moodTag}'),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Votes'),
              Text(
                item!.votes.toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
