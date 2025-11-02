import 'package:cloud_firestore/cloud_firestore.dart';
import '../global.dart' as g;

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Lấy danh sách ID khách sạn yêu thích của user
  Future<List<int>> getFavoriteHotelIds() async {
    final user = g.currentUser;
    if (user == null) return [];

    try {
      final doc = await _firestore
          .collection('favorites')
          .doc(user.id)
          .get();

      if (doc.exists) {
        final data = doc.data();
        final hotelIds = data?['hotelIds'] as List?;
        if (hotelIds != null) {
          return hotelIds.map((id) => id as int).toList();
        }
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách yêu thích: $e');
      return [];
    }
  }

  // Kiểm tra khách sạn có trong danh sách yêu thích không
  Future<bool> isFavorite(int hotelId) async {
    final favorites = await getFavoriteHotelIds();
    return favorites.contains(hotelId);
  }

  // Thêm khách sạn vào danh sách yêu thích
  Future<void> addFavorite(int hotelId) async {
    final user = g.currentUser;
    if (user == null) return;

    try {
      final favorites = await getFavoriteHotelIds();
      if (!favorites.contains(hotelId)) {
        favorites.add(hotelId);
        await _firestore
            .collection('favorites')
            .doc(user.id)
            .set({'hotelIds': favorites});
        print('✅ Đã thêm khách sạn $hotelId vào yêu thích');
      }
    } catch (e) {
      print('Lỗi thêm vào yêu thích: $e');
      rethrow;
    }
  }

  // Xóa khách sạn khỏi danh sách yêu thích
  Future<void> removeFavorite(int hotelId) async {
    final user = g.currentUser;
    if (user == null) return;

    try {
      final favorites = await getFavoriteHotelIds();
      favorites.remove(hotelId);
      await _firestore
          .collection('favorites')
          .doc(user.id)
          .set({'hotelIds': favorites});
      print('✅ Đã xóa khách sạn $hotelId khỏi yêu thích');
    } catch (e) {
      print('Lỗi xóa khỏi yêu thích: $e');
      rethrow;
    }
  }

  // Toggle favorite (thêm nếu chưa có, xóa nếu đã có)
  Future<void> toggleFavorite(int hotelId) async {
    final isFav = await isFavorite(hotelId);
    if (isFav) {
      await removeFavorite(hotelId);
    } else {
      await addFavorite(hotelId);
    }
  }

  // Lấy danh sách khách sạn yêu thích từ hotelsList
  List<dynamic> getFavoriteHotels() {
    final favorites = <dynamic>[];
    // Sẽ được gọi sau khi load favorites
    return favorites;
  }
}

