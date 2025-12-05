import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message.dart';
import '../models/playlist.dart';
import '../models/queue_item.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _playlists =>
      _db.collection('playlists');

  Future<void> createUserProfile({
    required User user,
    required String displayName,
  }) async {
    await _users.doc(user.uid).set({
      'displayName': displayName,
      'createdAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  Stream<List<Playlist>> streamPlaylistsForUser(String uid) {
    return _playlists
        .where('memberUids', arrayContains: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Playlist.fromDoc).toList());
  }

  Stream<Playlist?> streamPlaylist(String playlistId) {
    return _playlists
        .doc(playlistId)
        .snapshots()
        .map((doc) => doc.exists ? Playlist.fromDoc(doc) : null);
  }

  Future<Playlist> createPlaylist({
    required String name,
    required User owner,
  }) async {
    final code = _generateCode();
    final docRef = _playlists.doc();
    final playlist = Playlist(
      id: docRef.id,
      name: name,
      ownerUid: owner.uid,
      code: code,
      createdAt: DateTime.now(),
      isActive: true,
      memberUids: [owner.uid],
    );

    await docRef.set(playlist.toMap());
    await _addMemberRecord(
      playlistId: docRef.id,
      uid: owner.uid,
      displayName: owner.displayName ?? 'User',
    );
    return playlist;
  }

  Future<bool> joinPlaylistByCode({
    required String code,
    required User user,
  }) async {
    final normalized = code.toUpperCase().trim();
    final query = await _playlists
        .where('code', isEqualTo: normalized)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return false;
    final doc = query.docs.first;
    await doc.reference.update({
      'memberUids': FieldValue.arrayUnion([user.uid]),
    });
    await _addMemberRecord(
      playlistId: doc.id,
      uid: user.uid,
      displayName: user.displayName ?? 'User',
    );
    return true;
  }

  Stream<List<QueueItem>> streamQueue(String playlistId) {
    return _playlists
        .doc(playlistId)
        .collection('queue')
        .orderBy('addedAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => QueueItem.sortByVotes(
            snapshot.docs.map(QueueItem.fromDoc).toList(),
          ),
        );
  }

  Future<void> addQueueItem(String playlistId, QueueItem item) async {
    await _playlists.doc(playlistId).collection('queue').add(item.toMap());
  }

  Future<void> voteOnQueueItem({
    required String playlistId,
    required String queueItemId,
    required int delta,
  }) async {
    final doc = _playlists.doc(playlistId).collection('queue').doc(queueItemId);
    await doc.update({'votes': FieldValue.increment(delta)});
  }

  Future<void> updateQueueStatus({
    required String playlistId,
    required String queueItemId,
    required String status,
  }) async {
    final doc = _playlists.doc(playlistId).collection('queue').doc(queueItemId);
    await doc.update({'status': status});
  }

  Stream<List<ChatMessage>> streamMessages(String playlistId) {
    return _playlists
        .doc(playlistId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ChatMessage.fromDoc).toList());
  }

  Future<void> sendMessage({
    required String playlistId,
    required ChatMessage message,
  }) async {
    await _playlists
        .doc(playlistId)
        .collection('messages')
        .add(message.toMap());
  }

  Future<void> deletePlaylist({
    required String playlistId,
    required String requesterUid,
  }) async {
    final playlistRef = _playlists.doc(playlistId);
    final snapshot = await playlistRef.get();
    if (!snapshot.exists) {
      throw Exception('Playlist not found');
    }
    final data = snapshot.data()!;
    if (data['ownerUid'] != requesterUid) {
      throw Exception('Only the owner can delete this playlist');
    }

    await _deleteCollection(playlistRef.collection('members'));
    await _deleteCollection(playlistRef.collection('queue'));
    await _deleteCollection(playlistRef.collection('messages'));
    await playlistRef.delete();
  }

  Future<void> _deleteCollection(
    CollectionReference<Map<String, dynamic>> collection, {
    int batchSize = 500,
  }) async {
    while (true) {
      final query = await collection.limit(batchSize).get();
      if (query.docs.isEmpty) break;
      final batch = _db.batch();
      for (final doc in query.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<void> _addMemberRecord({
    required String playlistId,
    required String uid,
    required String displayName,
  }) async {
    await _playlists.doc(playlistId).collection('members').doc(uid).set({
      'displayName': displayName,
      'joinedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }
}
