import 'package:cloud_firestore/cloud_firestore.dart';

// ==================== USER MODEL ====================
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role; // user | business | admin
  final String? photoUrl;
  final String? fcmToken;
  final bool isActive;
  final DateTime createdAt;
  final List<String> savedBusinesses;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.photoUrl,
    this.fcmToken,
    this.isActive = true,
    required this.createdAt,
    this.savedBusinesses = const [],
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      role: data['role'] ?? 'user',
      photoUrl: data['photoUrl'],
      fcmToken: data['fcmToken'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      savedBusinesses: List<String>.from(data['savedBusinesses'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'photoUrl': photoUrl,
      'fcmToken': fcmToken,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'savedBusinesses': savedBusinesses,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? photoUrl,
    String? fcmToken,
    List<String>? savedBusinesses,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      isActive: isActive,
      createdAt: createdAt,
      savedBusinesses: savedBusinesses ?? this.savedBusinesses,
    );
  }
}

// ==================== BUSINESS MODEL ====================
class BusinessModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String category;
  final String city;
  final String? phone;
  final String? telegramLink;
  final String? website;
  final String? email;
  final String? logoUrl;
  final String? coverUrl;
  final List<String> galleryUrls;
  final double ratingAverage;
  final int ratingCount;
  final bool isApproved;
  final bool isFeatured;
  final bool isVerified;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? workingHours;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BusinessModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.category,
    required this.city,
    this.phone,
    this.telegramLink,
    this.website,
    this.email,
    this.logoUrl,
    this.coverUrl,
    this.galleryUrls = const [],
    this.ratingAverage = 0.0,
    this.ratingCount = 0,
    this.isApproved = false,
    this.isFeatured = false,
    this.isVerified = false,
    this.latitude,
    this.longitude,
    this.address,
    this.workingHours,
    required this.createdAt,
    this.updatedAt,
  });

  factory BusinessModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BusinessModel(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      city: data['city'] ?? '',
      phone: data['phone'],
      telegramLink: data['telegramLink'],
      website: data['website'],
      email: data['email'],
      logoUrl: data['logoUrl'],
      coverUrl: data['coverUrl'],
      galleryUrls: List<String>.from(data['galleryUrls'] ?? []),
      ratingAverage: (data['ratingAverage'] as num?)?.toDouble() ?? 0.0,
      ratingCount: data['ratingCount'] ?? 0,
      isApproved: data['isApproved'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      isVerified: data['isVerified'] ?? false,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      address: data['address'],
      workingHours: data['workingHours'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'category': category,
      'city': city,
      'phone': phone,
      'telegramLink': telegramLink,
      'website': website,
      'email': email,
      'logoUrl': logoUrl,
      'coverUrl': coverUrl,
      'galleryUrls': galleryUrls,
      'ratingAverage': ratingAverage,
      'ratingCount': ratingCount,
      'isApproved': isApproved,
      'isFeatured': isFeatured,
      'isVerified': isVerified,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'workingHours': workingHours,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  BusinessModel copyWith({
    String? name,
    String? description,
    String? category,
    String? city,
    String? phone,
    String? telegramLink,
    String? website,
    String? email,
    String? logoUrl,
    String? coverUrl,
    List<String>? galleryUrls,
    double? ratingAverage,
    int? ratingCount,
    bool? isApproved,
    bool? isFeatured,
    bool? isVerified,
    double? latitude,
    double? longitude,
    String? address,
    String? workingHours,
  }) {
    return BusinessModel(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      telegramLink: telegramLink ?? this.telegramLink,
      website: website ?? this.website,
      email: email ?? this.email,
      logoUrl: logoUrl ?? this.logoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      galleryUrls: galleryUrls ?? this.galleryUrls,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      ratingCount: ratingCount ?? this.ratingCount,
      isApproved: isApproved ?? this.isApproved,
      isFeatured: isFeatured ?? this.isFeatured,
      isVerified: isVerified ?? this.isVerified,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      workingHours: workingHours ?? this.workingHours,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

// ==================== REVIEW MODEL ====================
class ReviewModel {
  final String id;
  final String businessId;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? businessReply;

  const ReviewModel({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.updatedAt,
    this.businessReply,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      id: doc.id,
      businessId: data['businessId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      userPhotoUrl: data['userPhotoUrl'],
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      businessReply: data['businessReply'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'businessId': businessId,
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'businessReply': businessReply,
    };
  }
}

// ==================== CHAT MODEL ====================
class ChatModel {
  final String id;
  final String userId;
  final String businessId;
  final String userName;
  final String businessName;
  final String? userPhotoUrl;
  final String? businessLogoUrl;
  final String lastMessage;
  final bool lastMessageIsImage;
  final String lastSenderId;
  final int unreadCount;
  final DateTime updatedAt;

  const ChatModel({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.userName,
    required this.businessName,
    this.userPhotoUrl,
    this.businessLogoUrl,
    required this.lastMessage,
    this.lastMessageIsImage = false,
    required this.lastSenderId,
    this.unreadCount = 0,
    required this.updatedAt,
  });

  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      businessId: data['businessId'] ?? '',
      userName: data['userName'] ?? '',
      businessName: data['businessName'] ?? '',
      userPhotoUrl: data['userPhotoUrl'],
      businessLogoUrl: data['businessLogoUrl'],
      lastMessage: data['lastMessage'] ?? '',
      lastMessageIsImage: data['lastMessageIsImage'] ?? false,
      lastSenderId: data['lastSenderId'] ?? '',
      unreadCount: data['unreadCount'] ?? 0,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'businessId': businessId,
      'userName': userName,
      'businessName': businessName,
      'userPhotoUrl': userPhotoUrl,
      'businessLogoUrl': businessLogoUrl,
      'lastMessage': lastMessage,
      'lastMessageIsImage': lastMessageIsImage,
      'lastSenderId': lastSenderId,
      'unreadCount': unreadCount,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

// ==================== MESSAGE MODEL ====================
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String? text;
  final String? imageUrl;
  final bool isSeen;
  final DateTime timestamp;
  final MessageType type;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.text,
    this.imageUrl,
    this.isSeen = false,
    required this.timestamp,
    this.type = MessageType.text,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      text: data['text'],
      imageUrl: data['imageUrl'],
      isSeen: data['isSeen'] ?? false,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      type: MessageType.values.firstWhere(
        (e) => e.name == (data['type'] ?? 'text'),
        orElse: () => MessageType.text,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'text': text,
      'imageUrl': imageUrl,
      'isSeen': isSeen,
      'timestamp': Timestamp.fromDate(timestamp),
      'type': type.name,
    };
  }
}

enum MessageType { text, image }

// ==================== NOTIFICATION MODEL ====================
class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final String? referenceId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.referenceId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == (data['type'] ?? 'general'),
        orElse: () => NotificationType.general,
      ),
      referenceId: data['referenceId'],
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.name,
      'referenceId': referenceId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

enum NotificationType {
  message,
  review,
  businessApproved,
  businessRejected,
  general,
}
