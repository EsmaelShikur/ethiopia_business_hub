# 🇪🇹 Ethiopia Business Hub

A modern, full-featured business directory & marketplace mobile app for Ethiopia, built with Flutter + Firebase.

---

## 📱 Features

### User Roles
| Role | Capabilities |
|------|-------------|
| **Customer** | Search, browse, save, message, review |
| **Business Owner** | Create/edit profiles, receive messages, respond to reviews |
| **Admin** | Approve businesses, manage users, broadcast notifications |

### Core Features
- 🔐 Firebase Authentication (email/password)
- 🏠 Home feed with featured, top-rated & recent businesses
- 🔎 Advanced search with filters (category, city, rating, sort)
- 🏢 Full business detail pages with gallery
- 💬 Real-time 1-on-1 chat with image support & seen status
- ⭐ Reviews with ratings, comments & business replies
- ❤️ Favorites / saved businesses
- 📲 Push notifications (FCM)
- 🌙 Dark mode support
- 📱 QR code for business profile sharing
- 🔔 In-app notification center

---

## 🚀 Setup Instructions

### 1. Prerequisites
```bash
# Flutter SDK
flutter --version  # Needs 3.x+

# Firebase CLI
npm install -g firebase-tools
firebase login

# FlutterFire CLI  
dart pub global activate flutterfire_cli
```

### 2. Clone & Install Dependencies
```bash
git clone <your-repo>
cd ethiopia_business_hub
flutter pub get
```

### 3. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create new project: `ethiopia-business-hub`
3. Enable these services:
   - **Authentication** → Email/Password
   - **Cloud Firestore** → Create database (production mode)
   - **Firebase Storage** → Start in production mode
   - **Cloud Messaging** → Auto-enabled

### 4. Connect Firebase to Flutter
```bash
flutterfire configure --project=your-project-id
```
This auto-generates `lib/firebase_options.dart`.

### 5. Add Google Maps (Optional)
```bash
# Get API key from Google Cloud Console
# Add to AndroidManifest.xml:
```
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"/>
```

### 6. Deploy Firestore Rules
```bash
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

### 7. Deploy Cloud Functions
```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```

### 8. Add fonts
Download and add to `assets/fonts/`:
- [Poppins](https://fonts.google.com/specimen/Poppins) (Regular, Medium, SemiBold, Bold)
- [Nyala](https://fonts.google.com/) (for Amharic support)

### 9. Run the App
```bash
flutter run
```

---

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/       # AppConstants (colors, collections, etc.)
│   ├── router/          # GoRouter configuration
│   ├── theme/           # Material 3 theme (light + dark)
│   └── utils/           # Helpers, validators
│
├── features/
│   ├── auth/            # Splash, Onboarding, Login, Register, Forgot Password
│   ├── home/            # Home, Search screens
│   ├── business/        # Detail, Create, Edit, QR screens
│   ├── chat/            # Chat list + Chat detail (real-time)
│   ├── review/          # Write/edit reviews
│   ├── favorites/       # Saved businesses
│   ├── profile/         # Profile + Edit profile
│   └── notifications/   # Notification center
│
├── models/
│   └── models.dart      # All Firestore data models
│
├── services/
│   ├── auth_service.dart
│   ├── business_service.dart
│   ├── review_service.dart
│   ├── chat_service.dart
│   └── notification_service.dart
│
└── main.dart

functions/
└── index.js             # Cloud Functions (push notifications)

firestore.rules           # Firestore security rules
storage.rules             # Firebase Storage security rules
```

---

## 🔥 Firestore Data Structure

```
/users/{userId}
  name, email, role, photoUrl, fcmToken, savedBusinesses[]

/businesses/{businessId}
  ownerId, name, description, category, city, phone
  telegramLink, logoUrl, coverUrl, galleryUrls[]
  ratingAverage, ratingCount, isApproved, isFeatured, isVerified

/reviews/{reviewId}
  businessId, userId, userName, rating, comment, businessReply

/chats/{chatId}
  userId, businessId, lastMessage, unreadCount, updatedAt

/messages/{messageId}
  chatId, senderId, text, imageUrl, type, isSeen, timestamp

/notifications/{notificationId}
  userId, title, body, type, referenceId, isRead, createdAt
```

---

## 🎨 Design System

### Colors (Ethiopian-Inspired)
| Color | Hex | Usage |
|-------|-----|-------|
| Primary Green | `#1B7A3E` | Primary actions, CTAs |
| Gold | `#D4A017` | Accent, featured badges |
| Red | `#CC2936` | Alerts, Ethiopian flag |
| Yellow | `#F5C518` | Star ratings |

### Typography
- **Poppins** — Primary UI font (clean, modern)
- **Nyala** — Amharic/Ethiopian script support

### Radius
- Cards: `16px`
- Buttons: `14px`
- Chips: `8-20px`

---

## 📲 Admin Dashboard

To make a user admin, update their Firestore document:
```javascript
// In Firebase Console or using admin SDK
db.collection('users').doc('userId').update({ role: 'admin' })
```

Admin capabilities:
- Approve / reject pending businesses
- Ban users
- Send broadcast push notifications (via Cloud Function)
- View reported content

---

## 🔔 Push Notifications

Cloud Functions trigger notifications for:
| Event | Recipient |
|-------|-----------|
| New message | Conversation partner |
| New review | Business owner |
| Business approved | Business owner |
| Business rejected | Business owner |
| Broadcast | All users (admin only) |

---

## 🚀 MVP Checklist

- [x] Firebase Auth (register/login/logout)
- [x] Business listing & detail
- [x] Create/edit business profiles
- [x] Admin approval system
- [x] Real-time chat with images
- [x] Star ratings & reviews
- [x] Save/favorites
- [x] Push notifications
- [x] Dark mode
- [x] QR code sharing
- [x] Search with filters

---

## 📦 Deployment

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

---

## 🛠 Tech Stack

| Technology | Purpose |
|-----------|---------|
| Flutter 3.x | Cross-platform mobile UI |
| Firebase Auth | Authentication |
| Cloud Firestore | Realtime database |
| Firebase Storage | Image hosting |
| Firebase Messaging | Push notifications |
| Cloud Functions | Server-side logic |
| Riverpod | State management |
| GoRouter | Navigation |
| Flutter Animate | Animations |

---

## 🤝 Contributing

Pull requests welcome! For major changes, open an issue first.

---

## 📄 License

MIT License — Ethiopia Business Hub
