import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.uid,
    required this.displayName,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String displayName;
  final String text;
  final DateTime createdAt;

  factory ChatMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ChatMessage(
      id: doc.id,
      uid: data['uid'] ?? '',
      displayName: data['displayName'] ?? '',
      text: data['text'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
