class Destination {
  final int id;
  final String hotelName;
  final String placeName;
  final String imageUrl;
  final String date;
  final double price;

  Destination({required this.id, required this.hotelName, required this.placeName, required this.imageUrl, required this.date, required this.price});

  factory Destination.fromMap(Map<String, dynamic> m) => Destination(
    id: m['id'] as int,
    hotelName: m['hotelName'] as String,
    placeName: m['placeName'] as String,
    imageUrl: m['imageUrl'] as String,
    date: m['date'] as String,
    price: (m['price'] as num).toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'hotelName': hotelName,
    'placeName': placeName,
    'imageUrl': imageUrl,
    'date': date,
    'price': price,
  };
}
