import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../../models/booking.dart';
import '../../models/hotel.dart';
import '../../global.dart' as g;
import '../../services/booking_service.dart';

class BookingScreen extends StatefulWidget {
  final String hotelName;
  final String placeName;
  final double basePrice;
  final List<RoomType>? roomTypes;
  final int? hotelId;

  const BookingScreen({
    super.key,
    required this.hotelName,
    required this.placeName,
    required this.basePrice,
    this.roomTypes,
    this.hotelId,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _checkIn;
  DateTime? _checkOut;
  int _guests = 1;
  RoomType? _selectedRoomType;
  Map<int, int> _bookedRoomsCount = {};
  Map<int, bool> _isLoadingAvailability = {};

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _service = BookingService();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final user = g.currentUser;
    if (user != null) {
      _nameCtrl.text = user.displayName;
      _emailCtrl.text = user.email;
    }

    if (widget.roomTypes != null && widget.roomTypes!.isNotEmpty) {
      _selectedRoomType = widget.roomTypes!.first;
    }
  }

  int nights() {
    if (_checkIn == null || _checkOut == null) return 0;
    return _checkOut!.difference(_checkIn!).inDays;
  }

  double getPricePerNight() {
    if (_selectedRoomType != null) {
      return _selectedRoomType!.pricePerNight;
    }
    return widget.basePrice;
  }

  double totalPrice() {
    final pricePerNight = getPricePerNight();
    return pricePerNight * (nights() > 0 ? nights() : 1);
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue[700]!,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _checkIn = picked.start;
        _checkOut = picked.end;
      });

