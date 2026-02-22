import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../services/business_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/models.dart';
import '../../../home/presentation/widgets/business_card.dart';

final favoritesProvider = FutureProvider<List<BusinessModel>>((ref) async {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) return [];

  final user = await ref.read(authServiceProvider).getUserData(userId);
  if (user == null || user.savedBusinesses.isEmpty) return [];

  return ref
      .read(businessServiceProvider)
      .getSavedBusinesses(user.savedBusinesses);
});

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Businesses'),
      ),
      body: favoritesAsync.when(
        data: (businesses) {
          if (businesses.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('❤️', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text(
                    'No Saved Businesses',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Save businesses you love\nfor quick access',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(favoritesProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: businesses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => BusinessCard(
                business: businesses[i],
                onTap: () => context.push('/business/${businesses[i].id}'),
              ).animate().fadeIn(delay: (i * 60).ms),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
