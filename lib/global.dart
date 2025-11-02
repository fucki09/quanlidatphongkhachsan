import 'models/destination.dart';
import 'models/user.dart';
import 'models/hotel.dart';

// In-memory simple list used by details.dart; will be populated at app start.
List<Destination> destinationsList = [];

// Hotels list loaded from Firestore
List<Hotel> hotelsList = [];

// Combined list of hotels converted to destinations for display
List<Destination> get allDestinations {
  final hotelDestinations = hotelsList
      .map((hotel) => Destination.fromMap(hotel.toDestinationMap()))
      .toList();
  // Combine both old destinations and new hotels
  return [...destinationsList, ...hotelDestinations];
}

// Search hotels by query (city, room name, hotel name)
List<Destination> searchDestinations(String query) {
  if (query.isEmpty) return allDestinations;

  final lowerQuery = query.toLowerCase();
  final results = <Destination>[];

  // Search in regular destinations
  results.addAll(
    destinationsList.where(
      (d) =>
          d.hotelName.toLowerCase().contains(lowerQuery) ||
          d.placeName.toLowerCase().contains(lowerQuery),
    ),
  );

  // Search in hotels (by hotel name, city, address, or room types)
  for (var hotel in hotelsList) {
    final matchesHotelName = hotel.name.toLowerCase().contains(lowerQuery);
    final matchesCity =
        hotel.city.toLowerCase().contains(lowerQuery) ||
        hotel.province.toLowerCase().contains(lowerQuery);
    final matchesAddress = hotel.address.toLowerCase().contains(lowerQuery);
    final matchesRoom = hotel.roomTypes.any(
      (room) => room.name.toLowerCase().contains(lowerQuery),
    );

    if (matchesHotelName || matchesCity || matchesAddress || matchesRoom) {
      results.add(Destination.fromMap(hotel.toDestinationMap()));
    }
  }

  return results;
}

// Current signed-in user (null if not signed in)
User? currentUser;
