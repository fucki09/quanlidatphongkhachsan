class Hotel {
  final int id;
  final String name;
  final String address;
  final String city;
  final String province;
  final String country;
  final String description;
  final double rating;
  final int reviewCount;
  final String checkInTime;
  final String checkOutTime;
  final String cancellationPolicy;
  final List<String> facilities;
  final List<String> imageUrls;
  final List<RoomType> roomTypes;
  final double price; // Giá thấp nhất
  final int totalRooms;
  final double? latitude;
  final double? longitude;
  final String? phone; // Số điện thoại khách sạn

  Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.province,
    required this.country,
    required this.description,
    this.rating = 4.0,
    this.reviewCount = 0,
    this.checkInTime = '14:00',
    this.checkOutTime = '12:00',
    this.cancellationPolicy = 'Miễn phí hủy trước 24h',
    this.facilities = const [],
    this.imageUrls = const [],
    this.roomTypes = const [],
    required this.price,
    this.totalRooms = 1,
    this.latitude,
    this.longitude,
    this.phone,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'address': address,
    'city': city,
    'province': province,
    'country': country,
    'description': description,
    'rating': rating,
    'reviewCount': reviewCount,
    'checkInTime': checkInTime,
    'checkOutTime': checkOutTime,
    'cancellationPolicy': cancellationPolicy,
    'facilities': facilities,
    'imageUrls': imageUrls,
    'roomTypes': roomTypes.map((r) => r.toMap()).toList(),
    'price': price,
    'totalRooms': totalRooms,
    'latitude': latitude,
    'longitude': longitude,
    'phone': phone,
  };

  factory Hotel.fromMap(Map<String, dynamic> m) => Hotel(
    id: m['id'] as int,
    name: m['name'] as String,
    address: m['address'] as String,
    city: m['city'] as String,
    province: m['province'] as String,
    country: m['country'] as String,
    description: m['description'] as String,
    rating: (m['rating'] as num).toDouble(),
    reviewCount: m['reviewCount'] as int,
    checkInTime: m['checkInTime'] as String,
    checkOutTime: m['checkOutTime'] as String,
    cancellationPolicy: m['cancellationPolicy'] as String,
    facilities: List<String>.from(m['facilities'] ?? []),
    imageUrls: List<String>.from(m['imageUrls'] ?? []),
    roomTypes: (m['roomTypes'] as List?)
            ?.map((r) => RoomType.fromMap(r))
            .toList() ??
        [],
    price: (m['price'] as num).toDouble(),
    totalRooms: m['totalRooms'] as int,
    latitude: m['latitude'] != null ? (m['latitude'] as num).toDouble() : null,
    longitude: m['longitude'] != null ? (m['longitude'] as num).toDouble() : null,
  );

  // Convert Hotel to Destination for display compatibility
  Map<String, dynamic> toDestinationMap() => {
    'id': id,
    'hotelName': name,
    'placeName': city,
    'imageUrl': imageUrls.isNotEmpty ? imageUrls[0] : '',
    'date': 'Available now',
    'price': price,
  };
}

class RoomType {
  final int id;
  final String name;
  final String description;
  final double pricePerNight;
  final int maxGuests;
  final int roomCount;
  final List<String> amenities;
  final double area;
  final String bedType;

  RoomType({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerNight,
    this.maxGuests = 2,
    this.roomCount = 1,
    this.amenities = const [],
    this.area = 25.0,
    this.bedType = 'Giường đôi',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'pricePerNight': pricePerNight,
    'maxGuests': maxGuests,
    'roomCount': roomCount,
    'amenities': amenities,
    'area': area,
    'bedType': bedType,
  };

  factory RoomType.fromMap(Map<String, dynamic> m) => RoomType(
    id: m['id'] as int,
    name: m['name'] as String,
    description: m['description'] as String,
    pricePerNight: (m['pricePerNight'] as num).toDouble(),
    maxGuests: m['maxGuests'] as int,
    roomCount: m['roomCount'] as int,
    amenities: List<String>.from(m['amenities'] ?? []),
    area: (m['area'] as num).toDouble(),
    bedType: m['bedType'] as String,
  );
}

