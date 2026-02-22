class AppConstants {
  // App Info
  static const String appName = 'Ethiopia Business Hub';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String businessesCollection = 'businesses';
  static const String reviewsCollection = 'reviews';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';
  static const String reportsCollection = 'reports';

  // Firebase Storage Paths
  static const String businessLogosPath = 'businesses/logos';
  static const String businessCoversPath = 'businesses/covers';
  static const String businessGalleryPath = 'businesses/gallery';
  static const String userAvatarsPath = 'users/avatars';
  static const String chatImagesPath = 'chat/images';

  // User Roles
  static const String roleUser = 'user';
  static const String roleBusiness = 'business';
  static const String roleAdmin = 'admin';

  // Business Categories
  static const List<Map<String, String>> categories = [
    {'id': 'restaurants', 'name': 'Restaurants', 'icon': '🍽️'},
    {'id': 'electronics', 'name': 'Electronics', 'icon': '📱'},
    {'id': 'clothing', 'name': 'Clothing', 'icon': '👗'},
    {'id': 'services', 'name': 'Services', 'icon': '🔧'},
    {'id': 'real_estate', 'name': 'Real Estate', 'icon': '🏠'},
    {'id': 'health', 'name': 'Health', 'icon': '🏥'},
    {'id': 'education', 'name': 'Education', 'icon': '📚'},
    {'id': 'beauty', 'name': 'Beauty', 'icon': '💄'},
    {'id': 'transport', 'name': 'Transport', 'icon': '🚗'},
    {'id': 'hotel', 'name': 'Hotels', 'icon': '🏨'},
    {'id': 'finance', 'name': 'Finance', 'icon': '💰'},
    {'id': 'agriculture', 'name': 'Agriculture', 'icon': '🌾'},
  ];

  // Ethiopian Cities
  static const List<String> cities = [
    'Addis Ababa',
    'Dire Dawa',
    'Bahir Dar',
    'Mekelle',
    'Gondar',
    'Adama',
    'Hawassa',
    'Jimma',
    'Dessie',
    'Jijiga',
    'Shashamane',
    'Bishoftu',
    'Sodo',
    'Arba Minch',
    'Hosaena',
    'Harar',
    'Dilla',
    'Nekemte',
  ];

  // Pagination
  static const int pageSize = 20;
  static const int featuredCount = 5;
  static const int recentCount = 10;
  static const int topRatedCount = 10;

  // Validation
  static const int minPasswordLength = 6;
  static const int maxDescriptionLength = 500;
  static const int maxBusinessNameLength = 100;

  // Cache keys
  static const String cacheKeyHomeBusinesses = 'home_businesses';
  static const String cacheKeyCategories = 'categories';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
