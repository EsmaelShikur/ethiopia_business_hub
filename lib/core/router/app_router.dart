import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/home/presentation/screens/main_screen.dart';
import '../../features/business/presentation/screens/business_detail_screen.dart';
import '../../features/business/presentation/screens/create_business_screen.dart';
import '../../features/business/presentation/screens/edit_business_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/review/presentation/screens/write_review_screen.dart';
import '../../features/home/presentation/screens/search_screen.dart';
import '../../features/business/presentation/screens/business_qr_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';

// Route names
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String search = '/search';
  static const String businessDetail = '/business/:id';
  static const String createBusiness = '/create-business';
  static const String editBusiness = '/edit-business/:id';
  static const String chats = '/chats';
  static const String chatDetail = '/chat/:id';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String writeReview = '/write-review/:businessId';
  static const String businessQr = '/business-qr/:id';
  static const String notifications = '/notifications';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final isOnAuth = state.fullPath == AppRoutes.login ||
          state.fullPath == AppRoutes.register ||
          state.fullPath == AppRoutes.onboarding ||
          state.fullPath == AppRoutes.splash;

      if (user == null && !isOnAuth) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return SearchScreen(
            initialQuery: extra?['query'] as String?,
            initialCategory: extra?['category'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.businessDetail,
        builder: (context, state) =>
            BusinessDetailScreen(businessId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.createBusiness,
        builder: (context, state) => const CreateBusinessScreen(),
      ),
      GoRoute(
        path: AppRoutes.editBusiness,
        builder: (context, state) =>
            EditBusinessScreen(businessId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.chats,
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.chatDetail,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ChatDetailScreen(
            chatId: state.pathParameters['id']!,
            otherUserName: extra?['name'] as String? ?? '',
            otherUserPhoto: extra?['photo'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.writeReview,
        builder: (context, state) =>
            WriteReviewScreen(businessId: state.pathParameters['businessId']!),
      ),
      GoRoute(
        path: AppRoutes.businessQr,
        builder: (context, state) =>
            BusinessQrScreen(businessId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found: ${state.error}'))),
  );
});
