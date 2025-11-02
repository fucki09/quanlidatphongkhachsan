import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import '../../models/hotel.dart';
import '../../services/hotel_service.dart';
import 'map_picker_screen.dart';

class AdminAddHotel extends StatefulWidget {
  final Hotel? hotel;

  const AdminAddHotel({super.key, this.hotel});

  @override
  State<AdminAddHotel> createState() => _AdminAddHotelState();
}

class _AdminAddHotelState extends State<AdminAddHotel> {
  final _formKey = GlobalKey<FormState>();
  final _hotelService = HotelService();
  bool _isLoading = false;
  String? _editingHotelId;

  // Basic Info
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _phoneController = TextEditingController();
  double? _latitude;
  double? _longitude;
  final _checkInController = TextEditingController(text: '14:00');
  final _checkOutController = TextEditingController(text: '12:00');
  final _policyController = TextEditingController(
    text: 'Miễn phí hủy trước 24h',
  );

  // Room Info
  final _roomNameController = TextEditingController();
  final _roomDescController = TextEditingController();
  final _roomPriceController = TextEditingController();
  final _roomGuestsController = TextEditingController(text: '2');
  final _roomCountController = TextEditingController(text: '1');
  final _roomAreaController = TextEditingController(text: '25');
  final _bedTypeController = TextEditingController(text: 'Giường đôi');
  final _imageUrlController = TextEditingController();

  List<String> _selectedFacilities = [];
  List<String> _imageUrls = [];
  List<RoomType> _roomTypes = [];
  List<String> _selectedRoomAmenities = [];

  final List<String> _facilityOptions = [
    'WiFi miễn phí',
    'Hồ bơi',
    'Fitness center',
    'Spa',
    'Nhà hàng',
    'Bar',
    'Thang máy',
    'Bãi đỗ xe',
    'Lễ tân 24/7',
    'Dọn phòng hằng ngày',
    'Phòng gym',
    'Sân tennis',
    'Trung tâm hội nghị',
    'Dịch vụ giặt ủi',
    'Dịch vụ đưa đón',
  ];

