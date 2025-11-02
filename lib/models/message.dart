import 'dart:convert';

class Message {
  final String id;
  final String bookingId; // ID của booking
  final String senderEmail; // Email người gửi
  final String senderName; // Tên người gửi
  final String senderRole; // 'customer', 'employee', 'admin'
  final String content; // Nội dung tin nhắn
  final DateTime timestamp; // Thời gian gửi

  Message({
    required this.id,
    required this.bookingId,
    required this.senderEmail,
    required this.senderName,
    required this.senderRole,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'senderEmail': senderEmail,
      'senderName': senderName,
      'senderRole': senderRole,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] as String,
      bookingId: map['bookingId'] as String,
      senderEmail: map['senderEmail'] as String,
      senderName: map['senderName'] as String,
      senderRole: map['senderRole'] as String,
      content: map['content'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory Message.fromJson(String source) => Message.fromMap(json.decode(source));

  bool get isOwnMessage => senderEmail == _currentUserEmail;
  
  // This will be set by the service or screen
  static String _currentUserEmail = '';
  static void setCurrentUser(String email) {
    _currentUserEmail = email;
  }
}

