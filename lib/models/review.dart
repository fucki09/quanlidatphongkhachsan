import 'dart:convert';

class Review {
  final String id;
  final String bookingId; // ID của booking
  final String hotelName;
  final String hotelId; // ID hoặc tên hotel để link
  final String customerName;
  final String customerEmail;
  final int rating; // 1-5 sao
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.bookingId,
    required this.hotelName,
    required this.hotelId,
    required this.customerName,
    required this.customerEmail,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'hotelName': hotelName,
      'hotelId': hotelId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as String,
      bookingId: map['bookingId'] as String,
      hotelName: map['hotelName'] as String,
      hotelId: map['hotelId'] as String,
      customerName: map['customerName'] as String,
      customerEmail: map['customerEmail'] as String,
      rating: map['rating'] as int,
      comment: map['comment'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory Review.fromJson(String source) => Review.fromMap(json.decode(source));
}

