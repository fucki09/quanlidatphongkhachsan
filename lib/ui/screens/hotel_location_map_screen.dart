import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

class HotelLocationMapScreen extends StatefulWidget {
  final String hotelName;
  final String address;
  final String city;
  final String country;
  final double? latitude;
  final double? longitude;

  const HotelLocationMapScreen({
    super.key,
    required this.hotelName,
    required this.address,
    required this.city,
    required this.country,
    this.latitude,
    this.longitude,
  });

  @override
  State<HotelLocationMapScreen> createState() => _HotelLocationMapScreenState();
}

class _HotelLocationMapScreenState extends State<HotelLocationMapScreen> {
  GoogleMapController? _mapController;
  LatLng? _hotelLocation;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      // Nếu đã có tọa độ, sử dụng trực tiếp
      if (widget.latitude != null && widget.longitude != null) {
        setState(() {
          _hotelLocation = LatLng(widget.latitude!, widget.longitude!);
          _isLoading = false;
        });
        _moveToLocation();
        return;
      }

      // Nếu chưa có tọa độ, geocode từ địa chỉ
      final fullAddress = '${widget.address}, ${widget.city}, ${widget.country}';
      final locations = await locationFromAddress(fullAddress);

      if (locations.isNotEmpty) {
        setState(() {
          _hotelLocation = LatLng(
            locations.first.latitude,
            locations.first.longitude,
          );
          _isLoading = false;
        });
        _moveToLocation();
      } else {
        setState(() {
          _errorMessage = 'Không tìm thấy vị trí của địa chỉ này';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi khi tìm vị trí: $e';
        _isLoading = false;
      });
      print('Lỗi load location: $e');
    }
  }

  void _moveToLocation() {
    if (_mapController != null && _hotelLocation != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _hotelLocation!,
            zoom: 16,
            tilt: 0,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vị trí khách sạn'),
      ),
      body: Stack(
        children: [
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (_errorMessage != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadLocation,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          else if (_hotelLocation != null)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _hotelLocation!,
                zoom: 16,
              ),
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
                _moveToLocation();
              },
              markers: {
                Marker(
                  markerId: const MarkerId('hotel_location'),
                  position: _hotelLocation!,
                  infoWindow: InfoWindow(
                    title: widget.hotelName,
                    snippet: '${widget.address}, ${widget.city}',
                  ),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueRed,
                  ),
                ),
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: true,
              mapToolbarEnabled: true,
            ),

          // Thông tin khách sạn ở dưới
          if (!_isLoading && _errorMessage == null && _hotelLocation != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.red[700],
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.hotelName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${widget.address}, ${widget.city}, ${widget.country}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.directions),
                              label: const Text('Chỉ đường'),
                              onPressed: () {
                                // TODO: Mở ứng dụng bản đồ để chỉ đường
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Tính năng chỉ đường sẽ được thêm sau'),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.share),
                              label: const Text('Chia sẻ'),
                              onPressed: () {
                                // TODO: Chia sẻ vị trí
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Tính năng chia sẻ sẽ được thêm sau'),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

