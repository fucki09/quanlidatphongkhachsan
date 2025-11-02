import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hotel.dart';

class HotelService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Load tất cả hotels từ Firestore
  Future<List<Hotel>> loadHotels() async {
    try {
      final snapshot = await _firestore.collection('hotels').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Hotel.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading hotels from Firestore: $e');
      return [];
    }
  }

  // Load hotels theo thành phố
  Future<List<Hotel>> loadHotelsByCity(String city) async {
    try {
      final snapshot = await _firestore
          .collection('hotels')
          .where('city', isEqualTo: city)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Hotel.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading hotels by city: $e');
      return [];
    }
  }

  // Lấy hotel theo ID
  Future<Hotel?> getHotelById(int hotelId) async {
    try {
      final snapshot = await _firestore
          .collection('hotels')
          .where('id', isEqualTo: hotelId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return Hotel.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Error getting hotel: $e');
      return null;
    }
  }

  // Thêm hotel mới vào Firestore
  Future<String?> addHotel(Hotel hotel) async {
    try {
      // Tạo document mới với ID tự động
      final docRef = await _firestore.collection('hotels').add(hotel.toMap());
      print('✅ Đã thêm hotel vào Firestore với ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Lỗi thêm hotel: $e');
      rethrow;
    }
  }

  // Cập nhật hotel
  Future<void> updateHotel(String hotelIdStr, Hotel hotel) async {
    try {
      final snapshot = await _firestore
          .collection('hotels')
          .where('id', isEqualTo: int.parse(hotelIdStr))
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.update(hotel.toMap());
        print('✅ Đã cập nhật hotel: $hotelIdStr');
      } else {
        throw Exception('Hotel not found');
      }
    } catch (e) {
      print('❌ Lỗi cập nhật hotel: $e');
      rethrow;
    }
  }

  // Xóa hotel
  Future<void> deleteHotel(String hotelIdStr) async {
    try {
      final snapshot = await _firestore
          .collection('hotels')
          .where('id', isEqualTo: int.parse(hotelIdStr))
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.delete();
        print('✅ Đã xóa hotel: $hotelIdStr');
      } else {
        throw Exception('Hotel not found');
      }
    } catch (e) {
      print('❌ Lỗi xóa hotel: $e');
      rethrow;
    }
  }

  // Xóa TẤT CẢ hotels (dùng cho testing/reset)
  Future<void> deleteAllHotels() async {
    try {
      final snapshot = await _firestore.collection('hotels').get();
      final batch = _firestore.batch();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('✅ Đã xóa ${snapshot.docs.length} hotels');
    } catch (e) {
      print('❌ Lỗi xóa tất cả hotels: $e');
      rethrow;
    }
  }
}
