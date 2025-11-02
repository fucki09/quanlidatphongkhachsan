import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message.dart';

class MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream messages theo booking ID (realtime)
  Stream<List<Message>> streamMessages(String bookingId) {
    return _firestore
        .collection('messages')
        .where('bookingId', isEqualTo: bookingId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return Message.fromMap(data);
            }).toList());
  }

  // Load messages theo booking ID (one-time)
  Future<List<Message>> loadMessages(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('messages')
          .where('bookingId', isEqualTo: bookingId)
          .orderBy('timestamp', descending: false)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Message.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading messages: $e');
      return [];
    }
  }

  // Gửi tin nhắn mới
  Future<String?> sendMessage(Message message) async {
    try {
      final docRef = await _firestore.collection('messages').add(message.toMap());
      print('✅ Đã gửi tin nhắn với ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Lỗi gửi tin nhắn: $e');
      rethrow;
    }
  }

  // Xóa tin nhắn
  Future<void> deleteMessage(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).delete();
      print('✅ Đã xóa tin nhắn: $messageId');
    } catch (e) {
      print('❌ Lỗi xóa tin nhắn: $e');
      rethrow;
    }
  }
}

