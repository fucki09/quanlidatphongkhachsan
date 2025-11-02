import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/booking.dart';
import '../../models/review.dart';
import '../../services/review_service.dart';

class ReviewScreen extends StatefulWidget {
  final Booking booking;
  final Review? existingReview;

  const ReviewScreen({
    super.key,
    required this.booking,
    this.existingReview,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _reviewService = ReviewService();
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // If editing existing review, populate fields
    if (widget.existingReview != null) {
      _rating = widget.existingReview!.rating;
      _commentController.text = widget.existingReview!.comment;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (widget.existingReview != null) {
        // Update existing review
        final review = Review(
          id: widget.existingReview!.id,
          bookingId: widget.booking.id,
          hotelName: widget.booking.hotelName,
          hotelId: widget.booking.hotelName, // Using hotel name as ID for now
          customerName: widget.booking.customerName,
          customerEmail: widget.booking.customerEmail,
          rating: _rating,
          comment: _commentController.text.trim(),
          createdAt: widget.existingReview!.createdAt, // Keep original date
        );

        await _reviewService.updateReview(widget.existingReview!.id, review);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã cập nhật đánh giá!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Add new review
        final review = Review(
          id: const Uuid().v4(),
          bookingId: widget.booking.id,
          hotelName: widget.booking.hotelName,
          hotelId: widget.booking.hotelName, // Using hotel name as ID for now
          customerName: widget.booking.customerName,
          customerEmail: widget.booking.customerEmail,
          rating: _rating,
          comment: _commentController.text.trim(),
          createdAt: DateTime.now(),
        );

        await _reviewService.addReview(review);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cảm ơn bạn đã đánh giá!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.of(context).pop(true); // Return true to indicate success
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đánh giá'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.booking.hotelName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.booking.placeName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Rating
            Text(
              'Đánh giá:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starIndex = index + 1;
                return IconButton(
                  onPressed: () {
                    setState(() {
                      _rating = starIndex;
                    });
                  },
                  icon: Icon(
                    _rating >= starIndex ? Icons.star : Icons.star_border,
                    color: _rating >= starIndex ? Colors.amber : Colors.grey,
                    size: 40,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '$_rating sao',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade700,
                    ),
              ),
            ),
            const SizedBox(height: 24),

            // Comment
            Text(
              'Nhận xét của bạn:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              decoration: InputDecoration(
                hintText: 'Chia sẻ trải nghiệm của bạn tại khách sạn...',
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 32),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitReview,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(_isSubmitting 
                    ? 'Đang gửi...' 
                    : widget.existingReview != null 
                        ? 'Cập nhật đánh giá' 
                        : 'Gửi đánh giá'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

