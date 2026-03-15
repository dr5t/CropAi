import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  void _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('app_language') ??
        prefs.getString('language_code') ??
        'en';
    _locale = Locale(langCode);
    notifyListeners();
  }

  void setLocale(Locale locale) async {
    if (!['en', 'hi', 'mr'].contains(locale.languageCode)) return;
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', locale.languageCode);
    await prefs.setString('language_code', locale.languageCode);
    notifyListeners();
  }

  String get languageCode => _locale.languageCode;
}

// ── Comprehensive translation extension ──────────────────────────────────────
extension AppTranslation on String {
  static const Map<String, Map<String, String>> _t = {
    // ── English ──────────────────────────────────────────────────────────────
    'en': {
      // Greetings
      'Good Morning, 🌅': 'Good Morning, 🌅',
      'Good Afternoon, ☀️': 'Good Afternoon, ☀️',
      'Good Evening, 🌙': 'Good Evening, 🌙',
      // Home
      'Quick Actions': 'Quick Actions',
      'My Farms': 'My Farms',
      'Recent Alerts': 'Recent Alerts',
      'Latest Prediction': 'Latest Prediction',
      'View All': 'View All',
      'See All': 'See All',
      'Add Farm': 'Add Farm',
      'Predict Yield': 'Predict Yield',
      'Crop Health': 'Crop Health',
      'Weather': 'Weather',
      'Reports': 'Reports',
      'Satellite': 'Satellite',
      'Working Offline. Showing cached data.': 'Working Offline. Showing cached data.',
      // Profile
      'Profile & Settings': 'Profile & Settings',
      'Language': 'Language',
      'Notifications & Offline': 'Notifications & Offline',
      'Push Notifications': 'Push Notifications',
      'SMS Alerts': 'SMS Alerts',
      'Offline Mode': 'Offline Mode',
      'Privacy Policy': 'Privacy Policy',
      'Help & Support': 'Help & Support',
      'Sign Out': 'Sign Out',
      'Edit Profile': 'Edit Profile',
      'Save Changes': 'Save Changes',
      'Full Name': 'Full Name',
      'Mobile Number': 'Mobile Number',
      'Email Address': 'Email Address',
      'New Password': 'New Password',
      'Confirm Password': 'Confirm Password',
      'My Predictions': 'Predictions',
      'Seasons': 'Seasons',
      // Alerts
      'Alerts & Warnings': 'Alerts & Warnings',
      'Mark All Read': 'Mark All Read',
      'All': 'All',
      'Pest': 'Pest',
      'Irrigation': 'Irrigation',
      'Market': 'Market',
      'High': 'High',
      'Medium': 'Medium',
      'Low': 'Low',
      // Soil / Forms
      'Soil Analysis': 'Soil Analysis',
      'pH Level': 'pH Level',
      'Nitrogen (N)': 'Nitrogen (N)',
      'Phosphorus (P)': 'Phosphorus (P)',
      'Potassium (K)': 'Potassium (K)',
      'Submit': 'Submit',
      'Get Recommendation': 'Get Recommendation',
      // Register
      'Create Account': 'Create Account',
      'Full Name *': 'Full Name *',
      'Phone Number *': 'Phone Number *',
      'Password *': 'Password *',
      'Confirm Password *': 'Confirm Password *',
      'Select State': 'Select State',
      'Select District': 'Select District',
      'Village / Town': 'Village / Town',
      'Register': 'Register',
      'Already have an account?': 'Already have an account?',
      'Sign In': 'Sign In',
      // Navigation
      'Home': 'Home',
      'Farms': 'Farms',
      'Records': 'Records',
      'Profile': 'Profile',
    },

    // ── Hindi (हिंदी) ─────────────────────────────────────────────────────────
    'hi': {
      // Greetings
      'Good Morning, 🌅': 'शुभ प्रभात, 🌅',
      'Good Afternoon, ☀️': 'शुभ दोपहर, ☀️',
      'Good Evening, 🌙': 'शुभ संध्या, 🌙',
      // Home
      'Quick Actions': 'त्वरित क्रियाएं',
      'My Farms': 'मेरे खेत',
      'Recent Alerts': 'हाल के अलर्ट',
      'Latest Prediction': 'नवीनतम भविष्यवाणी',
      'View All': 'सब देखें',
      'See All': 'सब देखें',
      'Add Farm': 'खेत जोड़ें',
      'Predict Yield': 'उपज की भविष्यवाणी',
      'Crop Health': 'फसल स्वास्थ्य',
      'Weather': 'मौसम',
      'Reports': 'रिपोर्ट',
      'Satellite': 'उपग्रह',
      'Working Offline. Showing cached data.': 'ऑफलाइन काम कर रहा है। कैश डेटा दिखाया जा रहा है।',
      // Profile
      'Profile & Settings': 'प्रोफ़ाइल और सेटिंग',
      'Language': 'भाषा',
      'Notifications & Offline': 'सूचनाएं और ऑफलाइन',
      'Push Notifications': 'पुश सूचनाएं',
      'SMS Alerts': 'एसएमएस अलर्ट',
      'Offline Mode': 'ऑफलाइन मोड',
      'Privacy Policy': 'गोपनीयता नीति',
      'Help & Support': 'सहायता',
      'Sign Out': 'साइन आउट',
      'Edit Profile': 'प्रोफ़ाइल संपादित करें',
      'Save Changes': 'बदलाव सहेजें',
      'Full Name': 'पूरा नाम',
      'Mobile Number': 'मोबाइल नंबर',
      'Email Address': 'ईमेल पता',
      'New Password': 'नया पासवर्ड',
      'Confirm Password': 'पासवर्ड की पुष्टि करें',
      'My Predictions': 'भविष्यवाणियां',
      'Seasons': 'मौसम',
      // Alerts
      'Alerts & Warnings': 'अलर्ट और चेतावनियां',
      'Mark All Read': 'सभी पढ़े हुए चिह्नित करें',
      'All': 'सभी',
      'Pest': 'कीट',
      'Irrigation': 'सिंचाई',
      'Market': 'बाज़ार',
      'High': 'उच्च',
      'Medium': 'मध्यम',
      'Low': 'कम',
      // Soil / Forms
      'Soil Analysis': 'मृदा विश्लेषण',
      'pH Level': 'पीएच स्तर',
      'Nitrogen (N)': 'नाइट्रोजन (N)',
      'Phosphorus (P)': 'फास्फोरस (P)',
      'Potassium (K)': 'पोटेशियम (K)',
      'Submit': 'जमा करें',
      'Get Recommendation': 'सिफारिश पाएं',
      // Register
      'Create Account': 'खाता बनाएं',
      'Full Name *': 'पूरा नाम *',
      'Phone Number *': 'फोन नंबर *',
      'Password *': 'पासवर्ड *',
      'Confirm Password *': 'पासवर्ड की पुष्टि *',
      'Select State': 'राज्य चुनें',
      'Select District': 'जिला चुनें',
      'Village / Town': 'गांव / शहर',
      'Register': 'पंजीकरण',
      'Already have an account?': 'पहले से खाता है?',
      'Sign In': 'साइन इन',
      // Navigation
      'Home': 'होम',
      'Farms': 'खेत',
      'Records': 'रिकॉर्ड्स',
      'Profile': 'प्रोफ़ाइल',
    },

    // ── Marathi (मराठी) ───────────────────────────────────────────────────────
    'mr': {
      // Greetings
      'Good Morning, 🌅': 'शुभ प्रभात, 🌅',
      'Good Afternoon, ☀️': 'शुभ दुपार, ☀️',
      'Good Evening, 🌙': 'शुभ संध्याकाळ, 🌙',
      // Home
      'Quick Actions': 'जलद क्रिया',
      'My Farms': 'माझे शेत',
      'Recent Alerts': 'अलीकडील सूचना',
      'Latest Prediction': 'नवीनतम अंदाज',
      'View All': 'सर्व पहा',
      'See All': 'सर्व पहा',
      'Add Farm': 'शेत जोडा',
      'Predict Yield': 'उत्पादनाचा अंदाज',
      'Crop Health': 'पीक आरोग्य',
      'Weather': 'हवामान',
      'Reports': 'अहवाल',
      'Satellite': 'उपग्रह',
      'Working Offline. Showing cached data.': 'ऑफलाइन काम करत आहे. संग्रहित डेटा दाखवत आहे.',
      // Profile
      'Profile & Settings': 'प्रोफाइल आणि सेटिंग्ज',
      'Language': 'भाषा',
      'Notifications & Offline': 'सूचना आणि ऑफलाइन',
      'Push Notifications': 'पुश सूचना',
      'SMS Alerts': 'एसएमएस सूचना',
      'Offline Mode': 'ऑफलाइन मोड',
      'Privacy Policy': 'गोपनीयता धोरण',
      'Help & Support': 'मदत',
      'Sign Out': 'साइन आउट',
      'Edit Profile': 'प्रोफाइल संपादित करा',
      'Save Changes': 'बदल जतन करा',
      'Full Name': 'पूर्ण नाव',
      'Mobile Number': 'मोबाईल नंबर',
      'Email Address': 'ईमेल पत्ता',
      'New Password': 'नवीन पासवर्ड',
      'Confirm Password': 'पासवर्ड पुष्टी करा',
      'My Predictions': 'अंदाज',
      'Seasons': 'हंगाम',
      // Alerts
      'Alerts & Warnings': 'सूचना आणि इशारे',
      'Mark All Read': 'सर्व वाचले म्हणून चिन्हांकित करा',
      'All': 'सर्व',
      'Pest': 'कीड',
      'Irrigation': 'सिंचन',
      'Market': 'बाजार',
      'High': 'उच्च',
      'Medium': 'मध्यम',
      'Low': 'कमी',
      // Soil / Forms
      'Soil Analysis': 'माती विश्लेषण',
      'pH Level': 'पीएच पातळी',
      'Nitrogen (N)': 'नायट्रोजन (N)',
      'Phosphorus (P)': 'फॉस्फरस (P)',
      'Potassium (K)': 'पोटॅशियम (K)',
      'Submit': 'सादर करा',
      'Get Recommendation': 'शिफारस मिळवा',
      // Register
      'Create Account': 'खाते तयार करा',
      'Full Name *': 'पूर्ण नाव *',
      'Phone Number *': 'फोन नंबर *',
      'Password *': 'पासवर्ड *',
      'Confirm Password *': 'पासवर्ड पुष्टी *',
      'Select State': 'राज्य निवडा',
      'Select District': 'जिल्हा निवडा',
      'Village / Town': 'गाव / शहर',
      'Register': 'नोंदणी',
      'Already have an account?': 'आधीच खाते आहे?',
      'Sign In': 'साइन इन',
      // Navigation
      'Home': 'मुख्यपृष्ठ',
      'Farms': 'शेत',
      'Records': 'नोंदी',
      'Profile': 'प्रोफाइल',
    },
  };

  /// Translates this string using the current app locale from Provider.
  String tr(BuildContext context) {
    try {
      final lang = Localizations.localeOf(context).languageCode;
      return _t[lang]?[this] ?? this;
    } catch (_) {
      return this;
    }
  }
}
