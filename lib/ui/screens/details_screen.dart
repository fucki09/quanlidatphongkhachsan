import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../global.dart' as g;
import '../../models/hotel.dart';
import '../../models/review.dart';
import '../../services/review_service.dart';
import '../widgets/facility_chip.dart';
import '../widgets/rating_badge.dart';
import '../widgets/price_tag.dart';
import 'booking_screen.dart';
import 'login_screen.dart';
import 'hotel_location_map_screen.dart';
import '../../services/favorite_service.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final _reviewService = ReviewService();
  final _favoriteService = FavoriteService();
  List<Review> _reviews = [];
  bool _isLoadingReviews = false;
  bool _hasLoadedReviews = false;
  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;
  bool _isFavorite = false;
  bool _isLoadingFavorite = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _checkFavorite(int hotelId) async {
    if (!_isLoadingFavorite) return;

    final user = g.currentUser;
    if (user == null) {
      setState(() {
        _isLoadingFavorite = false;
      });
      return;
    }

    final isFav = await _favoriteService.isFavorite(hotelId);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
        _isLoadingFavorite = false;
      });
    }
  }

  Future<void> _toggleFavorite(int hotelId) async {
    final user = g.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để sử dụng tính năng yêu thích'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });

    try {
      await _favoriteService.toggleFavorite(hotelId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isFavorite
                  ? 'Đã thêm vào danh sách yêu thích'
                  : 'Đã xóa khỏi danh sách yêu thích',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      // Revert on error
      setState(() {
        _isFavorite = !_isFavorite;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Show title in AppBar when scrolled past 200px
    if (_scrollController.offset > 200 && !_showTitle) {
      setState(() => _showTitle = true);
    } else if (_scrollController.offset <= 200 && _showTitle) {
      setState(() => _showTitle = false);
    }
  }

  Future<void> _loadReviews(int hotelId) async {
    if (_hasLoadedReviews) return;

    Hotel? hotel;
    try {
      hotel = g.hotelsList.firstWhere((h) => h.id == hotelId);
    } catch (_) {
      hotel = null;
    }

    if (hotel != null) {
      setState(() {
        _isLoadingReviews = true;
      });

      try {
        final allReviews = await _reviewService.loadReviewsByHotel(hotel.name);
        setState(() {
          _reviews = allReviews;
          _isLoadingReviews = false;
          _hasLoadedReviews = true;
        });
      } catch (e) {
        setState(() {
          _isLoadingReviews = false;
        });
        print('Error loading reviews: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments as int;

    Hotel? hotel;
    try {
      hotel = g.hotelsList.firstWhere((h) => h.id == id);
    } catch (_) {
      hotel = null;
    }

    if (hotel != null) {
      if (!_hasLoadedReviews) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadReviews(id);
        });
      }
      if (_isLoadingFavorite) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkFavorite(id);
        });
      }
    }

    if (hotel != null) {
      return _buildHotelDetailsScreen(context, hotel);
    } else {
      return _buildDestinationDetailsScreen(context, id);
    }
  }

  Widget _buildHotelDetailsScreen(BuildContext context, Hotel hotel) {
    final formatter = NumberFormat('#,###');

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            // ✅ FIX: Title không scale khi scroll
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                left: 56,
                bottom: 16,
                right: 16,
              ),
              title: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _showTitle ? 1.0 : 0.0,
                child: Text(
                  hotel.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    // ✅ FIX: Không cho chữ scale
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    hotel.imageUrls.isNotEmpty ? hotel.imageUrls[0] : '',
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) =>
                        Container(color: Colors.grey[200]),
                  ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                  // Rating Badge
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: RatingBadge(
                      rating: hotel.rating,
                      reviewsCount: hotel.reviewCount,
                    ),
                  ),
                  // Favorite button
                  Positioned(
                    left: 16,
                    top: 16,
                    child: InkWell(
                      onTap: () => _toggleFavorite(hotel.id),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: _isLoadingFavorite
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: _isFavorite
                                    ? Colors.red
                                    : Colors.black87,
                                size: 22,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hotel name
                  Text(
                    hotel.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Location - có thể bấm để xem trên map
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HotelLocationMapScreen(
                            hotelName: hotel.name,
                            address: hotel.address,
                            city: hotel.city,
                            country: hotel.country,
                            latitude: hotel.latitude,
                            longitude: hotel.longitude,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 20,
                            color: Colors.red[600],
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${hotel.address}, ${hotel.city}, ${hotel.country}',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.blue[700],
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Phone number
                  if (hotel.phone != null && hotel.phone!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 20, color: Colors.green[600]),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            hotel.phone!,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            // Có thể mở dialer app
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.phone_callback,
                              size: 20,
                              color: Colors.green[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Price
                  Row(
                    children: [
                      PriceTag(
                        priceText: 'Từ ${formatter.format(hotel.price)} ₫',
                        suffix: '/đêm',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Check-in/out times
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          Icons.login,
                          'Check-in',
                          hotel.checkInTime,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          Icons.logout,
                          'Check-out',
                          hotel.checkOutTime,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  const Text(
                    'Mô tả',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hotel.description.isEmpty
                        ? 'Khách sạn nằm ở vị trí thuận lợi, có đầy đủ tiện nghi cơ bản.'
                        : hotel.description,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Facilities
                  if (hotel.facilities.isNotEmpty) ...[
                    const Text(
                      'Tiện ích',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hotel.facilities
                          .map(
                            (facility) => FacilityChip(
                              icon: _getFacilityIcon(facility),
                              label: facility,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Cancellation Policy
                  const Text(
                    'Chính sách hủy',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: Colors.orange[700],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            hotel.cancellationPolicy,
                            style: TextStyle(
                              color: Colors.orange[900],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Room Types
                  if (hotel.roomTypes.isNotEmpty) ...[
                    const Text(
                      'Loại phòng',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...hotel.roomTypes.map(
                      (room) => _buildRoomTypeCard(context, room),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Reviews
                  const Text(
                    'Đánh giá khách hàng',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_isLoadingReviews)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_reviews.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.star_border,
                            size: 40,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Chưa có đánh giá nào',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._reviews
                        .take(5)
                        .map((review) => _buildReviewCard(review)),
                  if (_reviews.length > 5) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          // TODO: Navigate to all reviews screen
                        },
                        child: Text('Xem tất cả đánh giá (${_reviews.length})'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Additional Images
                  if (hotel.imageUrls.length > 1) ...[
                    const Text(
                      'Hình ảnh khác',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: hotel.imageUrls.length,
                        itemBuilder: (context, index) => Container(
                          margin: const EdgeInsets.only(right: 12),
                          width: 160,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              hotel.imageUrls[index],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.image),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 100), // Space for bottom bar
                ],
              ),
            ),
          ),
        ],
      ),
      // ✅ FIX: Bottom bar cố định, không scroll theo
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Từ',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        '${formatter.format(hotel.price)} ₫/đêm',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);

                    if (g.currentUser == null) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );

                      if (g.currentUser == null) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Bạn cần đăng nhập để đặt phòng'),
                          ),
                        );
                        return;
                      }
                    }

                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => BookingScreen(
                            hotelName: hotel.name,
                            placeName: hotel.city,
                            basePrice: hotel.price,
                            roomTypes: hotel.roomTypes.isNotEmpty
                                ? hotel.roomTypes
                                : null,
                            hotelId: hotel.id,
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Đặt phòng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationDetailsScreen(BuildContext context, int id) {
    final d = g.destinationsList.firstWhere((e) => e.id == id);
    final formatter = NumberFormat('#,###');

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                left: 56,
                bottom: 16,
                right: 16,
              ),
              title: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _showTitle ? 1.0 : 0.0,
                child: Text(
                  d.hotelName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    d.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) =>
                        Container(color: Colors.grey[200]),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 16,
                    bottom: 16,
                    child: RatingBadge(rating: 4.6, reviewsCount: 120),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.hotelName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    d.placeName,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      PriceTag(
                        priceText: 'Từ ${formatter.format(d.price)} ₫',
                        suffix: '/đêm',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Mô tả',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Khách sạn nằm ở vị trí thuận lợi, có đầy đủ tiện nghi cơ bản, phù hợp cho du lịch và công tác.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      FacilityChip(icon: Icons.wifi, label: 'Wi‑Fi miễn phí'),
                      FacilityChip(icon: Icons.pool, label: 'Hồ bơi'),
                      FacilityChip(
                        icon: Icons.local_parking,
                        label: 'Bãi đỗ xe',
                      ),
                      FacilityChip(icon: Icons.spa, label: 'Spa'),
                    ],
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Từ',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        '${formatter.format(d.price)} ₫/đêm',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);

                    if (g.currentUser == null) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );

                      if (g.currentUser == null) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Bạn cần đăng nhập để đặt phòng'),
                          ),
                        );
                        return;
                      }
                    }

                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => BookingScreen(
                            hotelName: d.hotelName,
                            placeName: d.placeName,
                            basePrice: d.price,
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Đặt phòng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomTypeCard(BuildContext context, RoomType room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  room.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${NumberFormat('#,###').format(room.pricePerNight)} ₫/đêm',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          if (room.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              room.description,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _buildRoomFeature(Icons.people, '${room.maxGuests} khách'),
              _buildRoomFeature(Icons.square_foot, '${room.area.toInt()} m²'),
              _buildRoomFeature(Icons.bed, room.bedType),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomFeature(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
      ],
    );
  }

  IconData _getFacilityIcon(String facility) {
    const icons = <String, IconData>{
      'WiFi miễn phí': Icons.wifi,
      'Hồ bơi': Icons.pool,
      'Fitness center': Icons.fitness_center,
      'Spa': Icons.spa,
      'Nhà hàng': Icons.restaurant,
      'Bar': Icons.local_bar,
      'Thang máy': Icons.elevator,
      'Bãi đỗ xe': Icons.local_parking,
      'Lễ tân 24/7': Icons.support_agent,
      'Dọn phòng hằng ngày': Icons.cleaning_services,
      'Phòng gym': Icons.fitness_center,
      'Sân tennis': Icons.sports_tennis,
      'Trung tâm hội nghị': Icons.meeting_room,
      'Dịch vụ giặt ủi': Icons.local_laundry_service,
      'Dịch vụ đưa đón': Icons.airport_shuttle,
    };
    return icons[facility] ?? Icons.check_circle_outline;
  }

  Widget _buildReviewCard(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.blue[100],
                child: Icon(Icons.person, color: Colors.blue[700], size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd/MM/yyyy').format(review.createdAt),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  ...List.generate(5, (index) {
                    return Icon(
                      index < review.rating ? Icons.star : Icons.star_border,
                      size: 16,
                      color: Colors.amber,
                    );
                  }),
                ],
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
