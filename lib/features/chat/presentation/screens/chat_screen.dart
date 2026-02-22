// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/theme/app_theme.dart';
import '../../../../services/chat_service.dart';
import '../../../../models/models.dart';

class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final chatsAsync = ref.watch(userChatsProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: chatsAsync.when(
        data: (chats) {
          if (chats.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('💬', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text(
                    'No Messages Yet',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Message businesses to start\nchatting with them',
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

          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final chat = chats[i];
              final isUser = chat.userId == userId;
              final otherName = isUser ? chat.businessName : chat.userName;
              final otherPhoto =
                  isUser ? chat.businessLogoUrl : chat.userPhotoUrl;
              final hasUnread =
                  chat.lastSenderId != userId && chat.unreadCount > 0;

              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: AppTheme.primaryGreen,
                  backgroundImage: otherPhoto != null
                      ? CachedNetworkImageProvider(otherPhoto)
                      : null,
                  child: otherPhoto == null
                      ? Text(
                          otherName.isNotEmpty
                              ? otherName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        otherName,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight:
                              hasUnread ? FontWeight.w700 : FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      timeago.format(chat.updatedAt, allowFromNow: true),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: hasUnread
                            ? AppTheme.primaryGreen
                            : AppTheme.textSecondary,
                        fontWeight:
                            hasUnread ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                subtitle: Row(
                  children: [
                    if (chat.lastSenderId == userId)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.done_all_rounded,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        chat.lastMessageIsImage ? '📷 Photo' : chat.lastMessage,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: hasUnread
                              ? AppTheme.textPrimary
                              : AppTheme.textSecondary,
                          fontWeight:
                              hasUnread ? FontWeight.w500 : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasUnread)
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          chat.unreadCount > 9 ? '9+' : '${chat.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                onTap: () => context.push('/chat/${chat.id}', extra: {
                  'name': otherName,
                  'photo': otherPhoto,
                }),
              ).animate().fadeIn(delay: (i * 50).ms);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
