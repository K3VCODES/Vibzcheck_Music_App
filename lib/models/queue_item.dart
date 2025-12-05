import 'package:cloud_firestore/cloud_firestore.dart';

class QueueItem {
  QueueItem({
    required this.id,
    required this.trackId,
    required this.title,
    required this.artist,
    required this.album,
    required this.imageUrl,
    required this.addedByUid,
    required this.addedAt,
    required this.votes,
    required this.moodTag,
    required this.genreTag,
    required this.status,
  });

  final String id;
  final String trackId;
  final String title;
  final String artist;
  final String album;
  final String imageUrl;
  final String addedByUid;
  final DateTime addedAt;
  final int votes;
  final String moodTag;
  final String genreTag;
  final String status; // queued | playing | played

  factory QueueItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return QueueItem(
      id: doc.id,
      trackId: data['trackId'] ?? '',
      title: data['title'] ?? '',
      artist: data['artist'] ?? '',
      album: data['album'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      addedByUid: data['addedByUid'] ?? '',
      addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      votes: (data['votes'] ?? 0) as int,
      moodTag: data['moodTag'] ?? 'Unknown',
      genreTag: data['genreTag'] ?? 'Unknown',
      status: data['status'] ?? 'queued',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'trackId': trackId,
      'title': title,
      'artist': artist,
      'album': album,
      'imageUrl': imageUrl,
      'addedByUid': addedByUid,
      'addedAt': Timestamp.fromDate(addedAt),
      'votes': votes,
      'moodTag': moodTag,
      'genreTag': genreTag,
      'status': status,
    };
  }

  static List<QueueItem> sortByVotes(List<QueueItem> items) {
    final sorted = [...items];
    sorted.sort((a, b) {
      final voteCompare = b.votes.compareTo(a.votes);
      if (voteCompare != 0) return voteCompare;
      return a.addedAt.compareTo(b.addedAt);
    });
    return sorted;
  }
}