      if (widget.hotelId != null && widget.roomTypes != null) {
        _checkRoomAvailability();
      }
    }
  }

  Future<void> _checkRoomAvailability() async {
    if (_checkIn == null || _checkOut == null || widget.hotelId == null) return;
    if (widget.roomTypes == null) return;

    for (var room in widget.roomTypes!) {
      setState(() {
        _isLoadingAvailability[room.id] = true;
      });

      try {
        final bookedCount = await _service.countBookedRooms(
          hotelId: widget.hotelId!,
          roomTypeId: room.id,
          roomTypeName: room.name,
          checkIn: _checkIn!,
          checkOut: _checkOut!,
        );

        setState(() {
          _bookedRoomsCount[room.id] = bookedCount;
          _isLoadingAvailability[room.id] = false;
        });
      } catch (e) {
        setState(() {
          _isLoadingAvailability[room.id] = false;
        });
        print('Lỗi kiểm tra phòng: $e');
      }
    }
  }

  bool _isRoomAvailable(RoomType room) {
    if (widget.hotelId == null) return true;
    if (_bookedRoomsCount[room.id] == null) {
      // Chưa kiểm tra availability, tạm thời cho phép (sẽ kiểm tra sau)
      return true;
    }

    final bookedCount = _bookedRoomsCount[room.id] ?? 0;
    // Phòng hết nếu số phòng đã đặt >= số phòng có
    final isAvailable = bookedCount < room.roomCount;
    
    if (!isAvailable) {
      print('⚠️ Phòng ${room.name} đã HẾT: Đã đặt $bookedCount/${room.roomCount} phòng');
    }
    
    return isAvailable;
  }

  int _getAvailableRooms(RoomType room) {
    if (widget.hotelId == null) return room.roomCount;
    final bookedCount = _bookedRoomsCount[room.id] ?? 0;
    return (room.roomCount - bookedCount).clamp(0, room.roomCount);
  }

  Future<void> _confirmAndPay() async {
    if (_checkIn == null || _checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ngày check-in và check-out'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (_selectedRoomType == null &&
        widget.roomTypes != null &&
        widget.roomTypes!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn loại phòng'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedRoomType != null && !_isRoomAvailable(_selectedRoomType!)) {
      final bookedCount = _bookedRoomsCount[_selectedRoomType!.id] ?? 0;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Phòng "${_selectedRoomType!.name}" đã HẾT trong khoảng thời gian này!\n'
            'Đã có $bookedCount/${_selectedRoomType!.roomCount} phòng được đặt.\n'
            'Vui lòng chọn loại phòng khác hoặc đổi ngày check-in/check-out.',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Đổi ngày',
            textColor: Colors.white,
            onPressed: () => _pickDates(),
          ),
        ),
      );
      return;
    }

    if (_guests > (_selectedRoomType?.maxGuests ?? 99)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Số khách tối đa cho phòng này là ${_selectedRoomType!.maxGuests}',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tên và email'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.payment, color: Colors.blue[700]),
            const SizedBox(width: 12),
            const Text('Xác nhận thanh toán'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tổng tiền: ${NumberFormat('#,###').format(totalPrice())} ₫',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Phương thức: Thanh toán giả lập',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Huỷ'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(c).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Thanh toán',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (ok != true) return;

    // Kiểm tra lại một lần nữa trước khi lưu (double-check để tránh race condition)
    if (_selectedRoomType != null && widget.hotelId != null) {
      try {
        final bookedCount = await _service.countBookedRooms(
          hotelId: widget.hotelId!,
          roomTypeId: _selectedRoomType!.id,
          roomTypeName: _selectedRoomType!.name,
          checkIn: _checkIn!,
          checkOut: _checkOut!,
        );

        if (bookedCount >= _selectedRoomType!.roomCount) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '❌ Không thể đặt phòng!\n'
                'Phòng "${_selectedRoomType!.name}" đã HẾT trong khoảng thời gian từ '
                '${DateFormat('dd/MM/yyyy').format(_checkIn!)} đến ${DateFormat('dd/MM/yyyy').format(_checkOut!)}.\n'
                'Đã có $bookedCount/${_selectedRoomType!.roomCount} phòng được đặt trước đó.\n'
                'Vui lòng chọn ngày khác hoặc loại phòng khác.',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 6),
              action: SnackBarAction(
                label: 'Đổi ngày',
                textColor: Colors.white,
                onPressed: () => _pickDates(),
              ),
            ),
          );
          return;
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi kiểm tra phòng: $e'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    final booking = Booking(
      id: Uuid().v4(),
      hotelName: widget.hotelName,
      placeName: widget.placeName,
      checkIn: _checkIn!,
      checkOut: _checkOut!,
      guests: _guests,
      price: totalPrice(),
      customerName: _nameCtrl.text,
      customerEmail: _emailCtrl.text,
      customerPhone: _phoneCtrl.text,
      createdAt: DateTime.now(),
      roomTypeName: _selectedRoomType?.name,
      hotelId: widget.hotelId,
      roomTypeId: _selectedRoomType?.id,
    );

    try {
      await _service.saveBooking(booking);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().contains('hết') 
                ? e.toString()
                : 'Lỗi khi đặt phòng: $e. Vui lòng thử lại.',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green[600], size: 32),
            const SizedBox(width: 12),
            const Text('Đặt phòng thành công!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cảm ơn bạn đã đặt phòng.',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.confirmation_number, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mã đặt phòng:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          booking.id,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(c).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Đóng', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Đặt phòng'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Header với thông tin khách sạn
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.hotelName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.placeName,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Nội dung chính
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Chọn loại phòng
                  if (widget.roomTypes != null &&
                      widget.roomTypes!.isNotEmpty) ...[
                    _buildSectionTitle('Chọn loại phòng', Icons.hotel_outlined),
                    const SizedBox(height: 12),
                    ...widget.roomTypes!.map(
                      (room) => _buildRoomTypeOption(room),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Chọn ngày
                  _buildSectionTitle(
                    'Thời gian lưu trú',
                    Icons.calendar_today_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildDateSelector(),
                  const SizedBox(height: 24),

                  // Số khách
                  _buildSectionTitle('Số lượng khách', Icons.people_outline),
                  const SizedBox(height: 12),
                  _buildGuestSelector(),
                  const SizedBox(height: 24),

                  // Thông tin khách hàng
                  _buildSectionTitle('Thông tin liên hệ', Icons.person_outline),
                  const SizedBox(height: 12),
                  _buildCustomerInfoForm(),
                  const SizedBox(height: 24),

                  // Tổng tiền
                  _buildPriceSummary(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      // Nút thanh toán cố định
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _confirmAndPay,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blue[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Xác nhận đặt phòng - ${NumberFormat('#,###').format(totalPrice())} ₫',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.blue[700]),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _pickDates,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nhận phòng',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _checkIn == null
                                ? 'Chọn ngày'
                                : DateFormat('dd/MM/yyyy').format(_checkIn!),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward, color: Colors.grey[400]),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trả phòng',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _checkOut == null
                                ? 'Chọn ngày'
                                : DateFormat('dd/MM/yyyy').format(_checkOut!),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_checkIn != null && _checkOut != null) ...[
                  const Divider(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.hotel, color: Colors.blue[700], size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${nights()} đêm lưu trú',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$_guests ${_guests == 1 ? "khách" : "khách"}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.remove_circle_outline,
                  color: _guests > 1 ? Colors.blue[700] : Colors.grey[400],
                ),
                onPressed: () =>
                    setState(() => _guests = (_guests > 1 ? _guests - 1 : 1)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.add_circle_outline, color: Colors.blue[700]),
                onPressed: () {
                  final maxGuests = _selectedRoomType?.maxGuests ?? 99;
                  if (_guests < maxGuests) {
                    setState(() => _guests++);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Tối đa $maxGuests khách cho phòng này'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: 'Họ và tên *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            decoration: InputDecoration(
              labelText: 'Email *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.email_outlined),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            decoration: InputDecoration(
              labelText: 'Số điện thoại',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.phone_outlined),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[50]!, Colors.blue[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, color: Colors.blue[700], size: 22),
              const SizedBox(width: 8),
              const Text(
                'Chi tiết thanh toán',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedRoomType != null) ...[
            _buildPriceRow(
              _selectedRoomType!.name,
              '${NumberFormat('#,###').format(getPricePerNight())} ₫/đêm',
            ),
            if (nights() > 0) ...[
              const SizedBox(height: 8),
              _buildPriceRow(
                '${nights()} đêm',
                '${NumberFormat('#,###').format(getPricePerNight() * nights())} ₫',
              ),
              const Divider(height: 24, thickness: 1),
            ],
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng cộng',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${NumberFormat('#,###').format(totalPrice())} ₫',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildRoomTypeOption(RoomType room) {
    final isSelected = _selectedRoomType?.id == room.id;
    final isAvailable = _isRoomAvailable(room);
    final availableCount = _getAvailableRooms(room);
    final isLoading = _isLoadingAvailability[room.id] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: isSelected
              ? Colors.blue[700]!
              : (!isAvailable ? Colors.red[300]! : Colors.grey[300]!),
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isAvailable
              ? () {
                  setState(() {
                    _selectedRoomType = room;
                    if (_guests > room.maxGuests) {
                      _guests = room.maxGuests;
                    }
                  });
                }
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    // Radio button
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? Colors.blue[700]!
                              : Colors.grey[400]!,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blue[700],
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    // Tên phòng và giá
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  room.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: !isAvailable
                                        ? Colors.grey[400]
                                        : Colors.black,
                                  ),
                                ),
                              ),
                              if (isLoading)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else if (!isAvailable)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Hết phòng',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red[700],
                                    ),
                                  ),
                                )
                              else if (availableCount < room.roomCount &&
                                  availableCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Còn $availableCount',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange[800],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (room.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              room.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: !isAvailable
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Thông tin phòng
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _buildRoomFeature(
                            Icons.people_outline,
                            '${room.maxGuests} khách',
                            !isAvailable,
                          ),
                          _buildRoomFeature(
                            Icons.square_foot,
                            '${room.area.toInt()} m²',
                            !isAvailable,
                          ),
                          _buildRoomFeature(
                            Icons.bed_outlined,
                            room.bedType,
                            !isAvailable,
                          ),
                        ],
                      ),
                    ),
                    // Giá
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${NumberFormat('#,###').format(room.pricePerNight)} ₫',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.blue[700]
                                : (!isAvailable
                                      ? Colors.grey[400]
                                      : Colors.green[700]),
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
                if (!isAvailable && availableCount == 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.red[700],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Đã hết phòng trong khoảng thời gian này',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomFeature(IconData icon, String text, bool isDisabled) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isDisabled ? Colors.grey[400] : Colors.grey[600],
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: isDisabled ? Colors.grey[400] : Colors.grey[700],
          ),
        ),
      ],
    );
  }
}
