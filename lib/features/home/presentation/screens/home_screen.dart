// ignore_for_file: unused_import, unused_local_variable, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../services/business_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/models.dart';
import '../widgets/business_card.dart';
import '../widgets/featured_business_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/section_header.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            titleSpacing: 24,
            title: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    currentUser.when(
                      data: (u) => Text(
                        'Hello, ${u?.name.split(' ').first ?? 'User'} 👋',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const Text(
                      'Ethiopia Business Hub',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Notification bell
                GestureDetector(
                  onTap: () => context.push(AppRoutes.notifications),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Avatar
                currentUser.when(
                  data: (u) => GestureDetector(
                    onTap: () => context.push(AppRoutes.profile),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: AppTheme.primaryGreen,
                      backgroundImage: u?.photoUrl != null
                          ? CachedNetworkImageProvider(u!.photoUrl!)
                          : null,
                      child: u?.photoUrl == null
                          ? Text(
                              (u?.name ?? 'U').substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),
                  ),
                  loading: () => const CircleAvatar(radius: 20),
                  error: (_, __) => const CircleAvatar(radius: 20),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: GestureDetector(
                    onTap: () => context.push(AppRoutes.search),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.search,
                              color: AppTheme.primaryGreen, size: 22),
                          const SizedBox(width: 12),
                          const Text(
                            'Search businesses, services...',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '🔍',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),

                const SizedBox(height: 28),

                // Categories
                const SectionHeader(
                  title: 'Categories',
                  showAll: false,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: AppConstants.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final cat = AppConstants.categories[index];
                      return CategoryChip(
                        emoji: cat['icon']!,
                        label: cat['name']!,
                        onTap: () => context.push(
                          AppRoutes.search,
                          extra: {'category': cat['id']},
                        ),
                      );
                    },
                  ),
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 28),

                // Featured Businesses
                SectionHeader(
                  title: 'Featured',
                  onSeeAll: () => context.push(AppRoutes.search),
                ),
                const SizedBox(height: 12),
                _FeaturedSection(),

                const SizedBox(height: 28),

                // Top Rated
                SectionHeader(
                  title: 'Top Rated ⭐',
                  onSeeAll: () => context.push(
                    AppRoutes.search,
                    extra: {'sortBy': 'ratingAverage'},
                  ),
                ),
                const SizedBox(height: 12),
                _TopRatedSection(),

                const SizedBox(height: 28),

                // Recently Added
                SectionHeader(
                  title: 'Recently Added 🆕',
                  onSeeAll: () => context.push(AppRoutes.search),
                ),
                const SizedBox(height: 12),
                _RecentSection(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businesses = ref.watch(featuredBusinessesProvider);

    return businesses.when(
      data: (list) {
        if (list.isEmpty) {
          return const SizedBox(
            height: 180,
            child: Center(
              child: Text(
                'No featured businesses yet',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          );
        }
        return SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) => FeaturedBusinessCard(
              business: list[i],
              onTap: () => context.push(
                '/business/${list[i].id}',
              ),
            ).animate().fadeIn(delay: (i * 100).ms),
          ),
        );
      },
      loading: () => SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (context, i) =>
              const _ShimmerCard(width: 220, height: 200),
        ),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Error: $e'),
      ),
    );
  }
}

class _TopRatedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businesses = ref.watch(topRatedBusinessesProvider);

    return businesses.when(
      data: (list) => ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: list.take(5).length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => BusinessCard(
          business: list[i],
          onTap: () => context.push('/business/${list[i].id}'),
        ).animate().fadeIn(delay: (i * 80).ms),
      ),
      loading: () => ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) =>
            const _ShimmerCard(width: double.infinity, height: 90),
      ),
      error: (e, _) => const SizedBox.shrink(),
    );
  }
}

class _RecentSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businesses = ref.watch(recentBusinessesProvider);

    return businesses.when(
      data: (list) => ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: list.take(5).length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => BusinessCard(
          business: list[i],
          onTap: () => context.push('/business/${list[i].id}'),
        ).animate().fadeIn(delay: (i * 80).ms),
      ),
      loading: () => ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) =>
            const _ShimmerCard(width: double.infinity, height: 90),
      ),
      error: (e, _) => const SizedBox.shrink(),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final double width;
  final double height;

  const _ShimmerCard({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 1200.ms, color: Colors.white54);
  }
}
