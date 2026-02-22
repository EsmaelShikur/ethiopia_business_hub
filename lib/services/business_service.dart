import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import '../models/models.dart';
import '../core/constants/app_constants.dart';

final businessServiceProvider =
    Provider<BusinessService>((ref) => BusinessService());

// Providers
final featuredBusinessesProvider = StreamProvider<List<BusinessModel>>((ref) {
  return ref.watch(businessServiceProvider).getFeaturedBusinesses();
});

final recentBusinessesProvider = StreamProvider<List<BusinessModel>>((ref) {
  return ref.watch(businessServiceProvider).getRecentBusinesses();
});

final topRatedBusinessesProvider = StreamProvider<List<BusinessModel>>((ref) {
  return ref.watch(businessServiceProvider).getTopRatedBusinesses();
});

final businessDetailProvider =
    StreamProvider.family<BusinessModel?, String>((ref, id) {
  return ref.watch(businessServiceProvider).getBusinessById(id);
});

final businessesByCategoryProvider =
    StreamProvider.family<List<BusinessModel>, String>((ref, category) {
  return ref.watch(businessServiceProvider).getBusinessesByCategory(category);
});

class BusinessService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Create business
  Future<String> createBusiness(BusinessModel business) async {
    final ref = _firestore.collection(AppConstants.businessesCollection).doc();
    final businessWithId = BusinessModel(
      id: ref.id,
      ownerId: business.ownerId,
      name: business.name,
      description: business.description,
      category: business.category,
      city: business.city,
      phone: business.phone,
      telegramLink: business.telegramLink,
      website: business.website,
      email: business.email,
      logoUrl: business.logoUrl,
      coverUrl: business.coverUrl,
      galleryUrls: business.galleryUrls,
      createdAt: DateTime.now(),
    );
    await ref.set(businessWithId.toFirestore());
    return ref.id;
  }

  // Get business by ID (stream)
  Stream<BusinessModel?> getBusinessById(String id) {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? BusinessModel.fromFirestore(doc) : null);
  }

  // Get featured businesses
  Stream<List<BusinessModel>> getFeaturedBusinesses() {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .where('isApproved', isEqualTo: true)
        .where('isFeatured', isEqualTo: true)
        .limit(AppConstants.featuredCount)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusinessModel.fromFirestore(doc))
            .toList());
  }

  // Get recent businesses
  Stream<List<BusinessModel>> getRecentBusinesses() {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .where('isApproved', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(AppConstants.recentCount)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusinessModel.fromFirestore(doc))
            .toList());
  }

  // Get top rated businesses
  Stream<List<BusinessModel>> getTopRatedBusinesses() {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .where('isApproved', isEqualTo: true)
        .orderBy('ratingAverage', descending: true)
        .limit(AppConstants.topRatedCount)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusinessModel.fromFirestore(doc))
            .toList());
  }

  // Get by category
  Stream<List<BusinessModel>> getBusinessesByCategory(String category) {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .where('isApproved', isEqualTo: true)
        .where('category', isEqualTo: category)
        .orderBy('ratingAverage', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusinessModel.fromFirestore(doc))
            .toList());
  }

  // Search businesses
  Future<List<BusinessModel>> searchBusinesses({
    String? query,
    String? category,
    String? city,
    double? minRating,
    String sortBy = 'ratingAverage', // ratingAverage | createdAt | name
    bool descending = true,
    int limit = AppConstants.pageSize,
    DocumentSnapshot? lastDocument,
  }) async {
    Query q = _firestore
        .collection(AppConstants.businessesCollection)
        .where('isApproved', isEqualTo: true);

    if (category != null && category.isNotEmpty) {
      q = q.where('category', isEqualTo: category);
    }
    if (city != null && city.isNotEmpty) {
      q = q.where('city', isEqualTo: city);
    }
    if (minRating != null) {
      q = q.where('ratingAverage', isGreaterThanOrEqualTo: minRating);
    }

    q = q.orderBy(sortBy, descending: descending).limit(limit);

    if (lastDocument != null) {
      q = q.startAfterDocument(lastDocument);
    }

    final snapshot = await q.get();
    var businesses =
        snapshot.docs.map((doc) => BusinessModel.fromFirestore(doc)).toList();

    // Client-side text search (Firestore doesn't support full-text search natively)
    if (query != null && query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      businesses = businesses
          .where((b) =>
              b.name.toLowerCase().contains(lowerQuery) ||
              b.description.toLowerCase().contains(lowerQuery) ||
              b.city.toLowerCase().contains(lowerQuery))
          .toList();
    }

    return businesses;
  }

  // Get businesses owned by user
  Stream<List<BusinessModel>> getMyBusinesses(String userId) {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusinessModel.fromFirestore(doc))
            .toList());
  }

  // Update business
  Future<void> updateBusiness(String id, Map<String, dynamic> updates) async {
    updates['updatedAt'] = Timestamp.now();
    await _firestore
        .collection(AppConstants.businessesCollection)
        .doc(id)
        .update(updates);
  }

  // Delete business
  Future<void> deleteBusiness(String id) async {
    await _firestore
        .collection(AppConstants.businessesCollection)
        .doc(id)
        .delete();
  }

  // Upload image to Firebase Storage
  Future<String> uploadImage(File file, String path) async {
    final ref =
        _storage.ref().child('$path/${DateTime.now().millisecondsSinceEpoch}');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  // Toggle save business
  Future<void> toggleSaveBusiness(String userId, String businessId) async {
    final userRef =
        _firestore.collection(AppConstants.usersCollection).doc(userId);

    final doc = await userRef.get();
    final savedBusinesses =
        List<String>.from((doc.data())?['savedBusinesses'] ?? []);

    if (savedBusinesses.contains(businessId)) {
      savedBusinesses.remove(businessId);
    } else {
      savedBusinesses.add(businessId);
    }

    await userRef.update({'savedBusinesses': savedBusinesses});
  }

  // Get saved businesses
  Future<List<BusinessModel>> getSavedBusinesses(List<String> ids) async {
    if (ids.isEmpty) return [];

    final snapshots = await Future.wait(
      ids.map((id) => _firestore
          .collection(AppConstants.businessesCollection)
          .doc(id)
          .get()),
    );

    return snapshots
        .where((doc) => doc.exists)
        .map((doc) => BusinessModel.fromFirestore(doc))
        .toList();
  }

  // Admin: Approve/reject business
  Future<void> approveOrRejectBusiness(String id, bool approve) async {
    await _firestore
        .collection(AppConstants.businessesCollection)
        .doc(id)
        .update({'isApproved': approve});
  }

  // Admin: Get pending businesses
  Stream<List<BusinessModel>> getPendingBusinesses() {
    return _firestore
        .collection(AppConstants.businessesCollection)
        .where('isApproved', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusinessModel.fromFirestore(doc))
            .toList());
  }
}
