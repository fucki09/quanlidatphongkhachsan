import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Load tất cả reviews
  Future<List<Review>> loadReviews() async {
    try {
      final snapshot = await _firestore.collection('reviews').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Review.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading reviews: $e');
      return [];
    }
  }

  // Load reviews theo hotel ID
  Future<List<Review>> loadReviewsByHotel(String hotelId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('hotelId', isEqualTo: hotelId)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Review.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading reviews by hotel: $e');
      return [];
    }
  }

  // Load reviews theo booking ID
  Future<Review?> loadReviewByBooking(String bookingId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('bookingId', isEqualTo: bookingId)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return Review.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Error loading review by booking: $e');
      return null;
    }
  }

  // Thêm review mới
  Future<String?> addReview(Review review) async {
    try {
      final docRef = await _firestore.collection('reviews').add(review.toMap());
      print('✅ Đã thêm review vào Firestore với ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Lỗi thêm review: $e');
      rethrow;
    }
  }

  // Cập nhật review
  Future<void> updateReview(String reviewIdStr, Review review) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('id', isEqualTo: reviewIdStr)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.update(review.toMap());
        print('✅ Đã cập nhật review: $reviewIdStr');
      } else {
        throw Exception('Review not found');
      }
    } catch (e) {
      print('❌ Lỗi cập nhật review: $e');
      rethrow;
    }
  }

  // Xóa review
  Future<void> deleteReview(String reviewIdStr) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('id', isEqualTo: reviewIdStr)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.delete();
        print('✅ Đã xóa review: $reviewIdStr');
      } else {
        throw Exception('Review not found');
      }
    } catch (e) {
      print('❌ Lỗi xóa review: $e');
      rethrow;
    }
  }
}

