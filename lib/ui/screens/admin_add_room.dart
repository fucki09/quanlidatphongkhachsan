import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/hotel.dart';
import '../../services/hotel_service.dart';
import '../../global.dart' as g;

class AdminAddRoom extends StatefulWidget {
  const AdminAddRoom({super.key});

  @override
  State<AdminAddRoom> createState() => _AdminAddRoomState();
}

class _AdminAddRoomState extends State<AdminAddRoom> {
  final _formKey = GlobalKey<FormState>();
  final _hotelService = HotelService();
  bool _isLoading = false;

  Hotel? _selectedHotel;
  final _roomNameController = TextEditingController();
  final _roomDescController = TextEditingController();
  final _roomPriceController = TextEditingController();
  final _roomGuestsController = TextEditingController(text: '2');
  final _roomCountController = TextEditingController(text: '1');
  final _roomAreaController = TextEditingController(text: '25');
  final _bedTypeController = TextEditingController(text: 'Giường đôi');
  List<String> _selectedAmenities = [];

  final List<String> _amenityOptions = [
    'TV',
    'Điều hòa',
    'Minibar',
    'Ban công',
    'Phòng tắm riêng',
    'Bồn tắm',
    'Vòi sen',
    'Tủ lạnh',
    'Lò vi sóng',
    'Bàn làm việc',
    'Két an toàn',
    'Phục vụ phòng',
    'WiFi miễn phí',
    'Smart TV',
    'Nước nóng lạnh',
  ];

