import 'package:cloud_firestore/cloud_firestore.dart';

class Playlist {
  Playlist({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.code,
    required this.createdAt,
    required this.isActive,
    required this.memberUids,
  });

  final String id;
  final String name;
  final String ownerUid;
  final String code;
  final DateTime createdAt;
  final bool isActive;
  final List<String> memberUids;

  factory Playlist.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Playlist(
      id: doc.id,
      name: data['name'] ?? 'Untitled',
      ownerUid: data['ownerUid'] ?? '',
      code: data['code'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      memberUids: List<String>.from(data['memberUids'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ownerUid': ownerUid,
      'code': code,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'memberUids': memberUids,
    };
  }
}
