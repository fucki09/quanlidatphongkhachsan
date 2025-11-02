import 'package:firebase_database/firebase_database.dart';
import '../models/message.dart';

class MessageServiceRTDB {
  late final DatabaseReference _database;
  
  MessageServiceRTDB() {
    _database = FirebaseDatabase.instanceFor(
      app: FirebaseDatabase.instance.app,
      databaseURL: 'https://doanmonhoc-95bfb-default-rtdb.asia-southeast1.firebasedatabase.app',
    ).ref();
  }

  // Stream messages theo booking ID (realtime)
  Stream<List<Message>> streamMessages(String bookingId) {
    return _database
        .child('messages')
        .orderByChild('bookingId')
        .equalTo(bookingId)
        .onValue
        .map((event) {
      final snapshot = event.snapshot;
      if (snapshot.value == null) return <Message>[];
      
      final messages = <Message>[];
      if (snapshot.value is Map) {
        final data = snapshot.value as Map;
        for (var entry in data.entries) {
          try {
            messages.add(Message.fromMap(Map<String, dynamic>.from(entry.value as Map)));
          } catch (e) {
            print('Error parsing message: $e');
          }
        }
      }
      
      // Sort by timestamp
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    });
  }

  // Load messages theo booking ID (one-time)
  Future<List<Message>> loadMessages(String bookingId) async {
    try {
      final snapshot = await _database
          .child('messages')
          .orderByChild('bookingId')
          .equalTo(bookingId)
          .get();
      
      if (snapshot.value == null) return [];
      
      final messages = <Message>[];
      if (snapshot.value is Map) {
        final data = snapshot.value as Map;
        for (var entry in data.entries) {
          try {
            messages.add(Message.fromMap(Map<String, dynamic>.from(entry.value as Map)));
          } catch (e) {
            print('Error parsing message: $e');
          }
        }
      }
      
      // Sort by timestamp
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    } catch (e) {
      print('Error loading messages: $e');
      return [];
    }
  }

  // Gửi tin nhắn mới
  Future<String?> sendMessage(Message message) async {
    try {
      final messageRef = _database.child('messages').push();
      await messageRef.set(message.toMap());
      print('✅ Đã gửi tin nhắn với ID: ${messageRef.key}');
      return messageRef.key;
    } catch (e) {
      print('❌ Lỗi gửi tin nhắn: $e');
      rethrow;
    }
  }

  // Xóa tin nhắn
  Future<void> deleteMessage(String messageId) async {
    try {
      await _database.child('messages').child(messageId).remove();
      print('✅ Đã xóa tin nhắn: $messageId');
    } catch (e) {
      print('❌ Lỗi xóa tin nhắn: $e');
      rethrow;
    }
  }
}

