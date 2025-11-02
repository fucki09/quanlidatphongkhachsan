import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String hotelName;
  final String placeName;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final double price;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final DateTime createdAt;
  final String? roomTypeName; // Tên loại phòng đã chọn
  final int? hotelId; // ID khách sạn
  final int? roomTypeId; // ID loại phòng
  bool isCheckedIn;
  bool isCheckedOut;

  Booking({
    required this.id,
    required this.hotelName,
    required this.placeName,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.price,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.createdAt,
    this.roomTypeName,
    this.hotelId,
    this.roomTypeId,
    this.isCheckedIn = false,
    this.isCheckedOut = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hotelName': hotelName,
      'placeName': placeName,
      'checkIn': checkIn.toIso8601String(),
      'checkOut': checkOut.toIso8601String(),
      'guests': guests,
      'price': price,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'createdAt': createdAt.toIso8601String(),
      'roomTypeName': roomTypeName,
      'hotelId': hotelId,
      'roomTypeId': roomTypeId,
      'isCheckedIn': isCheckedIn,
      'isCheckedOut': isCheckedOut,
    };
  }

  // Helper function để parse DateTime từ Firebase (hỗ trợ cả Timestamp và String)
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) {
      throw ArgumentError('DateTime value cannot be null');
    }
    
    // Nếu là Timestamp từ Firestore
    if (value is Timestamp) {
      return value.toDate();
    }
    
    // Nếu đã là DateTime
    if (value is DateTime) {
      return value;
    }
    
    // Nếu là String
    if (value is String) {
      return DateTime.parse(value);
    }
    
    throw ArgumentError('Cannot parse DateTime from type: ${value.runtimeType}');
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as String,
      hotelName: map['hotelName'] as String,
      placeName: map['placeName'] as String,
      checkIn: _parseDateTime(map['checkIn']),
      checkOut: _parseDateTime(map['checkOut']),
      guests: map['guests'] as int,
      price: (map['price'] as num).toDouble(),
      customerName: map['customerName'] as String,
      customerEmail: map['customerEmail'] as String,
      customerPhone: map['customerPhone'] as String,
      createdAt: _parseDateTime(map['createdAt']),
      roomTypeName: map['roomTypeName'] as String?,
      hotelId: map['hotelId'] as int?,
      roomTypeId: map['roomTypeId'] as int?,
      isCheckedIn: map['isCheckedIn'] as bool? ?? false,
      isCheckedOut: map['isCheckedOut'] as bool? ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory Booking.fromJson(String source) =>
      Booking.fromMap(json.decode(source));
}
