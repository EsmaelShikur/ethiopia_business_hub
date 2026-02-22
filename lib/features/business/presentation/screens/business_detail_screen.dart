// ignore_for_file: deprecated_member_use, unused_import

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../services/business_service.dart';
import '../../../../services/review_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/chat_service.dart';
import '../../../../models/models.dart';

class BusinessDetailScreen extends ConsumerStatefulWidget {
  final String businessId;
  const BusinessDetailScreen({super.key, required this.businessId});

  @override
  ConsumerState<BusinessDetailScreen> createState() =>
      _BusinessDetailScreenState();
}

class _BusinessDetailScreenState extends ConsumerState<BusinessDetailScreen> {
  bool _isSaved = false;
  final _replyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
  }

  Future<void> _checkIfSaved() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final user = await ref.read(authServiceProvider).getUserData(userId);
    if (mounted) {
      setState(() => _isSaved =
          user?.savedBusinesses.contains(widget.businessId) ?? false);
    }
  }

  Future<void> _toggleSave() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    await ref
        .read(businessServiceProvider)
        .toggleSaveBusiness(userId, widget.businessId);
    setState(() => _isSaved = !_isSaved);
  }

  Future<void> _startChat(BusinessModel business) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userData = await ref.read(authServiceProvider).getUserData(user.uid);
    if (userData == null) return;

    final chatId = await ref.read(chatServiceProvider).getOrCreateChat(
          userId: user.uid,
          businessId: widget.businessId,
          userName: userData.name,
          businessName: business.name,
          userPhotoUrl: userData.photoUrl,
          businessLogoUrl: business.logoUrl,
        );

    if (mounted) {
      context.push('/chat/$chatId', extra: {
        'name': business.name,
        'photo': business.logoUrl,
      });
    }
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final businessAsync = ref.watch(businessDetailProvider(widget.businessId));
    final reviewsAsync = ref.watch(businessReviewsProvider(widget.businessId));
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return businessAsync.when(
      data: (business) {
        if (business == null) {
          return const Scaffold(
            body: Center(child: Text('Business not found')),
          );
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Cover image sliver app bar
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                leading: IconButton(
                  onPressed: () => context.pop(),
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: _toggleSave,
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _isSaved ? AppTheme.primaryRed : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Share.share(
                      'Check out ${business.name} on Ethiopia Business Hub!',
                    ),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.share_outlined,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: business.coverUrl != null
                      ? CachedNetworkImage(
                          imageUrl: business.coverUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppTheme.primaryGreen,
                                Color(0xFF0F4A26)
                              ],
                            ),
                          ),
                        ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Business header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Logo
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: business.logoUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: business.logoUrl!,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 72,
                                    height: 72,
                                    color:
                                        AppTheme.primaryGreen.withOpacity(0.1),
                                    child: const Icon(
                                      Icons.store_rounded,
                                      color: AppTheme.primaryGreen,
                                      size: 32,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        business.name,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (business.isVerified)
                                      const Icon(
                                        Icons.verified_rounded,
                                        color: AppTheme.primaryGreen,
                                        size: 20,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    RatingBarIndicator(
                                      rating: business.ratingAverage,
                                      itemBuilder: (_, __) => const Icon(
                                        Icons.star_rounded,
                                        color: AppTheme.primaryYellow,
                                      ),
                                      itemCount: 5,
                                      itemSize: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${business.ratingAverage.toStringAsFixed(1)} (${business.ratingCount})',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined,
                                        size: 13,
                                        color: AppTheme.textSecondary),
                                    const SizedBox(width: 3),
                                    Text(
                                      business.city,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 20),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _startChat(business),
                              icon: const Icon(Icons.chat_bubble_outline,
                                  size: 18),
                              label: const Text('Message'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (business.phone != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final uri =
                                      Uri(scheme: 'tel', path: business.phone);
                                  if (await canLaunchUrl(uri)) launchUrl(uri);
                                },
                                icon: const Icon(Icons.call_outlined, size: 18),
                                label: const Text('Call'),
                              ),
                            ),
                          if (business.telegramLink != null) ...[
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () async {
                                final uri = Uri.parse(business.telegramLink!);
                                if (await canLaunchUrl(uri)) launchUrl(uri);
                              },
                              child: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFF2AABEE).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFF2AABEE)
                                        .withOpacity(0.3),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.telegram,
                                  color: Color(0xFF2AABEE),
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () =>
                                context.push('/business-qr/${business.id}'),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.qr_code_2_rounded,
                                color: AppTheme.textPrimary,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 100.ms),

                      const SizedBox(height: 24),

                      // Description
                      const Text(
                        'About',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        business.description,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                          height: 1.6,
                        ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 20),

                      // Info row
                      if (business.address != null ||
                          business.workingHours != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              if (business.address != null)
                                _InfoRow(
                                  icon: Icons.location_on_outlined,
                                  label: 'Address',
                                  value: business.address!,
                                ),
                              if (business.workingHours != null) ...[
                                const Divider(height: 16),
                                _InfoRow(
                                  icon: Icons.access_time_outlined,
                                  label: 'Hours',
                                  value: business.workingHours!,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Gallery
                      if (business.galleryUrls.isNotEmpty) ...[
                        const Text(
                          'Gallery',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: business.galleryUrls.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, i) => ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: business.galleryUrls[i],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Reviews section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Reviews',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          if (currentUserId != null &&
                              currentUserId != business.ownerId)
                            TextButton.icon(
                              onPressed: () => context.push(
                                '/write-review/${business.id}',
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Write Review'),
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      reviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return const Center(
                              child: Column(
                                children: [
                                  SizedBox(height: 20),
                                  Text('📝', style: TextStyle(fontSize: 40)),
                                  SizedBox(height: 8),
                                  Text(
                                    'No reviews yet.\nBe the first to review!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                ],
                              ),
                            );
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: reviews.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, i) => _ReviewCard(
                              review: reviews[i],
                              isOwner: currentUserId == business.ownerId,
                              isAuthor: currentUserId == reviews[i].userId,
                            ),
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Text('Error: $e'),
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends ConsumerWidget {
  final ReviewModel review;
  final bool isOwner;
  final bool isAuthor;

  const _ReviewCard({
    required this.review,
    required this.isOwner,
    required this.isAuthor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primaryGreen,
                backgroundImage: review.userPhotoUrl != null
                    ? CachedNetworkImageProvider(review.userPhotoUrl!)
                    : null,
                child: review.userPhotoUrl == null
                    ? Text(
                        review.userName.substring(0, 1).toUpperCase(),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    RatingBarIndicator(
                      rating: review.rating,
                      itemBuilder: (_, __) => const Icon(
                        Icons.star_rounded,
                        color: AppTheme.primaryYellow,
                      ),
                      itemCount: 5,
                      itemSize: 14,
                    ),
                  ],
                ),
              ),
              if (isAuthor)
                PopupMenuButton<String>(
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child:
                          Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                  onSelected: (v) async {
                    if (v == 'delete') {
                      await ref.read(reviewServiceProvider).deleteReview(
                            reviewId: review.id,
                            businessId: review.businessId,
                            rating: review.rating,
                          );
                    }
                  },
                  child: const Icon(Icons.more_vert,
                      size: 18, color: AppTheme.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          // Business reply
          if (review.businessReply != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.primaryGreen.withOpacity(0.2),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.store_rounded,
                    size: 14,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Business reply',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          review.businessReply!,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
