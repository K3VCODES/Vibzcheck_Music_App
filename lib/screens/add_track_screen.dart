import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/queue_item.dart';
import '../models/spotify_track.dart';
import '../services/firestore_service.dart';
import '../services/spotify_service.dart';

class AddTrackScreen extends StatefulWidget {
  const AddTrackScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  State<AddTrackScreen> createState() => _AddTrackScreenState();
}

class _AddTrackScreenState extends State<AddTrackScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<SpotifyTrack> _results = [];
  bool _loading = false;
  bool _adding = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final spotify = context.read<SpotifyService>();
    setState(() {
      _loading = true;
    });
    try {
      final tracks = await spotify.searchTracks(_searchController.text.trim());
      setState(() => _results = tracks);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Search failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addTrack(SpotifyTrack track) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final firestore = context.read<FirestoreService>();
    final spotify = context.read<SpotifyService>();
    setState(() => _adding = true);
    try {
      final mood = await spotify.fetchMoodTag(track.id);
      final item = QueueItem(
        id: '',
        trackId: track.id,
        title: track.title,
        artist: track.artist,
        album: track.album,
        imageUrl: track.imageUrl,
        addedByUid: user.uid,
        addedAt: DateTime.now(),
        votes: 0,
        moodTag: mood,
        genreTag: 'Unknown',
        status: 'queued',
      );
      await firestore.addQueueItem(widget.playlistId, item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${track.title} added to queue')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Add failed: $e')));
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a song')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search tracks',
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                IconButton(
                  onPressed: _loading ? null : _search,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              const LinearProgressIndicator()
            else
              Expanded(
                child: _results.isEmpty
                    ? const Center(child: Text('Search Spotify for a track'))
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final track = _results[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundImage: track.imageUrl.isNotEmpty
                                    ? NetworkImage(track.imageUrl)
                                    : null,
                                child: track.imageUrl.isEmpty
                                    ? const Icon(Icons.music_note)
                                    : null,
                              ),
                              title: Text(track.title),
                              subtitle: Text(
                                '${track.artist} • ${track.album}',
                              ),
                              trailing: ElevatedButton(
                                onPressed: _adding
                                    ? null
                                    : () => _addTrack(track),
                                child: _adding
                                    ? const SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Queue'),
                              ),
                            ),
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
