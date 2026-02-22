import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../core/constants/app_constants.dart';

final reviewServiceProvider = Provider<ReviewService>((ref) => ReviewService());

final businessReviewsProvider =
    StreamProvider.family<List<ReviewModel>, String>((ref, businessId) {
  return ref.watch(reviewServiceProvider).getBusinessReviews(businessId);
});

final userReviewsProvider =
    StreamProvider.family<List<ReviewModel>, String>((ref, userId) {
  return ref.watch(reviewServiceProvider).getUserReviews(userId);
});

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add review
  Future<void> addReview(ReviewModel review) async {
    final batch = _firestore.batch();

    // Add review document
    final reviewRef =
        _firestore.collection(AppConstants.reviewsCollection).doc();

    batch.set(reviewRef, {
      ...review.toFirestore(),
    });

    // Update business rating
    final businessRef = _firestore
        .collection(AppConstants.businessesCollection)
        .doc(review.businessId);

    final businessDoc = await businessRef.get();
    final data = businessDoc.data();
    final oldAvg = (data?['ratingAverage'] as num?)?.toDouble() ?? 0.0;
    final oldCount = (data?['ratingCount'] as int?) ?? 0;

    final newCount = oldCount + 1;
    final newAvg = ((oldAvg * oldCount) + review.rating) / newCount;

    batch.update(businessRef, {
      'ratingAverage': double.parse(newAvg.toStringAsFixed(1)),
      'ratingCount': newCount,
    });

    await batch.commit();
  }

  // Edit review
  Future<void> editReview({
    required String reviewId,
    required String businessId,
    required double oldRating,
    required double newRating,
    required String newComment,
  }) async {
    final batch = _firestore.batch();

    final reviewRef =
        _firestore.collection(AppConstants.reviewsCollection).doc(reviewId);

    batch.update(reviewRef, {
      'rating': newRating,
      'comment': newComment,
      'updatedAt': Timestamp.now(),
    });

    // Recalculate business rating
    final businessRef = _firestore
        .collection(AppConstants.businessesCollection)
        .doc(businessId);

    final businessDoc = await businessRef.get();
    final data = businessDoc.data();
    final currentAvg = (data?['ratingAverage'] as num?)?.toDouble() ?? 0.0;
    final count = (data?['ratingCount'] as int?) ?? 1;

    final totalRating = (currentAvg * count) - oldRating + newRating;
    final newAvg = totalRating / count;

    batch.update(businessRef, {
      'ratingAverage': double.parse(newAvg.toStringAsFixed(1)),
    });

    await batch.commit();
  }

  // Delete review
  Future<void> deleteReview({
    required String reviewId,
    required String businessId,
    required double rating,
  }) async {
    final batch = _firestore.batch();

    final reviewRef =
        _firestore.collection(AppConstants.reviewsCollection).doc(reviewId);

    batch.delete(reviewRef);

    // Recalculate rating
    final businessRef = _firestore
        .collection(AppConstants.businessesCollection)
        .doc(businessId);

    final businessDoc = await businessRef.get();
    final data = businessDoc.data();
    final currentAvg = (data?['ratingAverage'] as num?)?.toDouble() ?? 0.0;
    final count = (data?['ratingCount'] as int?) ?? 1;

    final newCount = count - 1;
    final newAvg =
        newCount > 0 ? ((currentAvg * count) - rating) / newCount : 0.0;

    batch.update(businessRef, {
      'ratingAverage': double.parse(newAvg.toStringAsFixed(1)),
      'ratingCount': newCount,
    });

    await batch.commit();
  }

  // Get business reviews
  Stream<List<ReviewModel>> getBusinessReviews(String businessId) {
    return _firestore
        .collection(AppConstants.reviewsCollection)
        .where('businessId', isEqualTo: businessId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromFirestore(doc))
            .toList());
  }

  // Get user reviews
  Stream<List<ReviewModel>> getUserReviews(String userId) {
    return _firestore
        .collection(AppConstants.reviewsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromFirestore(doc))
            .toList());
  }

  // Check if user already reviewed business
  Future<ReviewModel?> getUserReviewForBusiness({
    required String userId,
    required String businessId,
  }) async {
    final snapshot = await _firestore
        .collection(AppConstants.reviewsCollection)
        .where('userId', isEqualTo: userId)
        .where('businessId', isEqualTo: businessId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return ReviewModel.fromFirestore(snapshot.docs.first);
  }

  // Business owner reply
  Future<void> addBusinessReply({
    required String reviewId,
    required String reply,
  }) async {
    await _firestore
        .collection(AppConstants.reviewsCollection)
        .doc(reviewId)
        .update({'businessReply': reply});
  }
}