  @override
  void dispose() {
    _roomNameController.dispose();
    _roomDescController.dispose();
    _roomPriceController.dispose();
    _roomGuestsController.dispose();
    _roomCountController.dispose();
    _roomAreaController.dispose();
    _bedTypeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedHotel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng chọn khách sạn'),
          backgroundColor: Colors.orange[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final newRoom = RoomType(
          id: _selectedHotel!.roomTypes.isEmpty
              ? 1
              : (_selectedHotel!.roomTypes
                        .map((r) => r.id)
                        .reduce((a, b) => a > b ? a : b) +
                    1),
          name: _roomNameController.text.trim(),
          description: _roomDescController.text.trim(),
          pricePerNight:
              double.tryParse(_roomPriceController.text.replaceAll(',', '')) ??
              0,
          maxGuests: int.tryParse(_roomGuestsController.text) ?? 2,
          roomCount: int.tryParse(_roomCountController.text) ?? 1,
          area: double.tryParse(_roomAreaController.text) ?? 25,
          bedType: _bedTypeController.text.trim().isEmpty
              ? 'Giường đôi'
              : _bedTypeController.text.trim(),
          amenities: _selectedAmenities,
        );

        final updatedRoomTypes = List<RoomType>.from(_selectedHotel!.roomTypes)
          ..add(newRoom);

        final updatedHotel = Hotel(
          id: _selectedHotel!.id,
          name: _selectedHotel!.name,
          address: _selectedHotel!.address,
          city: _selectedHotel!.city,
          province: _selectedHotel!.province,
          country: _selectedHotel!.country,
          description: _selectedHotel!.description,
          rating: _selectedHotel!.rating,
          reviewCount: _selectedHotel!.reviewCount,
          checkInTime: _selectedHotel!.checkInTime,
          checkOutTime: _selectedHotel!.checkOutTime,
          cancellationPolicy: _selectedHotel!.cancellationPolicy,
          facilities: _selectedHotel!.facilities,
          imageUrls: _selectedHotel!.imageUrls,
          roomTypes: updatedRoomTypes,
          price: updatedRoomTypes
              .map((r) => r.pricePerNight)
              .reduce((a, b) => a < b ? a : b),
          totalRooms: updatedRoomTypes
              .map((r) => r.roomCount)
              .fold(0, (a, b) => a + b),
        );

        await _hotelService.updateHotel(
          _selectedHotel!.id.toString(),
          updatedHotel,
        );

        final index = g.hotelsList.indexWhere(
          (h) => h.id == _selectedHotel!.id,
        );
        if (index != -1) {
          g.hotelsList[index] = updatedHotel;
        }

        setState(() {
          _isLoading = false;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✓ Đã thêm "${newRoom.name}"'),
              backgroundColor: const Color(0xFF00A699),
              behavior: SnackBarBehavior.floating,
            ),
          );

          _roomNameController.clear();
          _roomDescController.clear();
          _roomPriceController.clear();
          _roomGuestsController.text = '2';
          _roomCountController.text = '1';
          _roomAreaController.text = '25';
          _bedTypeController.text = 'Giường đôi';
          _selectedAmenities.clear();
          setState(() {
            _selectedHotel = null;
          });
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: $e'),
              backgroundColor: Colors.red[700],
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Thêm phòng',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(0),
                children: [
                  // Select Hotel
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A7AE4).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.business,
                                color: Color(0xFF2A7AE4),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Chọn khách sạn',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<Hotel>(
                          value: _selectedHotel,
                          decoration: const InputDecoration(
                            hintText: 'Chọn khách sạn...',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF2A7AE4)),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: g.hotelsList.map((hotel) {
                            return DropdownMenuItem(
                              value: hotel,
                              child: Text(
                                hotel.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                          onChanged: (hotel) {
                            setState(() {
                              _selectedHotel = hotel;
                            });
                          },
                        ),
                        if (_selectedHotel != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedHotel!.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '📍 ${_selectedHotel!.address}, ${_selectedHotel!.city}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tổng: ${_selectedHotel!.totalRooms} phòng',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                if (_selectedHotel!.roomTypes.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Loại phòng hiện có:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF666666),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ..._selectedHotel!.roomTypes.map((room) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.bed,
                                            size: 14,
                                            color: Color(0xFF999999),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              '${room.name} - ${NumberFormat('#,###').format(room.pricePerNight)} ₫',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF666666),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (_selectedHotel != null) ...[
                    const SizedBox(height: 8),

                    // Room Info
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thông tin phòng',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _roomNameController,
                            decoration: const InputDecoration(
                              labelText: 'Tên loại phòng',
                              hintText: 'VD: Deluxe Double Room',
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFF2A7AE4),
                                ),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Vui lòng nhập tên phòng';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _roomDescController,
                            decoration: const InputDecoration(
                              labelText: 'Mô tả phòng',
                              hintText: 'Mô tả chi tiết về phòng...',
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFF2A7AE4),
                                ),
                              ),
                              contentPadding: EdgeInsets.all(16),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _roomPriceController,
                                  decoration: const InputDecoration(
                                    labelText: 'Giá/đêm (₫)',
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF2A7AE4),
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Nhập giá';
                                    }
                                    final price = double.tryParse(
                                      value.replaceAll(',', ''),
                                    );
                                    if (price == null || price <= 0) {
                                      return 'Giá > 0';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _roomGuestsController,
                                  decoration: const InputDecoration(
                                    labelText: 'Số khách',
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF2A7AE4),
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Nhập số';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _roomCountController,
                                  decoration: const InputDecoration(
                                    labelText: 'Số phòng',
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF2A7AE4),
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Nhập số';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _roomAreaController,
                                  decoration: const InputDecoration(
                                    labelText: 'Diện tích (m²)',
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFE0E0E0),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF2A7AE4),
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Nhập diện tích';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _bedTypeController,
                            decoration: const InputDecoration(
                              labelText: 'Loại giường',
                              hintText: 'VD: 1 giường đôi hoặc 2 giường đơn',
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFF2A7AE4),
                                ),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Vui lòng nhập loại giường';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Amenities
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tiện ích phòng',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _amenityOptions.map((amenity) {
                              final isSelected = _selectedAmenities.contains(
                                amenity,
                              );
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedAmenities.remove(amenity);
                                    } else {
                                      _selectedAmenities.add(amenity);
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF00A699)
                                        : Colors.white,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF00A699)
                                          : const Color(0xFFE0E0E0),
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    amenity,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF666666),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (_selectedAmenities.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F8FF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Đã chọn ${_selectedAmenities.length} tiện ích',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 100),
                  ],
                ],
              ),
            ),

            // Bottom Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A699),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      disabledBackgroundColor: const Color(0xFFCCCCCC),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'THÊM PHÒNG',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
