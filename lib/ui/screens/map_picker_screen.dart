import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? mapController;
  LatLng? currentLocation;
  LatLng? selectedLocation;
  bool isLoading = false;
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  Timer? debounceTimer;
  List<Map<String, dynamic>> searchResults = [];
  StreamSubscription<Position>? positionStream;
  List<String> recentSearches = [];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    searchFocusNode.addListener(() {
      setState(() {
        isSearching = searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    positionStream?.cancel();
    debounceTimer?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => isLoading = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng bật GPS trong cài đặt thiết bị.'),
          backgroundColor: Colors.orange,
        ),
      );
      setState(() => isLoading = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bạn đã từ chối quyền truy cập vị trí.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => isLoading = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hãy bật quyền truy cập vị trí trong cài đặt.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
      setState(() => isLoading = false);
      return;
    }

    try {
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0,
        ),
      );

      if (pos.accuracy > 50) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Độ chính xác thấp (±${pos.accuracy.toInt()}m). Đang cải thiện...',
            ),
            backgroundColor: Colors.orange,
          ),
        );

        await Future.delayed(const Duration(seconds: 2));
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 0,
          ),
        );
      }

      setState(() {
        currentLocation = LatLng(pos.latitude, pos.longitude);
        selectedLocation = currentLocation;
      });

      mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: currentLocation!, zoom: 17, tilt: 0),
        ),
      );

      _startLocationTracking();
    } catch (e) {
      print('Lỗi lấy vị trí: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể lấy vị trí: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => isLoading = false);
  }

  void _startLocationTracking() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 5,
    );

    positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            setState(() {
              currentLocation = LatLng(position.latitude, position.longitude);
            });
          },
        );
  }

  Future<void> _searchPlace(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() => searchResults.clear());
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await locationFromAddress("$trimmed, Vietnam");

      List<Map<String, dynamic>> results = [];
      for (var loc in result) {
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );

          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final name = [
              p.name,
              p.street,
              p.subLocality,
              p.locality,
            ].where((s) => s != null && s.isNotEmpty).join(', ');

            results.add({
              'lat': loc.latitude,
              'lng': loc.longitude,
              'name': name.isNotEmpty ? name : 'Vị trí',
              'address': [
                p.locality,
                p.administrativeArea,
              ].where((s) => s != null && s.isNotEmpty).join(', '),
            });
          }
        } catch (e) {
          print('Lỗi lấy chi tiết: $e');
        }
      }

      setState(() {
        searchResults = results;
      });
    } catch (e) {
      print('Lỗi tìm kiếm địa điểm: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không tìm thấy kết quả phù hợp'),
          backgroundColor: Colors.orange,
        ),
      );
    }

    setState(() => isLoading = false);
  }

  Future<Map<String, String>> _getAddressInfo(LatLng location) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        final streetAddress = [
          p.street,
          p.subThoroughfare,
          p.thoroughfare,
        ].where((s) => s != null && s.isNotEmpty).join(', ');

        final fullAddress = [
          streetAddress,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.country,
        ].where((s) => s != null && s.isNotEmpty).join(', ');

        return {
          'address': streetAddress.isNotEmpty
              ? streetAddress
              : (p.locality ?? ''),
          'city': p.locality ?? p.administrativeArea ?? '',
          'country': p.country ?? '',
          'fullAddress': fullAddress.isNotEmpty
              ? fullAddress
              : '${location.latitude}, ${location.longitude}',
        };
      }
    } catch (e) {
      print('Lỗi lấy địa chỉ: $e');
    }
    return {
      'address': '',
      'city': '',
      'country': '',
      'fullAddress': '${location.latitude}, ${location.longitude}',
    };
  }

  Future<String> _getAddress(LatLng location) async {
    final info = await _getAddressInfo(location);
    return info['fullAddress'] ?? '${location.latitude}, ${location.longitude}';
  }

  void _selectLocation(LatLng pos) async {
    setState(() => selectedLocation = pos);
    final address = await _getAddress(pos);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã chọn: $address'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _moveToPlace(Map<String, dynamic> place) {
    final pos = LatLng(place['lat'], place['lng']);
    mapController?.animateCamera(CameraUpdate.newLatLngZoom(pos, 17));
    _selectLocation(pos);

    // Thêm vào lịch sử tìm kiếm
    final searchText = place['name'];
    if (!recentSearches.contains(searchText)) {
      setState(() {
        recentSearches.insert(0, searchText);
        if (recentSearches.length > 5) recentSearches.removeLast();
      });
    }

    setState(() {
      searchResults.clear();
      isSearching = false;
    });
    searchController.clear();
    searchFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🗺️ Google Map
          if (currentLocation != null)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: currentLocation!,
                zoom: 17,
              ),
              onMapCreated: (controller) => mapController = controller,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              onTap: (pos) {
                if (!isSearching) _selectLocation(pos);
              },
              markers: {
                if (selectedLocation != null)
                  Marker(
                    markerId: const MarkerId('selected'),
                    position: selectedLocation!,
                    draggable: true,
                    onDragEnd: (pos) => _selectLocation(pos),
                  ),
              },
            )
          else
            const Center(child: CircularProgressIndicator()),

          // 🔍 Search Bar như Google Maps
          SafeArea(
            child: Column(
              children: [
                // Search input
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Back button khi đang search
                      if (isSearching)
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () {
                            searchFocusNode.unfocus();
                            searchController.clear();
                            setState(() {
                              searchResults.clear();
                              isSearching = false;
                            });
                          },
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.menu),
                          onPressed: () {
                            // Menu action
                          },
                        ),

                      // Search field
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          focusNode: searchFocusNode,
                          decoration: InputDecoration(
                            hintText: "Tìm kiếm địa điểm",
                            hintStyle: TextStyle(color: Colors.grey[600]),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                          ),
                          onChanged: (value) {
                            debounceTimer?.cancel();
                            debounceTimer = Timer(
                              const Duration(milliseconds: 600),
                              () => _searchPlace(value),
                            );
                          },
                        ),
                      ),

                      // Clear button
                      if (searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchResults.clear());
                          },
                        ),

                      // Voice search
                      IconButton(
                        icon: const Icon(Icons.mic, color: Colors.blue),
                        onPressed: () {
                          // Voice search action
                        },
                      ),
                    ],
                  ),
                ),

                // Search Results Panel
                if (isSearching)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Loading indicator
                          if (isLoading)
                            const LinearProgressIndicator(minHeight: 2),

                          // Search results
                          if (searchResults.isNotEmpty)
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                itemCount: searchResults.length,
                                separatorBuilder: (context, index) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final item = searchResults[index];
                                  return ListTile(
                                    leading: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.location_on,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      item['name'] ?? 'Vị trí',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text(
                                      item['address'] ?? '',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    onTap: () => _moveToPlace(item),
                                  );
                                },
                              ),
                            )
                          // Recent searches
                          else if (searchController.text.isEmpty &&
                              recentSearches.isNotEmpty)
                            Expanded(
                              child: ListView(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      8,
                                      16,
                                      8,
                                    ),
                                    child: Text(
                                      'Tìm kiếm gần đây',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                  ...recentSearches.map(
                                    (search) => ListTile(
                                      leading: const Icon(
                                        Icons.history,
                                        color: Colors.grey,
                                      ),
                                      title: Text(search),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.clear, size: 18),
                                        onPressed: () {
                                          setState(() {
                                            recentSearches.remove(search);
                                          });
                                        },
                                      ),
                                      onTap: () {
                                        searchController.text = search;
                                        _searchPlace(search);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            )
                          // No results
                          else if (searchController.text.isNotEmpty &&
                              searchResults.isEmpty &&
                              !isLoading)
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 48,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Không tìm thấy kết quả',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 📍 Confirm button (ẩn khi đang search)
          if (!isSearching && selectedLocation != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check),
                label: const Text(
                  "Xác nhận vị trí",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 4,
                ),
                onPressed: () async {
                  final addressInfo = await _getAddressInfo(selectedLocation!);
                  Navigator.pop(context, {
                    'lat': selectedLocation!.latitude,
                    'lng': selectedLocation!.longitude,
                    'address': addressInfo['address'] ?? '',
                    'city': addressInfo['city'] ?? '',
                    'country': addressInfo['country'] ?? '',
                    'fullAddress': addressInfo['fullAddress'] ?? '',
                  });
                },
              ),
            ),

          // 🎯 My Location Button (ẩn khi đang search)
          if (!isSearching)
            Positioned(
              bottom: 100,
              right: 16,
              child: FloatingActionButton(
                mini: true,
                backgroundColor: Colors.white,
                elevation: 4,
                onPressed: _getCurrentLocation,
                child: const Icon(Icons.my_location, color: Colors.blue),
              ),
            ),
        ],
      ),
    );
  }
}
