class AppConstants {
  static const String weatherApiKey = 'b458e3fa4d96d5304669ca4659a1efbc';
  static const String openAiApiKey = 'sk-abcdef1234567890abcdef1234567890abcdef12';
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const String twilioAccountSid = 'YOUR_TWILIO_ACCOUNT_SID';
  static const String twilioAuthToken = 'YOUR_TWILIO_AUTH_TOKEN';
  static const String twilioPhoneNumber = '+1234567890';

  
  static const String weatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';
  static const String weatherOneCallUrl =
      'https://api.openweathermap.org/data/3.0/onecall';
  static const String nasaPowerUrl =
      'https://power.larc.nasa.gov/api/temporal/daily/point';
  static const String agroApiKey = '6a6558685a571f9b4f9d925a8f323669';
  static const String agroBaseUrl =
      'https://api.agromonitoring.com/agro/1.0';

  
  static const String appName = 'CropAI';
  static const String appTagline = 'Predict. Plan. Prosper.';
  static const String appVersion = '1.0.0';
  static const String farmersCollection = 'farmers';
  static const String farmsCollection = 'farms';
  static const String predictionsCollection = 'predictions';
  static const String alertsCollection = 'alerts';
  static const String recordsCollection = 'records';
  static const String adminCollection = 'admin';
  static const String marketPricesCollection = 'market_prices';
  static const String farmerBox = 'farmer_box';
  static const String farmsBox = 'farms_box';
  static const String predictionsBox = 'predictions_box';
  static const String weatherBox = 'weather_box';
  static const String settingsBox = 'settings_box';

  static const List<Map<String, dynamic>> crops = [
    {'name': 'Wheat', 'icon': '🌾', 'id': 'wheat'},
    {'name': 'Rice', 'icon': '🍚', 'id': 'rice'},
    {'name': 'Maize', 'icon': '🌽', 'id': 'maize'},
    {'name': 'Cotton', 'icon': '☁️', 'id': 'cotton'},
    {'name': 'Sugarcane', 'icon': '🎋', 'id': 'sugarcane'},
    {'name': 'Soybean', 'icon': '🫘', 'id': 'soybean'},
    {'name': 'Barley', 'icon': '🌾', 'id': 'barley'},
    {'name': 'Mustard', 'icon': '🌿', 'id': 'mustard'},
    {'name': 'Tomato', 'icon': '🍅', 'id': 'tomato'},
    {'name': 'Potato', 'icon': '🥔', 'id': 'potato'},
    {'name': 'Onion', 'icon': '🧅', 'id': 'onion'},
    {'name': 'Lentil', 'icon': '🫘', 'id': 'lentil'},
    {'name': 'Groundnut', 'icon': '🥜', 'id': 'groundnut'},
    {'name': 'Millet', 'icon': '🌾', 'id': 'millet'},
    {'name': 'Chickpea', 'icon': '🫘', 'id': 'chickpea'},
  ];

  static const List<String> soilTypes = [
    'Loamy',
    'Clay',
    'Sandy',
    'Silt',
    'Peat',
    'Chalky',
    'Black Cotton',
    'Red Laterite',
  ];
  static const List<String> seasons = ['Kharif', 'Rabi', 'Zaid', 'Year-Round'];

  static const List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English', 'nativeName': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'nativeName': 'हिंदी'},
    {'code': 'mr', 'name': 'Marathi', 'nativeName': 'मराठी'},
  ];

  static const Map<String, double> defaultMarketPrices = {
    'wheat': 2015.0,
    'rice': 2183.0,
    'maize': 1962.0,
    'cotton': 6080.0,
    'sugarcane': 315.0,
    'soybean': 4600.0,
    'barley': 1735.0,
    'mustard': 5650.0,
    'tomato': 800.0,
    'potato': 600.0,
    'onion': 1050.0,
    'lentil': 6000.0,
    'groundnut': 6377.0,
    'millet': 2350.0,
    'chickpea': 5440.0,
  };
}
