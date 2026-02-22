import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../services/review_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/models.dart';

class WriteReviewScreen extends ConsumerStatefulWidget {
  final String businessId;
  const WriteReviewScreen({super.key, required this.businessId});

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  final _commentCtrl = TextEditingController();
  double _rating = 0;
  bool _isLoading = false;
  ReviewModel? _existingReview;

  @override
  void initState() {
    super.initState();
    _loadExistingReview();
  }

  Future<void> _loadExistingReview() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final review =
        await ref.read(reviewServiceProvider).getUserReviewForBusiness(
              userId: userId,
              businessId: widget.businessId,
            );

    if (review != null && mounted) {
      setState(() {
        _existingReview = review;
        _rating = review.rating;
        _commentCtrl.text = review.comment;
      });
    }
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }

    if (_commentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final userData =
          await ref.read(authServiceProvider).getUserData(user.uid);

      if (_existingReview != null) {
        // Edit
        await ref.read(reviewServiceProvider).editReview(
              reviewId: _existingReview!.id,
              businessId: widget.businessId,
              oldRating: _existingReview!.rating,
              newRating: _rating,
              newComment: _commentCtrl.text.trim(),
            );
      } else {
        // New review
        final review = ReviewModel(
          id: '',
          businessId: widget.businessId,
          userId: user.uid,
          userName: userData?.name ?? user.displayName ?? 'User',
          userPhotoUrl: userData?.photoUrl ?? user.photoURL,
          rating: _rating,
          comment: _commentCtrl.text.trim(),
          createdAt: DateTime.now(),
        );
        await ref.read(reviewServiceProvider).addReview(review);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _existingReview != null ? 'Review updated!' : 'Review submitted!',
            ),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppTheme.primaryRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _ratingLabel {
    if (_rating == 0) return 'Tap to rate';
    if (_rating <= 1) return '😞 Poor';
    if (_rating <= 2) return '😐 Fair';
    if (_rating <= 3) return '🙂 Good';
    if (_rating <= 4) return '😊 Very Good';
    return '🤩 Excellent';
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_existingReview != null ? 'Edit Review' : 'Write Review'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rating picker
            Center(
              child: Column(
                children: [
                  const Text(
                    'How would you rate this business?',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ).animate().fadeIn(),
                  const SizedBox(height: 20),
                  RatingBar.builder(
                    initialRating: _rating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 6),
                    itemSize: 48,
                    itemBuilder: (context, _) => const Icon(
                      Icons.star_rounded,
                      color: AppTheme.primaryYellow,
                    ),
                    onRatingUpdate: (r) => setState(() => _rating = r),
                  )
                      .animate()
                      .fadeIn(delay: 100.ms)
                      .scale(begin: const Offset(0.8, 0.8)),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _ratingLabel,
                      key: ValueKey(_rating),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _rating > 0
                            ? AppTheme.primaryGreen
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Your Review',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 10),

            TextFormField(
              controller: _commentCtrl,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(
                hintText: 'Share your experience with this business...',
              ),
            ).animate().fadeIn(delay: 250.ms),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      _existingReview != null
                          ? 'Update Review'
                          : 'Submit Review',
                    ),
            ).animate().fadeIn(delay: 300.ms),
          ],
        ),
      ),
    );
  }
}
