import 'package:flutter_test/flutter_test.dart';
import 'package:vibzcheck/models/queue_item.dart';

void main() {
  test('Queue items sort by votes then time', () {
    final now = DateTime.now();
    final items = [
      QueueItem(
        id: 'a',
        trackId: '1',
        title: 'Song A',
        artist: 'Artist',
        album: 'Album',
        imageUrl: '',
        addedByUid: 'u1',
        addedAt: now.subtract(const Duration(minutes: 1)),
        votes: 2,
        moodTag: 'Happy',
        genreTag: 'Unknown',
        status: 'queued',
      ),
      QueueItem(
        id: 'b',
        trackId: '2',
        title: 'Song B',
        artist: 'Artist',
        album: 'Album',
        imageUrl: '',
        addedByUid: 'u2',
        addedAt: now,
        votes: 3,
        moodTag: 'Hype',
        genreTag: 'Unknown',
        status: 'queued',
      ),
      QueueItem(
        id: 'c',
        trackId: '3',
        title: 'Song C',
        artist: 'Artist',
        album: 'Album',
        imageUrl: '',
        addedByUid: 'u3',
        addedAt: now.subtract(const Duration(minutes: 5)),
        votes: 3,
        moodTag: 'Chill',
        genreTag: 'Unknown',
        status: 'queued',
      ),
    ];

    final sorted = QueueItem.sortByVotes(items);

    expect(sorted.first.id, 'c');
    expect(sorted[1].id, 'b');
    expect(sorted[2].id, 'a');
  });
}
