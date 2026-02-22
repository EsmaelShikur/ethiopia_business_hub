import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import '../models/models.dart';
import '../core/constants/app_constants.dart';

final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

final userChatsProvider =
    StreamProvider.family<List<ChatModel>, String>((ref, userId) {
  return ref.watch(chatServiceProvider).getUserChats(userId);
});

final chatMessagesProvider =
    StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  return ref.watch(chatServiceProvider).getChatMessages(chatId);
});

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get or create chat
  Future<String> getOrCreateChat({
    required String userId,
    required String businessId,
    required String userName,
    required String businessName,
    String? userPhotoUrl,
    String? businessLogoUrl,
  }) async {
    // Check if chat already exists
    final existing = await _firestore
        .collection(AppConstants.chatsCollection)
        .where('userId', isEqualTo: userId)
        .where('businessId', isEqualTo: businessId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      return existing.docs.first.id;
    }

    // Create new chat
    final ref = _firestore.collection(AppConstants.chatsCollection).doc();
    final chat = ChatModel(
      id: ref.id,
      userId: userId,
      businessId: businessId,
      userName: userName,
      businessName: businessName,
      userPhotoUrl: userPhotoUrl,
      businessLogoUrl: businessLogoUrl,
      lastMessage: '',
      lastSenderId: userId,
      updatedAt: DateTime.now(),
    );

    await ref.set(chat.toFirestore());
    return ref.id;
  }

  // Get user's chats (both as user and business owner)
  Stream<List<ChatModel>> getUserChats(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ChatModel.fromFirestore(doc)).toList());
  }

  // Get business chats (for business owners)
  Stream<List<ChatModel>> getBusinessChats(String businessId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('businessId', isEqualTo: businessId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ChatModel.fromFirestore(doc)).toList());
  }

  // Get chat messages (real-time)
  Stream<List<MessageModel>> getChatMessages(String chatId) {
    return _firestore
        .collection(AppConstants.messagesCollection)
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  // Send text message
  Future<void> sendTextMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    await _sendMessage(
      chatId: chatId,
      senderId: senderId,
      text: text,
      type: MessageType.text,
    );
  }

  // Send image message
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required File imageFile,
  }) async {
    final ref = _storage.ref().child(
        '${AppConstants.chatImagesPath}/$chatId/${DateTime.now().millisecondsSinceEpoch}');
    final task = await ref.putFile(imageFile);
    final imageUrl = await task.ref.getDownloadURL();

    await _sendMessage(
      chatId: chatId,
      senderId: senderId,
      imageUrl: imageUrl,
      type: MessageType.image,
    );
  }

  Future<void> _sendMessage({
    required String chatId,
    required String senderId,
    String? text,
    String? imageUrl,
    required MessageType type,
  }) async {
    final batch = _firestore.batch();

    // Add message
    final msgRef = _firestore.collection(AppConstants.messagesCollection).doc();
    final message = MessageModel(
      id: msgRef.id,
      chatId: chatId,
      senderId: senderId,
      text: text,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
      type: type,
    );
    batch.set(msgRef, message.toFirestore());

    // Update chat
    final chatRef =
        _firestore.collection(AppConstants.chatsCollection).doc(chatId);
    batch.update(chatRef, {
      'lastMessage': text ?? '📷 Image',
      'lastMessageIsImage': type == MessageType.image,
      'lastSenderId': senderId,
      'updatedAt': Timestamp.now(),
    });

    await batch.commit();
  }

  // Mark messages as seen
  Future<void> markMessagesAsSeen(String chatId, String currentUserId) async {
    final messages = await _firestore
        .collection(AppConstants.messagesCollection)
        .where('chatId', isEqualTo: chatId)
        .where('isSeen', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in messages.docs) {
      final data = doc.data();
      if (data['senderId'] != currentUserId) {
        batch.update(doc.reference, {'isSeen': true});
      }
    }
    await batch.commit();

    // Reset unread count
    await _firestore
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .update({'unreadCount': 0});
  }

  // Get total unread count for user
  Stream<int> getTotalUnreadCount(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['lastSenderId'] != userId) {
          total += (data['unreadCount'] as int?) ?? 0;
        }
      }
      return total;
    });
  }
}