  final List<String> _roomAmenityOptions = [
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
  void initState() {
    super.initState();
    if (widget.hotel != null) {
      _editingHotelId = widget.hotel!.id.toString();
      _loadHotelData();
    }
  }

  void _loadHotelData() {
    final hotel = widget.hotel!;
    _nameController.text = hotel.name;
    _addressController.text = hotel.address;
    _cityController.text = hotel.city;
    _countryController.text = hotel.country;
    _phoneController.text = hotel.phone ?? '';
    _descriptionController.text = hotel.description;
    _checkInController.text = hotel.checkInTime;
    _checkOutController.text = hotel.checkOutTime;
    _policyController.text = hotel.cancellationPolicy;
    _selectedFacilities = List.from(hotel.facilities);
    _imageUrls = List.from(hotel.imageUrls);
    _roomTypes = List.from(hotel.roomTypes);
    _latitude = hotel.latitude;
    _longitude = hotel.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    _checkInController.dispose();
    _checkOutController.dispose();
    _policyController.dispose();
    _roomNameController.dispose();
    _roomDescController.dispose();
    _roomPriceController.dispose();
    _roomGuestsController.dispose();
    _roomCountController.dispose();
    _roomAreaController.dispose();
    _bedTypeController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _toggleFacility(String facility) {
    setState(() {
      if (_selectedFacilities.contains(facility)) {
        _selectedFacilities.remove(facility);
      } else {
        _selectedFacilities.add(facility);
      }
    });
  }

  void _addImage() {
    if (_imageUrlController.text.isNotEmpty) {
      setState(() {
        _imageUrls.add(_imageUrlController.text);
        _imageUrlController.clear();
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  void _addRoom() {
    if (_roomNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng nhập tên loại phòng'),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final price = double.tryParse(
      _roomPriceController.text.replaceAll(',', ''),
    );
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng nhập giá hợp lệ'),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _roomTypes.add(
        RoomType(
          id: _roomTypes.isEmpty
              ? 1
              : (_roomTypes.map((r) => r.id).reduce((a, b) => a > b ? a : b) +
                    1),
          name: _roomNameController.text.trim(),
          description: _roomDescController.text.trim(),
          pricePerNight: price,
          maxGuests: int.tryParse(_roomGuestsController.text) ?? 2,
          roomCount: int.tryParse(_roomCountController.text) ?? 1,
          area: double.tryParse(_roomAreaController.text) ?? 25,
          bedType: _bedTypeController.text.trim().isEmpty
              ? 'Giường đôi'
              : _bedTypeController.text.trim(),
          amenities: List.from(_selectedRoomAmenities),
        ),
      );

      _roomNameController.clear();
      _roomDescController.clear();
      _roomPriceController.clear();
      _roomGuestsController.text = '2';
      _roomCountController.text = '1';
      _roomAreaController.text = '25';
      _bedTypeController.text = 'Giường đôi';
      _selectedRoomAmenities.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✓ Đã thêm loại phòng'),
        backgroundColor: const Color(0xFF00A699),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _removeRoom(int index) {
    setState(() {
      _roomTypes.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (_cityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng chọn thành phố'),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate() &&
        _imageUrls.isNotEmpty &&
        _roomTypes.isNotEmpty) {
      setState(() {
        _isLoading = true;
      });

      try {
        final hotel = Hotel(
          id: widget.hotel?.id ?? DateTime.now().millisecondsSinceEpoch,
          name: _nameController.text,
          address: _addressController.text,
          city: _cityController.text,
          province: _cityController.text,
          country: _countryController.text,
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          description: _descriptionController.text,
          checkInTime: _checkInController.text,
          checkOutTime: _checkOutController.text,
          cancellationPolicy: _policyController.text,
          facilities: _selectedFacilities,
          imageUrls: _imageUrls,
          roomTypes: _roomTypes,
          latitude: _latitude,
          longitude: _longitude,
          price: _roomTypes
              .map((r) => r.pricePerNight)
              .reduce((a, b) => a < b ? a : b),
          totalRooms: _roomTypes
              .map((r) => r.roomCount)
              .fold(0, (a, b) => a + b),
        );

        if (_editingHotelId != null) {
          await _hotelService.updateHotel(_editingHotelId!, hotel);
        } else {
          await _hotelService.addHotel(hotel);
        }

        setState(() {
          _isLoading = false;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✓ Đã lưu "${hotel.name}" thành công'),
              backgroundColor: const Color(0xFF00A699),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context, true);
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _imageUrls.isEmpty
                ? 'Vui lòng thêm ít nhất 1 hình ảnh'
                : 'Vui lòng thêm ít nhất 1 loại phòng',
          ),
          backgroundColor: Colors.orange[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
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
        title: Text(
          widget.hotel == null ? 'Thêm khách sạn' : 'Chỉnh sửa khách sạn',
          style: const TextStyle(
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
                  // Hotel Name Section
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tên khách sạn',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF666666),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            hintText: 'VD: Grand Luxury Hotel',
                            hintStyle: TextStyle(color: Color(0xFFCCCCCC)),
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
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Vui lòng nhập tên' : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Location Section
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
                                Icons.location_on,
                                color: Color(0xFF2A7AE4),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Vị trí',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Địa chỉ',
                            hintText: 'Số nhà, tên đường',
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
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cityController,
                                decoration: const InputDecoration(
                                  labelText: 'Thành phố',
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
                                validator: (v) =>
                                    v?.isEmpty ?? true ? 'Vui lòng nhập' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _countryController,
                                decoration: const InputDecoration(
                                  labelText: 'Quốc gia',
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
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            hintText: 'Ví dụ: 0901234567, 02435123456',
                            prefixIcon: Icon(Icons.phone),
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
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  if (_addressController.text.isNotEmpty &&
                                      _cityController.text.isNotEmpty) {
                                    try {
                                      final fullAddress =
                                          '${_addressController.text}, ${_cityController.text}, ${_countryController.text}';
                                      final locations =
                                          await locationFromAddress(
                                            fullAddress,
                                          );
                                      if (locations.isNotEmpty) {
                                        setState(() {
                                          _latitude = locations.first.latitude;
                                          _longitude =
                                              locations.first.longitude;
                                        });
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('✓ Đã lấy tọa độ'),
                                            backgroundColor: Color(0xFF00A699),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Lỗi: $e'),
                                          backgroundColor: Colors.red[700],
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.my_location, size: 18),
                                label: const Text('Lấy tọa độ'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF2A7AE4),
                                  side: const BorderSide(
                                    color: Color(0xFF2A7AE4),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _showMapPicker,
                                icon: const Icon(Icons.map, size: 18),
                                label: const Text('Chọn trên bản đồ'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2A7AE4),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_latitude != null && _longitude != null)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F8FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF00A699),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Lat: ${_latitude!.toStringAsFixed(6)}, Lng: ${_longitude!.toStringAsFixed(6)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF666666),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Description
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mô tả',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            hintText: 'Mô tả về khách sạn của bạn...',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF2A7AE4)),
                            ),
                            contentPadding: EdgeInsets.all(16),
                          ),
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Check-in/out
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Giờ nhận/trả phòng',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _checkInController,
                                decoration: const InputDecoration(
                                  labelText: 'Check-in',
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
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _checkOutController,
                                decoration: const InputDecoration(
                                  labelText: 'Check-out',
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
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _policyController,
                          decoration: const InputDecoration(
                            labelText: 'Chính sách hủy',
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
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Images
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hình ảnh',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _imageUrlController,
                                decoration: const InputDecoration(
                                  hintText: 'URL hình ảnh',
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
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _addImage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2A7AE4),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Thêm'),
                            ),
                          ],
                        ),
                        if (_imageUrls.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 100,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _imageUrls.length,
                              itemBuilder: (context, index) => Container(
                                margin: const EdgeInsets.only(right: 12),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        _imageUrls[index],
                                        width: 140,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 140,
                                          height: 100,
                                          color: const Color(0xFFF0F0F0),
                                          child: const Icon(Icons.broken_image),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () => _removeImage(index),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Facilities
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tiện ích khách sạn',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _facilityOptions.map((facility) {
                            final isSelected = _selectedFacilities.contains(
                              facility,
                            );
                            return GestureDetector(
                              onTap: () => _toggleFacility(facility),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF2A7AE4)
                                      : Colors.white,
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF2A7AE4)
                                        : const Color(0xFFE0E0E0),
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  facility,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF666666),
                                    fontWeight: isSelected
                                        ? FontWeight.w500
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Room Types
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
                                Icons.bed,
                                color: Color(0xFF2A7AE4),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Loại phòng',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _roomNameController,
                          decoration: const InputDecoration(
                            labelText: 'Tên loại phòng',
                            hintText: 'VD: Deluxe Double Room',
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
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _roomDescController,
                          decoration: const InputDecoration(
                            labelText: 'Mô tả phòng',
                            hintText: 'Mô tả chi tiết...',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF2A7AE4)),
                            ),
                            contentPadding: EdgeInsets.all(16),
                          ),
                          maxLines: 2,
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
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Tiện ích phòng',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF666666),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _roomAmenityOptions.map((amenity) {
                            final isSelected = _selectedRoomAmenities.contains(
                              amenity,
                            );
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedRoomAmenities.remove(amenity);
                                  } else {
                                    _selectedRoomAmenities.add(amenity);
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
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _addRoom,
                            icon: const Icon(Icons.add, size: 20),
                            label: const Text('Thêm loại phòng này'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF2A7AE4),
                              side: const BorderSide(color: Color(0xFF2A7AE4)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        if (_roomTypes.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 12),
                          const Text(
                            'Đã thêm',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF666666),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._roomTypes.map(
                            (room) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F8F8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          room.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${NumberFormat('#,###').format(room.pricePerNight)} ₫/đêm',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF00A699),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${room.maxGuests} khách • ${room.roomCount} phòng • ${room.area.toInt()} m²',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF999999),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFFE74C3C),
                                    ),
                                    onPressed: () =>
                                        _removeRoom(_roomTypes.indexOf(room)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),

            // Bottom Save Button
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
                            'LƯU KHÁCH SẠN',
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

  void _showMapPicker() async {
    if ((_latitude == null || _longitude == null) &&
        _addressController.text.isNotEmpty &&
        _cityController.text.isNotEmpty) {
      try {
        final fullAddress =
            '${_addressController.text}, ${_cityController.text}, ${_countryController.text}';
        final locations = await locationFromAddress(fullAddress);
        if (locations.isNotEmpty) {
          setState(() {
            _latitude = locations.first.latitude;
            _longitude = locations.first.longitude;
          });
        }
      } catch (e) {
        print('Lỗi lấy tọa độ từ địa chỉ: $e');
      }
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapPickerScreen()),
    );

    if (result != null && result is Map) {
      setState(() {
        _latitude = result['lat'] as double?;
        _longitude = result['lng'] as double?;
        if (result['address'] != null) {
          _addressController.text = result['address'] as String;
        }
        if (result['city'] != null && (result['city'] as String).isNotEmpty) {
          _cityController.text = result['city'] as String;
        }
        if (result['country'] != null &&
            (result['country'] as String).isNotEmpty) {
          _countryController.text = result['country'] as String;
        }
      });

      if (mounted && result['city'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Đã cập nhật vị trí'),
            backgroundColor: Color(0xFF00A699),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
