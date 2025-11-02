import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../global.dart' as g;
import '../../services/booking_service.dart';
import '../../models/destination.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _bookingService = BookingService();
  Map<int, bool> _hotelAvailability = {}; // hotelId -> có còn phòng không
  Map<int, int> _availableRoomsCount = {}; // hotelId -> số phòng còn trống
  bool _isLoading = true;
  DateTimeRange? _searchDateRange;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Chỉ check availability 1 lần khi màn hình được tạo
    if (_isLoading) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _searchDateRange = args['range'] as DateTimeRange?;
      _checkAvailability();
    }
  }

  Future<void> _checkAvailability() async {
    if (_searchDateRange == null) {
      // Nếu không có ngày, coi như tất cả đều còn phòng
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // ✅ FIX: Kiểm tra từng hotel xem có phòng còn trống không
    for (var hotel in g.hotelsList) {
      bool hasAvailableRoom = false;
      int totalAvailableRooms = 0;

      // Nếu hotel không có roomTypes, coi như có phòng (để tương thích với dữ liệu cũ)
      if (hotel.roomTypes.isEmpty) {
        _hotelAvailability[hotel.id] = true;
        _availableRoomsCount[hotel.id] = 1; // Giả định có ít nhất 1 phòng
        continue;
      }

      // ✅ FIX: Kiểm tra từng loại phòng và tính tổng số phòng còn trống
      for (var roomType in hotel.roomTypes) {
        try {
          // Đếm số phòng đã được đặt trong khoảng thời gian này
          final bookedCount = await _bookingService.countBookedRooms(
            hotelId: hotel.id,
            roomTypeId: roomType.id,
            roomTypeName: roomType.name,
            checkIn: _searchDateRange!.start,
            checkOut: _searchDateRange!.end,
          );

          // ✅ FIX: Tính số phòng còn trống = Tổng số phòng - Số phòng đã đặt
          final availableInThisType = roomType.roomCount - bookedCount;

          print(
            'Hotel ${hotel.name} - Room ${roomType.name}: ${roomType.roomCount} total, $bookedCount booked, $availableInThisType available',
          );

          // ✅ FIX: Nếu có phòng trống (availableInThisType > 0)
          if (availableInThisType > 0) {
            hasAvailableRoom = true;
            totalAvailableRooms += availableInThisType;
          }
        } catch (e) {
          print('Lỗi kiểm tra phòng ${hotel.name} - ${roomType.name}: $e');
          // ✅ FIX: Nếu lỗi, coi như có phòng để không ảnh hưởng UX
          hasAvailableRoom = true;
          totalAvailableRooms += roomType.roomCount;
        }
      }

      // ✅ FIX: Lưu kết quả kiểm tra
      _hotelAvailability[hotel.id] = hasAvailableRoom;
      _availableRoomsCount[hotel.id] = totalAvailableRooms;

      print(
        'Hotel ${hotel.name}: hasAvailableRoom=$hasAvailableRoom, totalAvailable=$totalAvailableRooms',
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final location = (args['location'] as String).toLowerCase();

    // ✅ Lọc hotels theo location
    final matchedHotels = g.hotelsList.where((hotel) {
      return hotel.name.toLowerCase().contains(location) ||
          hotel.city.toLowerCase().contains(location) ||
          hotel.address.toLowerCase().contains(location) ||
          hotel.country.toLowerCase().contains(location);
    }).toList();

    // ✅ FIX: Lọc hotels theo availability nếu có chọn ngày
    final availableHotels = _searchDateRange != null
        ? matchedHotels.where((hotel) {
            // ✅ CRITICAL: Chỉ hiển thị hotel có phòng còn trống
            final isAvailable = _hotelAvailability[hotel.id] ?? false;
            final roomsCount = _availableRoomsCount[hotel.id] ?? 0;

            print(
              'Filtering ${hotel.name}: isAvailable=$isAvailable, roomsCount=$roomsCount',
            );

            // ✅ Hotel phải có cờ available = true VÀ có ít nhất 1 phòng trống
            return isAvailable && roomsCount > 0;
          }).toList()
        : matchedHotels;

    // Convert hotels sang destinations để hiển thị
    final results = availableHotels
        .map((hotel) => Destination.fromMap(hotel.toDestinationMap()))
        .toList();

    // ✅ Thêm destinations từ destinationsList nếu match (không cần check availability vì không có roomTypes)
    results.addAll(
      g.destinationsList.where(
        (d) =>
            d.placeName.toLowerCase().contains(location) ||
            d.hotelName.toLowerCase().contains(location),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết quả tìm kiếm'),
        actions: [
          // ✅ Hiển thị số kết quả tìm được
          if (!_isLoading && results.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${results.length} kết quả',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : results.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 20),
                    Text(
                      _searchDateRange != null
                          ? 'Không tìm thấy phòng trống'
                          : 'Không tìm thấy kết quả',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _searchDateRange != null
                          ? 'Tất cả phòng đã được đặt trong khoảng thời gian này.\nThử đổi ngày hoặc địa điểm khác.'
                          : 'Thử tìm kiếm với từ khóa khác',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Quay lại tìm kiếm'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              itemBuilder: (c, i) {
                final d = results[i];
                // Tìm hotel tương ứng để hiển thị thông tin đầy đủ
                final hotel = g.hotelsList.where((h) => h.id == d.id).isNotEmpty
                    ? g.hotelsList.firstWhere((h) => h.id == d.id)
                    : null;

                // ✅ Lấy số phòng còn trống
                final availableRooms = _availableRoomsCount[d.id] ?? 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/details',
                      arguments: d.id,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        // ✅ Hình ảnh khách sạn
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                          child: Image.network(
                            d.imageUrl,
                            width: 120,
                            height: 130,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 120,
                              height: 130,
                              color: Colors.grey[300],
                              child: const Icon(Icons.hotel, size: 40),
                            ),
                          ),
                        ),
                        // ✅ Thông tin khách sạn
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Tên khách sạn
                                Text(
                                  d.hotelName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),

                                // Địa điểm
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        d.placeName,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),

                                // ✅ Hiển thị số phòng còn trống
                                if (_searchDateRange != null &&
                                    availableRooms > 0) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: availableRooms <= 3
                                          ? Colors.orange[100]
                                          : Colors.green[100],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          size: 12,
                                          color: availableRooms <= 3
                                              ? Colors.orange[700]
                                              : Colors.green[700],
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          availableRooms <= 3
                                              ? 'Chỉ còn $availableRooms phòng'
                                              : 'Còn $availableRooms phòng',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: availableRooms <= 3
                                                ? Colors.orange[900]
                                                : Colors.green[900],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else if (hotel != null &&
                                    hotel.roomTypes.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${hotel.roomTypes.length} loại phòng',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 8),

                                // Giá
                                Row(
                                  children: [
                                    Text(
                                      'Từ ',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      '${NumberFormat('#,###').format(d.price)} ₫',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2196F3),
                                      ),
                                    ),
                                    Text(
                                      '/đêm',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
