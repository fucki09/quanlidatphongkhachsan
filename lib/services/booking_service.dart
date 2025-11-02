import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Booking>> loadBookings() async {
    try {
      final snapshot = await _firestore.collection('bookings').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Booking.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading bookings: $e');
      return [];
    }
  }

  // Kiểm tra xem có thể đặt phòng không (không bị trùng, còn phòng trống)
  Future<bool> canBookRoom({
    required int hotelId,
    required int? roomTypeId,
    String? roomTypeName,
    required DateTime checkIn,
    required DateTime checkOut,
    required int roomCount, // Tổng số phòng của loại này
  }) async {
    try {
      final bookedCount = await countBookedRooms(
        hotelId: hotelId,
        roomTypeId: roomTypeId,
        roomTypeName: roomTypeName,
        checkIn: checkIn,
        checkOut: checkOut,
      );
      
      // Kiểm tra xem còn phòng trống không
      return bookedCount < roomCount;
    } catch (e) {
      print('Lỗi kiểm tra có thể đặt phòng: $e');
      return false;
    }
  }

  Future<void> saveBooking(Booking booking) async {
    try {
      print('🔍 Bắt đầu kiểm tra booking trước khi lưu...');
      print('   Hotel ID: ${booking.hotelId}, Room Type ID: ${booking.roomTypeId}');
      print('   Hotel Name: ${booking.hotelName}, Room Type Name: ${booking.roomTypeName}');
      print('   Check-in: ${booking.checkIn}, Check-out: ${booking.checkOut}');
      
      // LUÔN LUÔN kiểm tra trước khi lưu - BẮT BUỘC
      bool shouldCheck = false;
      int? hotelIdToCheck;
      int? roomTypeIdToCheck;
      String? roomTypeNameToCheck;
      int roomCount = 1;
      
      // Bước 1: Thử tìm bằng hotelId và roomTypeId (nếu có)
      if (booking.hotelId != null && booking.roomTypeId != null) {
        hotelIdToCheck = booking.hotelId;
        roomTypeIdToCheck = booking.roomTypeId;
        roomTypeNameToCheck = booking.roomTypeName;
        
        // Lấy thông tin khách sạn để kiểm tra số phòng
        final hotelSnapshot = await _firestore
            .collection('hotels')
            .where('id', isEqualTo: booking.hotelId)
            .limit(1)
            .get();
        
        if (hotelSnapshot.docs.isNotEmpty) {
          final hotelData = hotelSnapshot.docs.first.data();
          final roomTypes = (hotelData['roomTypes'] as List?)
                  ?.map((r) => Map<String, dynamic>.from(r))
                  .toList() ?? [];
          
          // Tìm loại phòng
          final roomType = roomTypes.firstWhere(
            (r) => r['id'] == booking.roomTypeId,
            orElse: () => <String, dynamic>{},
          );
          
          if (roomType.isNotEmpty) {
            roomCount = roomType['roomCount'] as int? ?? 1;
            shouldCheck = true;
            print('   ✅ Tìm thấy bằng ID: Loại phòng ${roomType['name']}, số phòng: $roomCount');
          }
        }
      }
      
      // Bước 2: Nếu không tìm được bằng ID, thử tìm bằng tên
      if (!shouldCheck && booking.hotelName.isNotEmpty) {
        print('⚠️ Không có hotelId/roomTypeId, thử kiểm tra bằng tên khách sạn...');
        
        // Tìm hotel bằng tên (chính xác hoặc tương tự)
        final hotelSnapshot = await _firestore
            .collection('hotels')
            .where('name', isEqualTo: booking.hotelName)
            .limit(1)
            .get();
        
        if (hotelSnapshot.docs.isEmpty) {
          // Thử tìm chứa tên (fuzzy search)
          final allHotels = await _firestore.collection('hotels').get();
          for (var doc in allHotels.docs) {
            final hotelData = doc.data();
            final name = hotelData['name'] as String? ?? '';
            if (name.contains(booking.hotelName) || booking.hotelName.contains(name)) {
              hotelIdToCheck = hotelData['id'] as int?;
              roomTypeNameToCheck = booking.roomTypeName;
              
              final roomTypes = (hotelData['roomTypes'] as List?)
                      ?.map((r) => Map<String, dynamic>.from(r))
                      .toList() ?? [];
              
              // Tìm loại phòng bằng tên
              if (booking.roomTypeName != null) {
                final roomType = roomTypes.firstWhere(
                  (r) => (r['name'] as String? ?? '').contains(booking.roomTypeName!) ||
                         booking.roomTypeName!.contains(r['name'] as String? ?? ''),
                  orElse: () => <String, dynamic>{},
                );
                
                if (roomType.isNotEmpty) {
                  roomTypeIdToCheck = roomType['id'] as int?;
                  roomCount = roomType['roomCount'] as int? ?? 1;
                  shouldCheck = true;
                  print('   ✅ Tìm thấy bằng tên (fuzzy): Hotel ID=$hotelIdToCheck, Room Type ID=$roomTypeIdToCheck, số phòng: $roomCount');
                  break;
                }
              } else {
                // Không có roomTypeName, lấy loại phòng đầu tiên hoặc mặc định
                if (roomTypes.isNotEmpty) {
                  final roomType = roomTypes.first;
                  roomTypeIdToCheck = roomType['id'] as int?;
                  roomCount = roomType['roomCount'] as int? ?? 1;
                  shouldCheck = true;
                  print('   ✅ Tìm thấy hotel nhưng không có roomTypeName, dùng roomType đầu tiên: số phòng: $roomCount');
                  break;
                }
              }
            }
          }
        } else {
          // Tìm thấy bằng tên chính xác
          final hotelData = hotelSnapshot.docs.first.data();
          hotelIdToCheck = hotelData['id'] as int?;
          roomTypeNameToCheck = booking.roomTypeName;
          
          final roomTypes = (hotelData['roomTypes'] as List?)
                  ?.map((r) => Map<String, dynamic>.from(r))
                  .toList() ?? [];
          
          // Tìm loại phòng bằng tên
          if (booking.roomTypeName != null) {
            final roomType = roomTypes.firstWhere(
              (r) => r['name'] == booking.roomTypeName,
              orElse: () => <String, dynamic>{},
            );
            
            if (roomType.isNotEmpty) {
              roomTypeIdToCheck = roomType['id'] as int?;
              roomCount = roomType['roomCount'] as int? ?? 1;
              shouldCheck = true;
              print('   ✅ Tìm thấy bằng tên: Hotel ID=$hotelIdToCheck, Room Type ID=$roomTypeIdToCheck, số phòng: $roomCount');
            } else if (roomTypes.isNotEmpty) {
              // Không tìm thấy roomTypeName chính xác, dùng loại đầu tiên
              final roomType = roomTypes.first;
              roomTypeIdToCheck = roomType['id'] as int?;
              roomCount = roomType['roomCount'] as int? ?? 1;
              shouldCheck = true;
              print('   ⚠️ Tìm thấy hotel nhưng không tìm thấy roomTypeName chính xác, dùng loại đầu tiên: số phòng: $roomCount');
            }
          }
        }
      }
      
      // Bước 3: THỰC HIỆN KIỂM TRA - BẮT BUỘC nếu có hotelId
      if (shouldCheck && hotelIdToCheck != null) {
        print('🔍 Đang kiểm tra availability...');
        final bookedCount = await countBookedRooms(
          hotelId: hotelIdToCheck,
          roomTypeId: roomTypeIdToCheck,
          roomTypeName: roomTypeNameToCheck,
          checkIn: booking.checkIn,
          checkOut: booking.checkOut,
          excludeBookingId: booking.id, // Bỏ qua booking này khi đếm (nếu đang update)
        );
        
        print('   Đã đếm: $bookedCount phòng đã đặt / $roomCount phòng tổng cộng');
        
        if (bookedCount >= roomCount) {
          print('❌ PHÒNG ĐÃ HẾT! Không thể lưu booking.');
          throw Exception(
            'Loại phòng "${booking.roomTypeName ?? 'này'}" đã HẾT trong khoảng thời gian từ '
            '${booking.checkIn.toString().substring(0, 10)} đến ${booking.checkOut.toString().substring(0, 10)}. '
            'Đã có $bookedCount/$roomCount phòng được đặt trước đó. '
            'Vui lòng chọn ngày khác hoặc loại phòng khác.'
          );
        }
        
        print('✅ Còn phòng trống, cho phép lưu booking.');
      } else if (booking.hotelName.isNotEmpty) {
        // Vẫn kiểm tra dựa trên hotelName nếu không tìm được hotelId
        print('⚠️ Không tìm thấy hotel trong database, nhưng vẫn kiểm tra trùng ngày dựa trên tên...');
        
        // Kiểm tra TẤT CẢ bookings có cùng hotelName và trùng ngày
        // Lấy TẤT CẢ bookings để kiểm tra (không dùng where vì có thể có nhiều bookings)
        final allBookingsSnapshot = await _firestore
            .collection('bookings')
            .get();
        
        int duplicateCount = 0;
        final newCheckInDate = DateTime(booking.checkIn.year, booking.checkIn.month, booking.checkIn.day);
        final newCheckOutDate = DateTime(booking.checkOut.year, booking.checkOut.month, booking.checkOut.day);
        
        print('   🔍 Đang kiểm tra ${allBookingsSnapshot.docs.length} bookings trong database...');
        
        for (var doc in allBookingsSnapshot.docs) {
          final existingBooking = Booking.fromMap(doc.data());
          
          // Bỏ qua chính booking này nếu đang update
          if (existingBooking.id == booking.id) {
            continue;
          }
          
          // Kiểm tra cùng hotelName
          if (existingBooking.hotelName != booking.hotelName) {
            continue;
          }
          
          final oldCheckInDate = DateTime(existingBooking.checkIn.year, existingBooking.checkIn.month, existingBooking.checkIn.day);
          final oldCheckOutDate = DateTime(existingBooking.checkOut.year, existingBooking.checkOut.month, existingBooking.checkOut.day);
          
          // Kiểm tra trùng ngày - Công thức chuẩn
          bool hasOverlap = (oldCheckInDate.isBefore(newCheckOutDate) || oldCheckInDate.isAtSameMomentAs(newCheckOutDate)) &&
                           (oldCheckOutDate.isAfter(newCheckInDate) || oldCheckOutDate.isAtSameMomentAs(newCheckInDate));
          
          if (hasOverlap) {
            // Nếu có roomTypeName, chỉ đếm nếu trùng cả roomTypeName
            // Nếu không có roomTypeName, đếm tất cả bookings trùng ngày
            bool shouldCountAsDuplicate = false;
            
            if (booking.roomTypeName != null && existingBooking.roomTypeName != null) {
              // Có roomTypeName - chỉ trùng nếu cùng roomTypeName
              if (booking.roomTypeName == existingBooking.roomTypeName) {
                shouldCountAsDuplicate = true;
              }
            } else {
              // Không có roomTypeName hoặc một trong hai không có - đếm tất cả trùng ngày
              shouldCountAsDuplicate = true;
            }
            
            if (shouldCountAsDuplicate) {
              duplicateCount++;
              print('   ❌ Tìm thấy booking trùng: ${existingBooking.id}');
              print('      - Hotel: "${existingBooking.hotelName}"');
              print('      - Room Type: "${existingBooking.roomTypeName ?? 'N/A'}"');
              print('      - Ngày: ${oldCheckInDate.toString().substring(0, 10)} -> ${oldCheckOutDate.toString().substring(0, 10)}');
            }
          }
        }
        
        if (duplicateCount > 0) {
          print('❌ Tìm thấy $duplicateCount bookings trùng ngày! Không cho phép đặt.');
          throw Exception(
            'Đã có $duplicateCount đặt phòng khác cho "${booking.hotelName}" trong khoảng thời gian từ '
            '${booking.checkIn.toString().substring(0, 10)} đến ${booking.checkOut.toString().substring(0, 10)}. '
            'Vui lòng chọn ngày khác.'
          );
        }
        
        print('✅ Không tìm thấy booking trùng, cho phép lưu.');
      } else {
        print('❌ KHÔNG THỂ KIỂM TRA: Thiếu thông tin hotelName. Không cho phép lưu booking.');
        throw Exception(
          'Thiếu thông tin khách sạn. Không thể kiểm tra trùng ngày. Vui lòng thử lại.'
        );
      }
      
      await _firestore
          .collection('bookings')
          .doc(booking.id)
          .set(booking.toMap());
      print('✅ Đã lưu booking vào Firestore với ID: ${booking.id}');
    } catch (e) {
      print('❌ Lỗi lưu booking: $e');
      rethrow;
    }
  }

  Future<void> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).delete();
    } catch (e) {
      print('Error deleting booking: $e');
      rethrow;
    }
  }

  Future<void> clearBookings() async {
    try {
      final snapshot = await _firestore.collection('bookings').get();
      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error clearing bookings: $e');
      rethrow;
    }
  }

  // Lấy booking theo ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (doc.exists) {
        return Booking.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting booking: $e');
      return null;
    }
  }

  // Cập nhật booking (check-in/check-out)
  Future<void> updateBooking(Booking booking) async {
    try {
      await _firestore
          .collection('bookings')
          .doc(booking.id)
          .update(booking.toMap());
      print('✅ Đã cập nhật booking: ${booking.id}');
    } catch (e) {
      print('❌ Lỗi cập nhật booking: $e');
      rethrow;
    }
  }

  // Đếm số phòng đã đặt của một loại phòng trong khoảng thời gian
  Future<int> countBookedRooms({
    required int hotelId,
    required int? roomTypeId,
    String? roomTypeName,
    required DateTime checkIn,
    required DateTime checkOut,
    String? excludeBookingId, // Bỏ qua booking này (khi đang update)
  }) async {
    try {
      print('📖 Đang đọc dữ liệu từ Firebase...');
      print('   Tìm bookings của Hotel ID: $hotelId');
      print('   Room Type ID: $roomTypeId, Room Type Name: $roomTypeName');
      print('   Khoảng thời gian cần kiểm tra: ${checkIn.toString().substring(0, 10)} -> ${checkOut.toString().substring(0, 10)}');
      
      // Lấy TẤT CẢ bookings từ Firebase (vì có thể có booking cũ không có hotelId)
      // Sau đó filter trong code để lấy những booking có hotelId khớp
      final snapshot = await _firestore.collection('bookings').get();

      print('   📋 Tìm thấy ${snapshot.docs.length} bookings trong Firebase');

      int count = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final booking = Booking.fromMap(data);
        
        // Bỏ qua booking này nếu đang update (excludeBookingId được truyền vào)
        if (excludeBookingId != null && booking.id == excludeBookingId) {
          print('   ⏭️ Bỏ qua booking đang được update: ${booking.id}');
          continue;
        }
        
        // QUAN TRỌNG: Kiểm tra hotelId ngay từ đầu
        // Nếu booking không có hotelId hoặc hotelId khác -> bỏ qua
        if (booking.hotelId == null || booking.hotelId != hotelId) {
          // Có thể booking cũ không có hotelId, nhưng vẫn phải kiểm tra để đảm bảo an toàn
          // Chỉ bỏ qua nếu có hotelId và khác nhau
          if (booking.hotelId != null) {
            print('   ⏭️ Bỏ qua booking khác hotel: ${booking.id} (Hotel ID: ${booking.hotelId} vs $hotelId)');
            continue;
          }
          // Nếu booking.hotelId == null, vẫn tiếp tục kiểm tra để đảm bảo an toàn
          print('   ⚠️ Booking không có hotelId, vẫn kiểm tra để đảm bảo an toàn: ${booking.id}');
        }
        
        print('   🔍 Kiểm tra booking từ Firebase: ${booking.id}');
        print('      - Hotel ID: ${booking.hotelId}, Room Type ID: ${booking.roomTypeId}');
        print('      - Room Type Name: ${booking.roomTypeName}');
        print('      - Check-in gốc từ Firebase: ${booking.checkIn}');
        print('      - Check-out gốc từ Firebase: ${booking.checkOut}');
        print('      - Check-in (ngày): ${booking.checkIn.toString().substring(0, 10)}');
        print('      - Check-out (ngày): ${booking.checkOut.toString().substring(0, 10)}');

        // Kiểm tra nếu booking này trùng loại phòng
        // PHẢI kiểm tra cả ID và Name để đảm bảo chính xác
        bool matchesRoomType = false;
        
        // Ưu tiên kiểm tra bằng ID (chính xác hơn)
        if (roomTypeId != null && booking.roomTypeId != null) {
          matchesRoomType = booking.roomTypeId == roomTypeId;
          print('      - So sánh Room Type ID: ${booking.roomTypeId} == $roomTypeId ? $matchesRoomType');
        } 
        // Nếu không có ID hoặc không khớp ID, kiểm tra bằng Name
        if (!matchesRoomType && roomTypeName != null && booking.roomTypeName != null) {
          matchesRoomType = booking.roomTypeName == roomTypeName;
          print('      - So sánh Room Type Name: "${booking.roomTypeName}" == "$roomTypeName" ? $matchesRoomType');
        }
        
        // Nếu không trùng loại phòng -> bỏ qua
        if (!matchesRoomType) {
          print('      ❌ Không trùng loại phòng, bỏ qua');
          continue;
        }
        
        print('      ✅ Trùng loại phòng, tiếp tục kiểm tra ngày...');

        // Kiểm tra nếu booking này có TRÙNG NGÀY với khoảng thời gian check-in/check-out
        // 
        // Logic: Hai khoảng thời gian TRÙNG NHAU nếu có BẤT KỲ ngày nào chung
        // 
        // Ví dụ:
        // - Booking A: 1/1 -> 5/1
        // - Booking B: 3/1 -> 7/1 -> TRÙNG (có ngày 3,4,5 chung)
        // - Booking C: 1/1 -> 5/1  
        // - Booking D: 5/1 -> 10/1 -> TRÙNG (có ngày 5/1 chung) - CẦN SỬA LẠI
        // - Booking E: 1/1 -> 3/1
        // - Booking F: 3/1 -> 5/1 -> TRÙNG (có ngày 3/1 chung)
        //
        // Quy tắc: Nếu có BẤT KỲ ngày nào trong khoảng thời gian mới nằm trong 
        // khoảng thời gian cũ HOẶC ngược lại -> TRÙNG
        
        final bookingCheckIn = booking.checkIn;
        final bookingCheckOut = booking.checkOut;
        
        // Chuẩn hóa ngày để so sánh (bỏ giờ phút giây, chỉ lấy ngày)
        // Đây là QUAN TRỌNG để so sánh chính xác dựa trên dữ liệu thực tế từ Firebase
        // Tạo DateTime mới chỉ với năm, tháng, ngày (giờ phút giây = 0) để so sánh đúng
        final newCheckInDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
        final newCheckOutDate = DateTime(checkOut.year, checkOut.month, checkOut.day);
        
        // Lấy ngày từ booking trên Firebase (đã được parse từ dữ liệu thực tế)
        final oldCheckInDate = DateTime(bookingCheckIn.year, bookingCheckIn.month, bookingCheckIn.day);
        final oldCheckOutDate = DateTime(bookingCheckOut.year, bookingCheckOut.month, bookingCheckOut.day);
        
        print('      📅 So sánh ngày (đã chuẩn hóa):');
        print('         Booking CŨ từ Firebase: ${oldCheckInDate.toString().substring(0, 10)} -> ${oldCheckOutDate.toString().substring(0, 10)}');
        print('         Booking MỚI đang muốn đặt: ${newCheckInDate.toString().substring(0, 10)} -> ${newCheckOutDate.toString().substring(0, 10)}');
        
        // KIỂM TRA TRÙNG NGÀY: Phòng đã được đặt nếu có BẤT KỲ ngày nào trùng
        // 
        // Quy tắc nghiệp vụ: Khi khách đã đặt phòng từ ngày A đến ngày B,
        // phòng đó sẽ HẾT từ ngày A đến ngày B (bao gồm cả ngày check-out).
        // Khách hàng khác KHÔNG THỂ đặt phòng đó trong khoảng thời gian này.
        //
        // Logic: Hai khoảng thời gian TRÙNG NHAU nếu có BẤT KỲ ngày nào chung.
        // Công thức chuẩn để kiểm tra overlap:
        // oldCheckInDate <= newCheckOutDate && oldCheckOutDate >= newCheckInDate
        //
        // Giải thích:
        // - oldCheckInDate <= newCheckOutDate: Check-in cũ phải <= check-out mới (đảm bảo có overlap về phía trước)
        // - oldCheckOutDate >= newCheckInDate: Check-out cũ phải >= check-in mới (đảm bảo có overlap về phía sau)
        //
        // Ví dụ cụ thể:
        // 1. Booking cũ: 1/1 -> 5/1 (khách ở từ 1/1 đến 5/1, phòng hết từ 1/1 đến 5/1)
        //    - Booking mới: 4/1 -> 7/1 
        //      * 1/1 <= 7/1 (true) && 5/1 >= 4/1 (true) -> TRÙNG -> KHÔNG CHO PHÉP
        //
        // 2. Booking cũ: 1/1 -> 5/1
        //    - Booking mới: 5/1 -> 7/1 (check-in ngày 5/1)
        //      * 1/1 <= 7/1 (true) && 5/1 >= 5/1 (true) -> TRÙNG -> KHÔNG CHO PHÉP
        //      (Vì ngày 5/1 vẫn là ngày khách đang ở - check-out vào cuối ngày 5/1)
        //
        // 3. Booking cũ: 1/1 -> 5/1
        //    - Booking mới: 6/1 -> 7/1 (check-in ngày 6/1)
        //      * 1/1 <= 7/1 (true) && 5/1 >= 6/1 (false) -> KHÔNG TRÙNG -> CHO PHÉP
        //      (Ngày 5/1 đã check-out xong, ngày 6/1 mới có thể check-in)
        
        // Logic overlap: Hai khoảng thời gian TRÙNG NHAU nếu:
        // oldCheckInDate < newCheckOutDate && oldCheckOutDate > newCheckInDate
        // Hoặc dùng <= và >= để bao gồm cả trường hợp biên (check-out = check-in)
        
        bool condition1 = oldCheckInDate.isBefore(newCheckOutDate) || oldCheckInDate.isAtSameMomentAs(newCheckOutDate);
        bool condition2 = oldCheckOutDate.isAfter(newCheckInDate) || oldCheckOutDate.isAtSameMomentAs(newCheckInDate);
        
        bool hasOverlap = condition1 && condition2;
        
        print('      🔍 Kiểm tra overlap:');
        print('         Condition 1: oldCheckInDate <= newCheckOutDate');
        print('            ${oldCheckInDate.toString().substring(0, 10)} <= ${newCheckOutDate.toString().substring(0, 10)} ? $condition1');
        print('         Condition 2: oldCheckOutDate >= newCheckInDate');
        print('            ${oldCheckOutDate.toString().substring(0, 10)} >= ${newCheckInDate.toString().substring(0, 10)} ? $condition2');
        print('         KẾT QUẢ OVERLAP: $hasOverlap');

        if (hasOverlap) {
          count++;
          print('      ❌ TRÙNG NGÀY! Đã đếm booking này. Tổng: $count');
          print('      ⚠️ CẢNH BÁO: Phòng này đã được đặt trong khoảng thời gian này!');
        } else {
          print('      ✅ KHÔNG trùng ngày, an toàn');
        }
      }

      print('📊 KẾT QUẢ: Tìm thấy $count phòng đã được đặt trong khoảng thời gian này');
      return count;
    } catch (e) {
      print('❌ Lỗi đếm phòng đã đặt từ Firebase: $e');
      print('   Stack trace: ${e.toString()}');
      // Trong trường hợp lỗi, trả về số lớn để đảm bảo an toàn (không cho đặt)
      return 999;
    }
  }
}

