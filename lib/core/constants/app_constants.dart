class AppConstants {
  static const String appName = 'FitMind';
  static const String appTagline = 'Your AI Wardrobe Assistant';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String clothingCollection = 'clothing';
  static const String outfitsCollection = 'outfits';
  static const String historyCollection = 'history';
  static const String favoritesCollection = 'favorites';

  // Storage paths
  static const String avatarStoragePath = 'avatars';
  static const String clothingStoragePath = 'clothing';

  // Shared preferences keys
  static const String themeKey = 'app_theme';
  static const String onboardingKey = 'onboarding_complete';
  static const String weatherRegionKey = 'weather_region';

  // Outfit engine
  static const int maxOutfitSuggestions = 5;
  static const int historyAvoidanceDays = 7;
  static const double minimumOutfitScore = 0.4;

  // Image compression
  static const int imageQuality = 75;
  static const int maxImageWidth = 1024;
  static const int maxImageHeight = 1024;

  // Clothing categories
  static const List<String> clothingCategories = [
    'Tops',
    'T-Shirts',
    'Shirts',
    'Jackets',
    'Coats',
    'Trousers',
    'Shorts',
    'Shoes',
    'Accessories',
    'Dresses',
    'Activewear',
  ];

  // Style preferences
  static const List<String> stylePreferences = [
    'Casual',
    'Formal',
    'Smart Casual',
    'Athletic',
    'Streetwear',
    'Minimalist',
    'Bohemian',
    'Preppy',
  ];

  // Weather regions
  static const List<String> weatherRegions = [
    'Tropical',
    'Arid',
    'Temperate',
    'Continental',
    'Polar',
  ];

  // Seasons
  static const List<String> seasons = ['Hot', 'Warm', 'Cool', 'Cold', 'All'];
}
