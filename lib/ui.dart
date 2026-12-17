import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const navy = Color(0xFF0B123B);
const violet = Color(0xFF7427F4);
const violetDark = Color(0xFF4D13C8);
const lavender = Color(0xFFF1E9FF);
const canvas = Color(0xFFF9F7FF);
const muted = Color(0xFF777B9C);
const green = Color(0xFF21B76B);
const orange = Color(0xFFFF7C45);

class LanguageStore {
  static const labels = <String, String>{
    'en': 'English',
    'kn': 'ಕನ್ನಡ',
    'hi': 'हिन्दी',
  };

  static const shortLabels = <String, String>{
    'en': 'EN',
    'kn': 'ಕನ್ನಡ',
    'hi': 'हिन्दी',
  };

  static final selected = ValueNotifier<String>('en');

  static void restore(SharedPreferences preferences) {
    final saved = preferences.getString('app_language');
    if (saved != null && labels.containsKey(saved)) {
      selected.value = saved;
    }
  }

  static Future<void> select(String code) async {
    selected.value = code;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('app_language', code);
  }
}

class LanguageScope extends InheritedNotifier<ValueNotifier<String>> {
  LanguageScope({super.key, required super.child})
    : super(notifier: LanguageStore.selected);

  static String codeOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<LanguageScope>()
            ?.notifier
            ?.value ??
        'en';
  }
}

String tr(BuildContext context, String english) {
  final language = LanguageScope.codeOf(context);
  if (language == 'en') return english;
  return _translations[language]?[english] ?? english;
}

String localizedValue(BuildContext context, String value) {
  final exact = tr(context, value);
  if (exact != value) return exact;
  final language = LanguageScope.codeOf(context);
  if (language == 'kn') {
    return value
        .replaceAll('City Center', 'ನಗರ ಕೇಂದ್ರ')
        .replaceAll('Airport', 'ವಿಮಾನ ನಿಲ್ದಾಣ')
        .replaceAll('Office', 'ಕಚೇರಿ')
        .replaceAll('Home', 'ಮನೆ')
        .replaceAll('Station', 'ನಿಲ್ದಾಣ')
        .replaceAll(' stops', ' ನಿಲ್ದಾಣಗಳು')
        .replaceAll(' Stops', ' ನಿಲ್ದಾಣಗಳು')
        .replaceAll(' Stop', ' ನಿಲ್ದಾಣ')
        .replaceAll(' min', ' ನಿಮಿಷ')
        .replaceAll(' km', ' ಕಿ.ಮೀ')
        .replaceAll(' m', ' ಮೀ');
  }
  if (language == 'hi') {
    return value
        .replaceAll('City Center', 'शहर केंद्र')
        .replaceAll('Airport', 'हवाई अड्डा')
        .replaceAll('Office', 'कार्यालय')
        .replaceAll('Home', 'घर')
        .replaceAll('Station', 'स्टेशन')
        .replaceAll(' stops', ' स्टॉप')
        .replaceAll(' Stops', ' स्टॉप')
        .replaceAll(' Stop', ' स्टॉप')
        .replaceAll(' min', ' मिनट')
        .replaceAll(' km', ' किमी')
        .replaceAll(' m', ' मी');
  }
  return value;
}

const _translations = <String, Map<String, String>>{
  'kn': {
    'LIVE TRACKING': 'ಲೈವ್ ಟ್ರ್ಯಾಕಿಂಗ್',
    'SMART ALERTS': 'ಸ್ಮಾರ್ಟ್ ಸೂಚನೆಗಳು',
    'WELCOME TO\nKSRTC': 'ಕೆಎಸ್‌ಆರ್‌ಟಿಸಿಗೆ\nಸ್ವಾಗತ',
    'Track your bus live, plan routes and travel smarter\nacross Karnataka—every day.':
        'ನಿಮ್ಮ ಬಸ್ ಅನ್ನು ಲೈವ್ ಟ್ರ್ಯಾಕ್ ಮಾಡಿ, ಮಾರ್ಗಗಳನ್ನು ಯೋಜಿಸಿ\nಮತ್ತು ಕರ್ನಾಟಕದಾದ್ಯಂತ ಸುಲಭವಾಗಿ ಪ್ರಯಾಣಿಸಿ.',
    'Create an account': 'ಖಾತೆ ರಚಿಸಿ',
    'I already have an account': 'ನನಗೆ ಈಗಾಗಲೇ ಖಾತೆ ಇದೆ',
    'Email or mobile number': 'ಇಮೇಲ್ ಅಥವಾ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
    'Enter email or mobile number': 'ಇಮೇಲ್ ಅಥವಾ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ನಮೂದಿಸಿ',
    'Username, email or mobile number':
        'ಬಳಕೆದಾರ ಹೆಸರು, ಇಮೇಲ್ ಅಥವಾ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
    'Enter username, email or mobile number':
        'ಬಳಕೆದಾರ ಹೆಸರು, ಇಮೇಲ್ ಅಥವಾ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ನಮೂದಿಸಿ',
    'Password': 'ಪಾಸ್‌ವರ್ಡ್',
    'Enter your password': 'ನಿಮ್ಮ ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ',
    'Forgot password?': 'ಪಾಸ್‌ವರ್ಡ್ ಮರೆತಿರಾ?',
    'Login': 'ಲಾಗಿನ್',
    'Sign Up': 'ಸೈನ್ ಅಪ್',
    'or continue with': 'ಅಥವಾ ಇದರೊಂದಿಗೆ ಮುಂದುವರಿಯಿರಿ',
    'New here?': 'ಇಲ್ಲಿ ಹೊಸಬರೇ?',
    'Full name': 'ಪೂರ್ಣ ಹೆಸರು',
    'Enter your full name': 'ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರು ನಮೂದಿಸಿ',
    'At least 6 characters': 'ಕನಿಷ್ಠ 6 ಅಕ್ಷರಗಳು',
    'Already have an account?': 'ಈಗಾಗಲೇ ಖಾತೆ ಇದೆಯೇ?',
    "Where's My Bus": 'ನನ್ನ ಬಸ್ ಎಲ್ಲಿದೆ',
    'BUS TRACKING & TRAVEL COMPANION': 'ಬಸ್ ಟ್ರ್ಯಾಕಿಂಗ್ ಮತ್ತು ಪ್ರಯಾಣ ಸಹಾಯಕ',
    'Home': 'ಮುಖಪುಟ',
    'Track': 'ಟ್ರ್ಯಾಕ್',
    'Routes': 'ಮಾರ್ಗಗಳು',
    'Alerts': 'ಸೂಚನೆಗಳು',
    'Profile': 'ಪ್ರೊಫೈಲ್',
    'Good Morning,': 'ಶುಭೋದಯ,',
    'Good Afternoon,': 'ಶುಭ ಮಧ್ಯಾಹ್ನ,',
    'Good Evening,': 'ಶುಭ ಸಂಜೆ,',
    'From': 'ಇಂದ',
    'To': 'ಗೆ',
    'Plan Journey': 'ಪ್ರಯಾಣ ಯೋಜಿಸಿ',
    'Live\nTracking': 'ಲೈವ್\nಟ್ರ್ಯಾಕಿಂಗ್',
    'Nearby\nBuses': 'ಹತ್ತಿರದ\nಬಸ್‌ಗಳು',
    'Saved\nRoutes': 'ಉಳಿಸಿದ\nಮಾರ್ಗಗಳು',
    'Trip\nAlerts': 'ಪ್ರಯಾಣ\nಸೂಚನೆಗಳು',
    'Bus\nPass': 'ಬಸ್\nಪಾಸ್',
    'Bus\nSchedules': 'ಬಸ್\nವೇಳಾಪಟ್ಟಿ',
    'Popular Routes': 'ಜನಪ್ರಿಯ ಮಾರ್ಗಗಳು',
    'View All': 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ',
    'Live Tracking': 'ಲೈವ್ ಟ್ರ್ಯಾಕಿಂಗ್',
    'Nearby Buses': 'ಹತ್ತಿರದ ಬಸ್‌ಗಳು',
    'Nearby Stops': 'ಹತ್ತಿರದ ನಿಲ್ದಾಣಗಳು',
    'Saved Routes': 'ಉಳಿಸಿದ ಮಾರ್ಗಗಳು',
    'My Routes': 'ನನ್ನ ಮಾರ್ಗಗಳು',
    'Favorites': 'ಮೆಚ್ಚಿನವು',
    'Home → Office': 'ಮನೆ → ಕಚೇರಿ',
    'Station → Airport': 'ನಿಲ್ದಾಣ → ವಿಮಾನ ನಿಲ್ದಾಣ',
    'Office → City Center': 'ಕಚೇರಿ → ನಗರ ಕೇಂದ್ರ',
    'Recent searches': 'ಇತ್ತೀಚಿನ ಹುಡುಕಾಟಗಳು',
    'Clear': 'ಅಳಿಸಿ',
    'All': 'ಎಲ್ಲಾ',
    'Trip': 'ಪ್ರಯಾಣ',
    'Route': 'ಮಾರ್ಗ',
    'Service': 'ಸೇವೆ',
    'Today': 'ಇಂದು',
    'Earlier': 'ಹಿಂದಿನವು',
    'Stop Reminder': 'ನಿಲ್ದಾಣ ಜ್ಞಾಪನೆ',
    'Your stop “Riverside Mall” is up next in 2 min.':
        'ನಿಮ್ಮ “ರಿವರ್‌ಸೈಡ್ ಮಾಲ್” ನಿಲ್ದಾಣ 2 ನಿಮಿಷಗಳಲ್ಲಿ ಬರುತ್ತದೆ.',
    'Route Update': 'ಮಾರ್ಗದ ಮಾಹಿತಿ',
    'Bus 301 is now taking a diversion via Old Airport Road.':
        'ಬಸ್ 301 ಈಗ ಓಲ್ಡ್ ಏರ್‌ಪೋರ್ಟ್ ರಸ್ತೆಯ ಮೂಲಕ ಬದಲಿ ಮಾರ್ಗದಲ್ಲಿ ಸಾಗುತ್ತಿದೆ.',
    'Delay Alert': 'ವಿಳಂಬ ಸೂಚನೆ',
    'Bus 500D is delayed by approximately 8 minutes.':
        'ಬಸ್ 500D ಸುಮಾರು 8 ನಿಮಿಷ ವಿಳಂಬವಾಗಿದೆ.',
    'Trip Completed': 'ಪ್ರಯಾಣ ಪೂರ್ಣಗೊಂಡಿದೆ',
    'You have reached Whitefield.': 'ನೀವು ವೈಟ್‌ಫೀಲ್ಡ್ ತಲುಪಿದ್ದೀರಿ.',
    '2 min ago': '2 ನಿಮಿಷಗಳ ಹಿಂದೆ',
    '15 min ago': '15 ನಿಮಿಷಗಳ ಹಿಂದೆ',
    '25 min ago': '25 ನಿಮಿಷಗಳ ಹಿಂದೆ',
    'Yesterday': 'ನಿನ್ನೆ',
    'My Tickets': 'ನನ್ನ ಟಿಕೆಟ್‌ಗಳು',
    'Payment Methods': 'ಪಾವತಿ ವಿಧಾನಗಳು',
    'Travel History': 'ಪ್ರಯಾಣ ಇತಿಹಾಸ',
    'App Settings': 'ಆ್ಯಪ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
    'Help & Support': 'ಸಹಾಯ ಮತ್ತು ಬೆಂಬಲ',
    'Sign out': 'ಸೈನ್ ಔಟ್',
    'Search Results': 'ಹುಡುಕಾಟ ಫಲಿತಾಂಶಗಳು',
    'Today, 10:30 AM': 'ಇಂದು, ಬೆಳಿಗ್ಗೆ 10:30',
    'All Buses': 'ಎಲ್ಲಾ ಬಸ್‌ಗಳು',
    'Direct': 'ನೇರ',
    'Faster': 'ವೇಗವಾದ',
    'Less Crowded': 'ಕಡಿಮೆ ಜನಸಂದಣಿ',
    'Live': 'ಲೈವ್',
    'ETA': 'ತಲುಪುವ ಸಮಯ',
    'Next Stop': 'ಮುಂದಿನ ನಿಲ್ದಾಣ',
    'View Full Route': 'ಪೂರ್ಣ ಮಾರ್ಗ ನೋಡಿ',
    'Route Details': 'ಮಾರ್ಗದ ವಿವರಗಳು',
    'Stops': 'ನಿಲ್ದಾಣಗಳು',
    'Timings': 'ಸಮಯಗಳು',
    'Bus Pass': 'ಬಸ್ ಪಾಸ್',
    'Monthly · All City Routes': 'ಮಾಸಿಕ · ಎಲ್ಲಾ ನಗರ ಮಾರ್ಗಗಳು',
    'Active': 'ಸಕ್ರಿಯ',
    'Language': 'ಭಾಷೆ',
    'Select language': 'ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
    'Choose your preferred app language': 'ನಿಮ್ಮ ಆದ್ಯತೆಯ ಆ್ಯಪ್ ಭಾಷೆಯನ್ನು ಆರಿಸಿ',
    'Airport': 'ವಿಮಾನ ನಿಲ್ದಾಣ',
    'City Center': 'ನಗರ ಕೇಂದ್ರ',
    'at': 'ನಲ್ಲಿ',
    '12 Stops': '12 ನಿಲ್ದಾಣಗಳು',
    '28 km': '28 ಕಿ.ಮೀ',
    '~42 min': '~42 ನಿಮಿಷ',
    'Password reset link sent.': 'ಪಾಸ್‌ವರ್ಡ್ ಮರುಹೊಂದಿಸುವ ಲಿಂಕ್ ಕಳುಹಿಸಲಾಗಿದೆ.',
    'Edit Profile': 'ಪ್ರೊಫೈಲ್ ಸಂಪಾದಿಸಿ',
    'Save Changes': 'ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಿ',
    'Bus Pass Details': 'ಬಸ್ ಪಾಸ್ ವಿವರಗಳು',
    'Ticket Details': 'ಟಿಕೆಟ್ ವಿವರಗಳು',
    'Close': 'ಮುಚ್ಚಿ',
    'Upcoming': 'ಮುಂಬರುವ',
    'Default': 'ಡೀಫಾಲ್ಟ್',
    'Default payment method': 'ಡೀಫಾಲ್ಟ್ ಪಾವತಿ ವಿಧಾನ',
    'Secondary payment method': 'ಎರಡನೇ ಪಾವತಿ ವಿಧಾನ',
    'Add Payment Method': 'ಪಾವತಿ ವಿಧಾನ ಸೇರಿಸಿ',
    'Cardholder name': 'ಕಾರ್ಡ್‌ದಾರರ ಹೆಸರು',
    'Last four digits': 'ಕೊನೆಯ ನಾಲ್ಕು ಅಂಕೆಗಳು',
    'Save Card': 'ಕಾರ್ಡ್ ಉಳಿಸಿ',
    'Required': 'ಅಗತ್ಯವಿದೆ',
    'Enter four digits': 'ನಾಲ್ಕು ಅಂಕೆಗಳನ್ನು ನಮೂದಿಸಿ',
    'Payment method added.': 'ಪಾವತಿ ವಿಧಾನವನ್ನು ಸೇರಿಸಲಾಗಿದೆ.',
    'Payment method selected.': 'ಪಾವತಿ ವಿಧಾನವನ್ನು ಆಯ್ಕೆಮಾಡಲಾಗಿದೆ.',
    'Quick payment apps': 'ತ್ವರಿತ ಪಾವತಿ ಆ್ಯಪ್‌ಗಳು',
    'Selected': 'ಆಯ್ಕೆಮಾಡಲಾಗಿದೆ',
    'Completed': 'ಪೂರ್ಣಗೊಂಡಿದೆ',
    'Trip details opened.': 'ಪ್ರಯಾಣದ ವಿವರಗಳನ್ನು ತೆರೆಯಲಾಗಿದೆ.',
    'Notifications': 'ಸೂಚನೆಗಳು',
    'Live Location': 'ಲೈವ್ ಸ್ಥಳ',
    'Trip Reminders': 'ಪ್ರಯಾಣ ಜ್ಞಾಪನೆಗಳು',
    'Frequently Asked Questions': 'ಪದೇ ಪದೇ ಕೇಳಲಾಗುವ ಪ್ರಶ್ನೆಗಳು',
    'How does live tracking work?': 'ಲೈವ್ ಟ್ರ್ಯಾಕಿಂಗ್ ಹೇಗೆ ಕೆಲಸ ಮಾಡುತ್ತದೆ?',
    'Live tracking uses the latest available bus location and route updates.':
        'ಲೈವ್ ಟ್ರ್ಯಾಕಿಂಗ್ ಇತ್ತೀಚಿನ ಬಸ್ ಸ್ಥಳ ಮತ್ತು ಮಾರ್ಗದ ಮಾಹಿತಿಯನ್ನು ಬಳಸುತ್ತದೆ.',
    'Where can I use my bus pass?': 'ನನ್ನ ಬಸ್ ಪಾಸ್ ಅನ್ನು ಎಲ್ಲಿ ಬಳಸಬಹುದು?',
    'Your active pass can be used on the city routes shown on the pass.':
        'ಪಾಸ್‌ನಲ್ಲಿ ತೋರಿಸಿರುವ ನಗರ ಮಾರ್ಗಗಳಲ್ಲಿ ನಿಮ್ಮ ಸಕ್ರಿಯ ಪಾಸ್ ಬಳಸಬಹುದು.',
    'Report an Issue': 'ಸಮಸ್ಯೆಯನ್ನು ವರದಿ ಮಾಡಿ',
    'Describe your issue': 'ನಿಮ್ಮ ಸಮಸ್ಯೆಯನ್ನು ವಿವರಿಸಿ',
    'Submit': 'ಸಲ್ಲಿಸಿ',
    'Issue submitted.': 'ಸಮಸ್ಯೆಯನ್ನು ಸಲ್ಲಿಸಲಾಗಿದೆ.',
    'Valid until 30 Nov 2026': '30 ನವೆಂಬರ್ 2026 ರವರೆಗೆ ಮಾನ್ಯ',
    'Renew Pass': 'ಪಾಸ್ ನವೀಕರಿಸಿ',
    'Pass renewal request submitted.': 'ಪಾಸ್ ನವೀಕರಣ ವಿನಂತಿ ಸಲ್ಲಿಸಲಾಗಿದೆ.',
    'Recenter map': 'ನಕ್ಷೆಯನ್ನು ಮರುಕೇಂದ್ರಿಸಿ',
    'Emergency SOS': 'ತುರ್ತು ಎಸ್‌ಒಎಸ್',
    'Use this only in an emergency. Do you want to call 112 now?':
        'ತುರ್ತು ಪರಿಸ್ಥಿತಿಯಲ್ಲಿ ಮಾತ್ರ ಇದನ್ನು ಬಳಸಿ. ಈಗ 112 ಗೆ ಕರೆ ಮಾಡಬೇಕೇ?',
    'Cancel': 'ರದ್ದುಮಾಡಿ',
    'Call 112': '112 ಗೆ ಕರೆ ಮಾಡಿ',
    'Emergency calling is not supported on this device.':
        'ಈ ಸಾಧನದಲ್ಲಿ ತುರ್ತು ಕರೆ ಬೆಂಬಲಿತವಾಗಿಲ್ಲ.',
  },
  'hi': {
    'LIVE TRACKING': 'लाइव ट्रैकिंग',
    'SMART ALERTS': 'स्मार्ट अलर्ट',
    'WELCOME TO\nKSRTC': 'केएसआरटीसी में\nआपका स्वागत है',
    'Track your bus live, plan routes and travel smarter\nacross Karnataka—every day.':
        'अपनी बस को लाइव ट्रैक करें, मार्ग बनाएं और\nपूरे कर्नाटक में आसानी से यात्रा करें।',
    'Create an account': 'खाता बनाएं',
    'I already have an account': 'मेरा पहले से खाता है',
    'Email or mobile number': 'ईमेल या मोबाइल नंबर',
    'Enter email or mobile number': 'ईमेल या मोबाइल नंबर दर्ज करें',
    'Username, email or mobile number': 'यूज़रनेम, ईमेल या मोबाइल नंबर',
    'Enter username, email or mobile number':
        'यूज़रनेम, ईमेल या मोबाइल नंबर दर्ज करें',
    'Password': 'पासवर्ड',
    'Enter your password': 'अपना पासवर्ड दर्ज करें',
    'Forgot password?': 'पासवर्ड भूल गए?',
    'Login': 'लॉग इन',
    'Sign Up': 'साइन अप',
    'or continue with': 'या इससे जारी रखें',
    'New here?': 'यहाँ नए हैं?',
    'Full name': 'पूरा नाम',
    'Enter your full name': 'अपना पूरा नाम दर्ज करें',
    'At least 6 characters': 'कम से कम 6 अक्षर',
    'Already have an account?': 'पहले से खाता है?',
    "Where's My Bus": 'मेरी बस कहाँ है',
    'BUS TRACKING & TRAVEL COMPANION': 'बस ट्रैकिंग और यात्रा सहायक',
    'Home': 'होम',
    'Track': 'ट्रैक',
    'Routes': 'मार्ग',
    'Alerts': 'अलर्ट',
    'Profile': 'प्रोफ़ाइल',
    'Good Morning,': 'सुप्रभात,',
    'Good Afternoon,': 'नमस्कार,',
    'Good Evening,': 'शुभ संध्या,',
    'From': 'कहाँ से',
    'To': 'कहाँ तक',
    'Plan Journey': 'यात्रा की योजना बनाएं',
    'Live\nTracking': 'लाइव\nट्रैकिंग',
    'Nearby\nBuses': 'पास की\nबसें',
    'Saved\nRoutes': 'सहेजे गए\nमार्ग',
    'Trip\nAlerts': 'यात्रा\nअलर्ट',
    'Bus\nPass': 'बस\nपास',
    'Bus\nSchedules': 'बस\nसमय-सारणी',
    'Popular Routes': 'लोकप्रिय मार्ग',
    'View All': 'सभी देखें',
    'Live Tracking': 'लाइव ट्रैकिंग',
    'Nearby Buses': 'पास की बसें',
    'Nearby Stops': 'पास के स्टॉप',
    'Saved Routes': 'सहेजे गए मार्ग',
    'My Routes': 'मेरे मार्ग',
    'Favorites': 'पसंदीदा',
    'Home → Office': 'घर → कार्यालय',
    'Station → Airport': 'स्टेशन → हवाई अड्डा',
    'Office → City Center': 'कार्यालय → शहर केंद्र',
    'Recent searches': 'हाल की खोजें',
    'Clear': 'साफ़ करें',
    'All': 'सभी',
    'Trip': 'यात्रा',
    'Route': 'मार्ग',
    'Service': 'सेवा',
    'Today': 'आज',
    'Earlier': 'पहले',
    'Stop Reminder': 'स्टॉप रिमाइंडर',
    'Your stop “Riverside Mall” is up next in 2 min.':
        'आपका “रिवरसाइड मॉल” स्टॉप 2 मिनट में आने वाला है।',
    'Route Update': 'मार्ग अपडेट',
    'Bus 301 is now taking a diversion via Old Airport Road.':
        'बस 301 अब ओल्ड एयरपोर्ट रोड से बदले हुए मार्ग पर जा रही है।',
    'Delay Alert': 'देरी का अलर्ट',
    'Bus 500D is delayed by approximately 8 minutes.':
        'बस 500D लगभग 8 मिनट देरी से चल रही है।',
    'Trip Completed': 'यात्रा पूरी हुई',
    'You have reached Whitefield.': 'आप व्हाइटफ़ील्ड पहुँच गए हैं।',
    '2 min ago': '2 मिनट पहले',
    '15 min ago': '15 मिनट पहले',
    '25 min ago': '25 मिनट पहले',
    'Yesterday': 'कल',
    'My Tickets': 'मेरे टिकट',
    'Payment Methods': 'भुगतान के तरीके',
    'Travel History': 'यात्रा इतिहास',
    'App Settings': 'ऐप सेटिंग्स',
    'Help & Support': 'सहायता और समर्थन',
    'Sign out': 'साइन आउट',
    'Search Results': 'खोज परिणाम',
    'Today, 10:30 AM': 'आज, सुबह 10:30',
    'All Buses': 'सभी बसें',
    'Direct': 'सीधी',
    'Faster': 'तेज़',
    'Less Crowded': 'कम भीड़',
    'Live': 'लाइव',
    'ETA': 'पहुंचने का समय',
    'Next Stop': 'अगला स्टॉप',
    'View Full Route': 'पूरा मार्ग देखें',
    'Route Details': 'मार्ग विवरण',
    'Stops': 'स्टॉप',
    'Timings': 'समय',
    'Bus Pass': 'बस पास',
    'Monthly · All City Routes': 'मासिक · सभी शहर मार्ग',
    'Active': 'सक्रिय',
    'Language': 'भाषा',
    'Select language': 'भाषा चुनें',
    'Choose your preferred app language': 'अपनी पसंदीदा ऐप भाषा चुनें',
    'Airport': 'हवाई अड्डा',
    'City Center': 'शहर केंद्र',
    'at': 'पर',
    '12 Stops': '12 स्टॉप',
    '28 km': '28 किमी',
    '~42 min': '~42 मिनट',
    'Password reset link sent.': 'पासवर्ड रीसेट लिंक भेज दिया गया है।',
    'Edit Profile': 'प्रोफ़ाइल संपादित करें',
    'Save Changes': 'बदलाव सहेजें',
    'Bus Pass Details': 'बस पास विवरण',
    'Ticket Details': 'टिकट विवरण',
    'Close': 'बंद करें',
    'Upcoming': 'आगामी',
    'Default': 'डिफ़ॉल्ट',
    'Default payment method': 'डिफ़ॉल्ट भुगतान विधि',
    'Secondary payment method': 'दूसरी भुगतान विधि',
    'Add Payment Method': 'भुगतान विधि जोड़ें',
    'Cardholder name': 'कार्डधारक का नाम',
    'Last four digits': 'अंतिम चार अंक',
    'Save Card': 'कार्ड सहेजें',
    'Required': 'आवश्यक',
    'Enter four digits': 'चार अंक दर्ज करें',
    'Payment method added.': 'भुगतान विधि जोड़ दी गई।',
    'Payment method selected.': 'भुगतान विधि चुनी गई।',
    'Quick payment apps': 'त्वरित भुगतान ऐप्स',
    'Selected': 'चयनित',
    'Completed': 'पूर्ण',
    'Trip details opened.': 'यात्रा विवरण खोला गया।',
    'Notifications': 'सूचनाएं',
    'Live Location': 'लाइव स्थान',
    'Trip Reminders': 'यात्रा रिमाइंडर',
    'Frequently Asked Questions': 'अक्सर पूछे जाने वाले प्रश्न',
    'How does live tracking work?': 'लाइव ट्रैकिंग कैसे काम करती है?',
    'Live tracking uses the latest available bus location and route updates.':
        'लाइव ट्रैकिंग नवीनतम उपलब्ध बस स्थान और मार्ग अपडेट का उपयोग करती है।',
    'Where can I use my bus pass?': 'मैं अपना बस पास कहाँ उपयोग कर सकता हूँ?',
    'Your active pass can be used on the city routes shown on the pass.':
        'आपका सक्रिय पास उस पर दिखाए गए शहर के मार्गों पर उपयोग किया जा सकता है।',
    'Report an Issue': 'समस्या की रिपोर्ट करें',
    'Describe your issue': 'अपनी समस्या बताएं',
    'Submit': 'जमा करें',
    'Issue submitted.': 'समस्या जमा कर दी गई।',
    'Valid until 30 Nov 2026': '30 नवंबर 2026 तक मान्य',
    'Renew Pass': 'पास नवीनीकृत करें',
    'Pass renewal request submitted.': 'पास नवीनीकरण अनुरोध जमा किया गया।',
    'Recenter map': 'नक्शे को फिर केंद्र में लाएं',
    'Emergency SOS': 'आपातकालीन एसओएस',
    'Use this only in an emergency. Do you want to call 112 now?':
        'इसे केवल आपातकाल में उपयोग करें। क्या आप अभी 112 पर कॉल करना चाहते हैं?',
    'Cancel': 'रद्द करें',
    'Call 112': '112 पर कॉल करें',
    'Emergency calling is not supported on this device.':
        'इस डिवाइस पर आपातकालीन कॉल उपलब्ध नहीं है।',
  },
};

class WhereIsMyBusApp extends StatelessWidget {
  const WhereIsMyBusApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Where Is My Bus',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: violet),
      // Apple's San Francisco-style system face on iOS, with graceful
      // fallbacks for Android and other platforms.
      fontFamily: '.SF Pro Text',
      fontFamilyFallback: const ['SF Pro Display', 'Helvetica Neue', 'Arial'],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: .94),
        hintStyle: const TextStyle(color: Color(0xFF9B9FBA)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE7E1F4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE7E1F4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: violet, width: 1.6),
        ),
      ),
    ),
    builder: (context, child) => LanguageScope(child: child!),
    home: const SplashScreen(),
  );
}

void replacePage(BuildContext context, Widget page) =>
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            FadeTransition(opacity: animation, child: page),
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );

void pushPage(BuildContext context, Widget page) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    pageBuilder: (context, animation, secondaryAnimation) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: page,
    ),
  ),
);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    openNext();
  }

  Future<void> openNext() async {
    final result = await Future.wait([
      SharedPreferences.getInstance(),
      Future<void>.delayed(const Duration(milliseconds: 2200)),
    ]);
    final preferences = result.first as SharedPreferences;
    LanguageStore.restore(preferences);
    final loggedIn = preferences.getBool('is_logged_in') ?? false;
    if (mounted) {
      replacePage(
        context,
        loggedIn ? const DashboardScreen() : const WelcomeScreen(),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: controller, curve: Curves.easeOut);
    return Scaffold(
      backgroundColor: const Color(0xFF176BFF),
      body: Center(
        child: FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: Tween<double>(begin: .82, end: 1).animate(fade),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLogo(size: 90, onDark: true),
                SizedBox(height: 24),
                Text(
                  'WHERE IS MY BUS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.7,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Your journey, right on time.',
                  style: TextStyle(color: Color(0xFFD9E6FF), fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GandaberundaBackground extends StatelessWidget {
  const GandaberundaBackground({
    super.key,
    required this.child,
    this.opacity = .075,
  });
  final Widget child;
  final double opacity;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: IgnorePointer(
          child: Center(
            child: Opacity(
              opacity: opacity,
              child: Image.asset(
                'assets/images/ksrtc-logo.png',
                width: MediaQuery.sizeOf(context).width * 1.05,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
      child,
    ],
  );
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion;
  @override
  void initState() {
    super.initState();
    motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: GandaberundaBackground(
      opacity: .065,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 44),
              child: Column(
                children: [
                  const BrandHeader(),
                  const SizedBox(height: 27),
                  AnimatedBuilder(
                    animation: motion,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, -7 * math.sin(motion.value * math.pi)),
                      child: child,
                    ),
                    child: Container(
                      height: 290,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF160C60), Color(0xFF7D28F5)],
                        ),
                        borderRadius: BorderRadius.circular(34),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x4D7427F4),
                            blurRadius: 30,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(34),
                        child: CustomPaint(
                          painter: WelcomePainter(),
                          child: const Stack(
                            children: [
                              Positioned(
                                left: 19,
                                top: 19,
                                child: Tag(
                                  icon: Icons.sensors_rounded,
                                  label: 'LIVE TRACKING',
                                ),
                              ),
                              Positioned(
                                right: 19,
                                bottom: 19,
                                child: Tag(
                                  icon: Icons.notifications_active_outlined,
                                  label: 'SMART ALERTS',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    tr(context, 'WELCOME TO\nKSRTC'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 34,
                      height: 1.08,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.9,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      context,
                      'Track your bus live, plan routes and travel smarter\nacross Karnataka—every day.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 27),
                  PrimaryButton(
                    label: 'Create an account',
                    onPressed: () => pushPage(context, const SignUpScreen()),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => pushPage(context, const SignInScreen()),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(55),
                      foregroundColor: navy,
                      side: const BorderSide(color: Color(0xFFD9D1EA)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                    ),
                    child: Text(
                      tr(context, 'I already have an account'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final key = GlobalKey<FormState>();
  final identityController = TextEditingController();
  bool hidden = true;

  @override
  void dispose() {
    identityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    child: Form(
      key: key,
      child: Column(
        children: [
          AppField(
            controller: identityController,
            label: 'Username, email or mobile number',
            hint: 'Enter username, email or mobile number',
            icon: Icons.mail_outline_rounded,
          ),
          const SizedBox(height: 16),
          AppField(
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            obscure: hidden,
            suffix: IconButton(
              onPressed: () => setState(() => hidden = !hidden),
              icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => notice(context, 'Password reset link sent.'),
              child: Text(tr(context, 'Forgot password?')),
            ),
          ),
          PrimaryButton(
            label: 'Login',
            onPressed: () =>
                authenticate(context, key, identity: identityController.text),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  tr(context, 'or continue with'),
                  style: const TextStyle(color: muted),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SocialButton(label: 'G'),
              const SizedBox(width: 13),
              const SocialButton(icon: Icons.apple_rounded),
              const SizedBox(width: 13),
              const SocialButton(icon: Icons.phone_android_rounded),
            ],
          ),
          const SizedBox(height: 22),
          AuthSwitch(
            prompt: 'New here?',
            action: 'Create an account',
            onTap: () => replacePage(context, const SignUpScreen()),
          ),
        ],
      ),
    ),
  );
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final key = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final identityController = TextEditingController();
  bool hidden = true;

  @override
  void dispose() {
    nameController.dispose();
    identityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    signUp: true,
    child: Form(
      key: key,
      child: Column(
        children: [
          AppField(
            controller: nameController,
            label: 'Full name',
            hint: 'Enter your full name',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),
          AppField(
            controller: identityController,
            label: 'Email or mobile number',
            hint: 'you@example.com',
            icon: Icons.mail_outline_rounded,
          ),
          const SizedBox(height: 16),
          AppField(
            label: 'Password',
            hint: 'At least 6 characters',
            icon: Icons.lock_outline_rounded,
            obscure: hidden,
            suffix: IconButton(
              onPressed: () => setState(() => hidden = !hidden),
              icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Create account',
            onPressed: () => authenticate(
              context,
              key,
              displayName: nameController.text,
              identity: identityController.text,
            ),
          ),
          const SizedBox(height: 20),
          AuthSwitch(
            prompt: 'Already have an account?',
            action: 'Login',
            onTap: () => replacePage(context, const SignInScreen()),
          ),
        ],
      ),
    ),
  );
}

Future<void> authenticate(
  BuildContext context,
  GlobalKey<FormState> key, {
  String? displayName,
  String? identity,
}) async {
  if (!key.currentState!.validate()) return;
  final prefs = await SharedPreferences.getInstance();
  final cleanIdentity = identity?.trim() ?? '';
  final cleanName = displayName?.trim() ?? '';

  if (cleanName.isNotEmpty) {
    await prefs.setString('user_name', cleanName);
  } else if (_looksLikeUserName(cleanIdentity)) {
    await prefs.setString('user_name', _displayNameFromIdentity(cleanIdentity));
  } else if ((prefs.getString('user_name') ?? '').trim().isEmpty) {
    await prefs.setString('user_name', _displayNameFromIdentity(cleanIdentity));
  }

  if (cleanIdentity.isNotEmpty) {
    await prefs.setString('user_identity', cleanIdentity);
  }
  await prefs.setBool('is_logged_in', true);
  if (context.mounted) replacePage(context, const DashboardScreen());
}

bool _looksLikeUserName(String value) {
  return value.isNotEmpty &&
      !value.contains('@') &&
      int.tryParse(value) == null;
}

String _displayNameFromIdentity(String value) {
  if (value.trim().isEmpty || int.tryParse(value.trim()) != null) {
    return 'KSRTC Traveller';
  }
  final base = value.contains('@') ? value.split('@').first : value;
  final words = base
      .replaceAll(RegExp(r'[._-]+'), ' ')
      .trim()
      .split(RegExp(r'\s+'));
  return words
      .where((word) => word.isNotEmpty)
      .map(
        (word) => '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child, this.signUp = false});
  final Widget child;
  final bool signUp;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: GandaberundaBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.filledTonal(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              const AppLogo(size: 65),
              const SizedBox(height: 12),
              Text(
                tr(context, "Where's My Bus"),
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 23,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E2F7),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AuthTab(
                        label: 'Login',
                        selected: !signUp,
                        onTap: () {
                          if (signUp) {
                            replacePage(context, const SignInScreen());
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: AuthTab(
                        label: 'Sign Up',
                        selected: signUp,
                        onTap: () {
                          if (!signUp) {
                            replacePage(context, const SignUpScreen());
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int index = 0;
  final visitedTabs = <int>{0};
  String userName = 'KSRTC Traveller';
  String userIdentity = '';
  final from = TextEditingController();
  final to = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      userName = preferences.getString('user_name')?.trim().isNotEmpty == true
          ? preferences.getString('user_name')!.trim()
          : 'KSRTC Traveller';
      userIdentity = preferences.getString('user_identity')?.trim() ?? '';
    });
  }

  void selectTab(int value) {
    setState(() {
      index = value;
      visitedTabs.add(value);
    });
  }

  @override
  void dispose() {
    from.dispose();
    to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(userName: userName, from: from, to: to, navigate: selectTab),
      const TrackTab(),
      const RoutesTab(),
      const AlertsTab(),
      ProfileTab(
        name: userName,
        identity: userIdentity,
        onProfileChanged: _loadUserProfile,
      ),
    ];
    return Scaffold(
      body: GandaberundaBackground(
        opacity: .065,
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: index,
            children: [
              for (var tabIndex = 0; tabIndex < tabs.length; tabIndex++)
                visitedTabs.contains(tabIndex)
                    ? tabs[tabIndex]
                    : const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: selectTab,
            backgroundColor: Colors.white,
            indicatorColor: Colors.black,
            labelTextStyle: const WidgetStatePropertyAll(
              TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
            ),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined, color: Colors.black54),
                selectedIcon: const Icon(
                  Icons.home_rounded,
                  color: Colors.white,
                ),
                label: tr(context, 'Home'),
              ),
              NavigationDestination(
                icon: const Icon(
                  Icons.directions_bus_outlined,
                  color: Colors.black54,
                ),
                selectedIcon: const Icon(
                  Icons.directions_bus_rounded,
                  color: Colors.white,
                ),
                label: tr(context, 'Track'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.route_outlined, color: Colors.black54),
                selectedIcon: const Icon(
                  Icons.route_rounded,
                  color: Colors.white,
                ),
                label: tr(context, 'Routes'),
              ),
              NavigationDestination(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.black54,
                ),
                selectedIcon: const Icon(
                  Icons.notifications_rounded,
                  color: Colors.white,
                ),
                label: tr(context, 'Alerts'),
              ),
              NavigationDestination(
                icon: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.black54,
                ),
                selectedIcon: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                ),
                label: tr(context, 'Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.userName,
    required this.from,
    required this.to,
    required this.navigate,
  });
  final String userName;
  final TextEditingController from;
  final TextEditingController to;
  final ValueChanged<int> navigate;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
    children: [
      Row(
        children: [
          Expanded(child: TimeGreeting(userName: userName)),
          IconButton.filledTonal(
            onPressed: () => navigate(3),
            icon: const Badge(child: Icon(Icons.notifications_none_rounded)),
          ),
          const SizedBox(width: 7),
          const CircleAvatar(
            radius: 23,
            backgroundColor: lavender,
            child: Icon(Icons.person_rounded, color: violet),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: card(shadow: true),
        child: Column(
          children: [
            LocationField(controller: from, label: 'From', color: violet),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: LocationField(
                    controller: to,
                    label: 'To',
                    color: Color(0xFF2389F5),
                  ),
                ),
                const SizedBox(width: 7),
                IconButton.filledTonal(
                  onPressed: () {
                    final value = from.text;
                    from.text = to.text;
                    to.text = value;
                  },
                  icon: const Icon(Icons.swap_vert_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Plan Journey',
              onPressed: () {
                if (from.text.trim().isEmpty || to.text.trim().isEmpty) {
                  notice(context, tr(context, 'Select both locations'));
                  return;
                }
                pushPage(
                  context,
                  SearchResultsScreen(from: from.text, to: to.text),
                );
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 19),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.06,
        children: [
          QuickAction(
            icon: Icons.sensors_rounded,
            label: 'Live\nTracking',
            color: green,
            onTap: () => navigate(1),
          ),
          QuickAction(
            icon: Icons.near_me_outlined,
            label: 'Nearby\nBuses',
            color: Color(0xFF2389F5),
            onTap: () => navigate(1),
          ),
          QuickAction(
            icon: Icons.bookmark_border_rounded,
            label: 'Saved\nRoutes',
            color: violet,
            onTap: () => navigate(2),
          ),
          QuickAction(
            icon: Icons.notifications_active_outlined,
            label: 'Trip\nAlerts',
            color: orange,
            onTap: () => navigate(3),
          ),
          QuickAction(
            icon: Icons.confirmation_number_outlined,
            label: 'Bus\nPass',
            color: green,
            onTap: () => navigate(4),
          ),
          QuickAction(
            icon: Icons.calendar_month_outlined,
            label: 'Bus\nSchedules',
            color: violet,
            onTap: () => navigate(2),
          ),
        ],
      ),
      const SizedBox(height: 23),
      const SectionHeader(title: 'Popular Routes', action: 'View All'),
      const SizedBox(height: 11),
      const SizedBox(
        height: 106,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              PopularRoute(bus: 'B-24', from: 'Majestic', to: 'Whitefield'),
              PopularRoute(bus: '102A', from: 'Majestic', to: 'KR Puram'),
              PopularRoute(bus: '301', from: 'City Center', to: 'Airport'),
            ],
          ),
        ),
      ),
    ],
  );
}

String greetingKeyForHour(int hour) {
  if (hour < 12) return 'Good Morning,';
  if (hour < 17) return 'Good Afternoon,';
  return 'Good Evening,';
}

class TimeGreeting extends StatefulWidget {
  const TimeGreeting({super.key, required this.userName});
  final String userName;

  @override
  State<TimeGreeting> createState() => _TimeGreetingState();
}

class _TimeGreetingState extends State<TimeGreeting> {
  late DateTime now;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        tr(context, greetingKeyForHour(now.hour)),
        style: const TextStyle(color: muted, fontSize: 13),
      ),
      Text(
        '${widget.userName} 👋',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: navy,
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class TrackTab extends StatefulWidget {
  const TrackTab({super.key});
  @override
  State<TrackTab> createState() => _TrackTabState();
}

class _TrackTabState extends State<TrackTab> {
  bool buses = true;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
    children: [
      const PageHeader(title: 'Live Tracking', icon: Icons.share_outlined),
      const SizedBox(height: 15),
      BusSummary(onTap: () => pushPage(context, const LiveTrackingScreen())),
      const SizedBox(height: 12),
      const MapPanel(height: 300),
      const SizedBox(height: 14),
      Segmented(
        first: 'Nearby Buses',
        second: 'Nearby Stops',
        onChanged: (value) => setState(() => buses = value),
      ),
      const SizedBox(height: 12),
      if (buses) ...const [
        NearbyBus(bus: 'B-24', stop: 'Tech Park Stop', eta: '3 min'),
        SizedBox(height: 9),
        NearbyBus(bus: '301', stop: 'Market Stop', eta: '6 min'),
        SizedBox(height: 9),
        NearbyBus(bus: '102A', stop: 'Central Stop', eta: '8 min'),
      ] else ...const [
        NearbyBus(bus: 'Stop', stop: 'Riverside Mall', eta: '250 m'),
        SizedBox(height: 9),
        NearbyBus(bus: 'Stop', stop: 'Central Library', eta: '430 m'),
      ],
    ],
  );
}

class RoutesTab extends StatelessWidget {
  const RoutesTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
    children: [
      const PageHeader(title: 'Saved Routes', icon: Icons.add_rounded),
      const SizedBox(height: 16),
      const Segmented(first: 'My Routes', second: 'Favorites'),
      const SizedBox(height: 15),
      SavedRoute(
        title: 'Home → Office',
        subtitle: 'Majestic Bus Station → Whitefield',
        buses: 'B-24, 102A',
        onTap: () => pushPage(context, const RouteDetailsScreen()),
      ),
      const SizedBox(height: 11),
      SavedRoute(
        title: 'Station → Airport',
        subtitle: 'City Center → Airport',
        buses: '301, 500D',
        onTap: () => pushPage(context, const RouteDetailsScreen()),
      ),
      const SizedBox(height: 11),
      SavedRoute(
        title: 'Office → City Center',
        subtitle: 'Whitefield → City Center',
        buses: '102A, 301',
        onTap: () => pushPage(context, const RouteDetailsScreen()),
      ),
      const SizedBox(height: 23),
      const SectionHeader(title: 'Recent searches', action: 'Clear'),
      const RecentSearch(from: 'Majestic', to: 'Whitefield'),
      const RecentSearch(from: 'City Center', to: 'Airport'),
    ],
  );
}

class AlertsTab extends StatelessWidget {
  const AlertsTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
    children: [
      const PageHeader(title: 'Alerts', icon: Icons.settings_outlined),
      const SizedBox(height: 15),
      const FilterRow(labels: ['All', 'Trip', 'Route', 'Service']),
      const SizedBox(height: 18),
      Text(
        tr(context, 'Today'),
        style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      const AlertCard(
        icon: Icons.notifications_active_outlined,
        color: orange,
        title: 'Stop Reminder',
        body: 'Your stop “Riverside Mall” is up next in 2 min.',
        time: '2 min ago',
      ),
      const SizedBox(height: 9),
      const AlertCard(
        icon: Icons.route_rounded,
        color: violet,
        title: 'Route Update',
        body: 'Bus 301 is now taking a diversion via Old Airport Road.',
        time: '15 min ago',
      ),
      const SizedBox(height: 9),
      const AlertCard(
        icon: Icons.warning_amber_rounded,
        color: orange,
        title: 'Delay Alert',
        body: 'Bus 500D is delayed by approximately 8 minutes.',
        time: '25 min ago',
      ),
      const SizedBox(height: 19),
      Text(
        tr(context, 'Earlier'),
        style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      const AlertCard(
        icon: Icons.check_rounded,
        color: green,
        title: 'Trip Completed',
        body: 'You have reached Whitefield.',
        time: 'Yesterday',
      ),
    ],
  );
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.name,
    required this.identity,
    required this.onProfileChanged,
  });
  final String name;
  final String identity;
  final Future<void> Function() onProfileChanged;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
    children: [
      PageHeader(
        title: 'Profile',
        icon: Icons.settings_outlined,
        onPressed: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.settings),
        ),
      ),
      const SizedBox(height: 16),
      ListTile(
        onTap: () async {
          final updated = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => EditProfileScreen(name: name, identity: identity),
            ),
          );
          if (updated == true) await onProfileChanged();
        },
        contentPadding: EdgeInsets.zero,
        leading: const CircleAvatar(
          radius: 30,
          backgroundColor: lavender,
          child: Icon(Icons.person_rounded, color: violet, size: 34),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        subtitle: identity.isNotEmpty
            ? Text(identity, style: const TextStyle(color: muted, fontSize: 12))
            : null,
        trailing: const Icon(Icons.chevron_right_rounded, color: muted),
      ),
      const SizedBox(height: 21),
      PassCard(
        onTap: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.busPass),
        ),
      ),
      const SizedBox(height: 17),
      ProfileAction(
        icon: Icons.confirmation_number_outlined,
        label: 'My Tickets',
        onTap: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.tickets),
        ),
      ),
      ProfileAction(
        icon: Icons.credit_card_outlined,
        label: 'Payment Methods',
        onTap: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.payments),
        ),
      ),
      ProfileAction(
        icon: Icons.history_rounded,
        label: 'Travel History',
        onTap: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.history),
        ),
      ),
      ProfileAction(
        icon: Icons.settings_outlined,
        label: 'App Settings',
        onTap: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.settings),
        ),
      ),
      const LanguageAction(),
      ProfileAction(
        icon: Icons.help_outline_rounded,
        label: 'Help & Support',
        onTap: () => pushPage(
          context,
          const ProfileFeatureScreen(section: ProfileSection.help),
        ),
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_logged_in', false);
          if (context.mounted) replacePage(context, const WelcomeScreen());
        },
        icon: const Icon(Icons.logout_rounded),
        label: Text(tr(context, 'Sign out')),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          foregroundColor: Colors.red.shade700,
          side: BorderSide(color: Colors.red.shade200),
        ),
      ),
    ],
  );
}

enum ProfileSection { tickets, payments, history, settings, help, busPass }

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.name,
    required this.identity,
  });
  final String name;
  final String identity;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController identityController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    identityController = TextEditingController(text: widget.identity);
  }

  @override
  void dispose() {
    nameController.dispose();
    identityController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('user_name', nameController.text.trim());
    await preferences.setString(
      'user_identity',
      identityController.text.trim(),
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => InnerScaffold(
    title: 'Edit Profile',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 46,
            backgroundColor: lavender,
            child: Icon(Icons.person_rounded, color: violet, size: 52),
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: formKey,
          child: Column(
            children: [
              AppField(
                controller: nameController,
                label: 'Full name',
                hint: 'Enter your full name',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 16),
              AppField(
                controller: identityController,
                label: 'Email or mobile number',
                hint: 'Enter email or mobile number',
                icon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Save Changes', onPressed: save),
            ],
          ),
        ),
      ],
    ),
  );
}

class ProfileFeatureScreen extends StatefulWidget {
  const ProfileFeatureScreen({super.key, required this.section});
  final ProfileSection section;

  @override
  State<ProfileFeatureScreen> createState() => _ProfileFeatureScreenState();
}

class _ProfileFeatureScreenState extends State<ProfileFeatureScreen> {
  final issueController = TextEditingController();
  bool notifications = true;
  bool liveLocation = true;
  bool tripReminders = true;
  bool extraCardAdded = false;
  String extraCardLastFour = '';
  String preferredPaymentApp = '';

  String get title => switch (widget.section) {
    ProfileSection.tickets => 'My Tickets',
    ProfileSection.payments => 'Payment Methods',
    ProfileSection.history => 'Travel History',
    ProfileSection.settings => 'App Settings',
    ProfileSection.help => 'Help & Support',
    ProfileSection.busPass => 'Bus Pass Details',
  };

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      notifications = preferences.getBool('notifications_enabled') ?? true;
      liveLocation = preferences.getBool('live_location_enabled') ?? true;
      tripReminders = preferences.getBool('trip_reminders_enabled') ?? true;
      extraCardLastFour = preferences.getString('payment_last_four') ?? '';
      extraCardAdded = extraCardLastFour.length == 4;
      preferredPaymentApp =
          preferences.getString('preferred_payment_app') ?? '';
    });
  }

  Future<void> saveSetting(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(key, value);
  }

  @override
  void dispose() {
    issueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InnerScaffold(
    title: title,
    child: switch (widget.section) {
      ProfileSection.tickets => ticketsView(),
      ProfileSection.payments => paymentsView(),
      ProfileSection.history => historyView(),
      ProfileSection.settings => settingsView(),
      ProfileSection.help => helpView(),
      ProfileSection.busPass => busPassView(),
    },
  );

  Widget ticketsView() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
    children: [
      _FeatureCard(
        icon: Icons.directions_bus_rounded,
        title: 'B-24 · Majestic → Whitefield',
        subtitle: 'Today · 10:30 AM · Seat 12A',
        badge: 'Active',
        onTap: () => showTicketDetails('B-24', 'Majestic → Whitefield'),
      ),
      const SizedBox(height: 12),
      _FeatureCard(
        icon: Icons.directions_bus_rounded,
        title: '500D · Airport → City Center',
        subtitle: '18 Nov 2026 · 6:45 PM · Seat 08',
        badge: 'Upcoming',
        onTap: () => showTicketDetails('500D', 'Airport → City Center'),
      ),
    ],
  );

  Future<void> showTicketDetails(String bus, String route) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, 'Ticket Details')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(bus, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(localizedValue(dialogContext, route)),
            const SizedBox(height: 14),
            SizedBox(
              height: 58,
              width: double.infinity,
              child: CustomPaint(painter: const BarcodePainter()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr(dialogContext, 'Close')),
          ),
        ],
      ),
    );
  }

  Widget paymentsView() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
    children: [
      _FeatureCard(
        icon: Icons.credit_card_rounded,
        title: 'Visa ···· 4242',
        subtitle: 'Default payment method',
        badge: 'Default',
        onTap: () => notice(context, tr(context, 'Payment method selected.')),
      ),
      if (extraCardAdded) ...[
        const SizedBox(height: 12),
        _FeatureCard(
          icon: Icons.credit_card_rounded,
          title: 'Card ···· $extraCardLastFour',
          subtitle: 'Secondary payment method',
          onTap: () => notice(context, tr(context, 'Payment method selected.')),
        ),
      ],
      const SizedBox(height: 24),
      Text(
        tr(context, 'Quick payment apps'),
        style: const TextStyle(
          color: navy,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 10),
      PaymentAppTile(
        name: 'Google Pay',
        shortName: 'G',
        color: const Color(0xFF4285F4),
        selected: preferredPaymentApp == 'Google Pay',
        onTap: () => selectPaymentApp('Google Pay'),
      ),
      const SizedBox(height: 10),
      PaymentAppTile(
        name: 'PhonePe',
        shortName: 'पे',
        color: const Color(0xFF5F259F),
        selected: preferredPaymentApp == 'PhonePe',
        onTap: () => selectPaymentApp('PhonePe'),
      ),
      const SizedBox(height: 22),
      PrimaryButton(label: 'Add Payment Method', onPressed: addPaymentMethod),
    ],
  );

  Future<void> selectPaymentApp(String app) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('preferred_payment_app', app);
    if (!mounted) return;
    setState(() => preferredPaymentApp = app);
    notice(context, '$app ${tr(context, 'Selected')}');
  }

  Future<void> addPaymentMethod() async {
    final name = TextEditingController();
    final digits = TextEditingController();
    final form = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, 'Add Payment Method')),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: InputDecoration(
                  labelText: tr(dialogContext, 'Cardholder name'),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? tr(dialogContext, 'Required')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: digits,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  labelText: tr(dialogContext, 'Last four digits'),
                ),
                validator: (value) => value?.length == 4
                    ? null
                    : tr(dialogContext, 'Enter four digits'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr(dialogContext, 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: Text(tr(dialogContext, 'Save Card')),
          ),
        ],
      ),
    );
    final savedDigits = digits.text;
    name.dispose();
    digits.dispose();
    if (saved == true && mounted) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('payment_last_four', savedDigits);
      if (!mounted) return;
      setState(() {
        extraCardAdded = true;
        extraCardLastFour = savedDigits;
      });
      notice(context, tr(context, 'Payment method added.'));
    }
  }

  Widget historyView() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
    children: [
      _FeatureCard(
        icon: Icons.check_circle_outline_rounded,
        title: 'Majestic → Whitefield',
        subtitle: '8 Nov 2026 · B-24 · ₹35',
        badge: 'Completed',
        onTap: () => notice(context, tr(context, 'Trip details opened.')),
      ),
      const SizedBox(height: 12),
      _FeatureCard(
        icon: Icons.check_circle_outline_rounded,
        title: 'City Center → Airport',
        subtitle: '4 Nov 2026 · 500D · ₹120',
        badge: 'Completed',
        onTap: () => notice(context, tr(context, 'Trip details opened.')),
      ),
    ],
  );

  Widget settingsView() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
    children: [
      _SettingSwitch(
        icon: Icons.notifications_outlined,
        title: 'Notifications',
        value: notifications,
        onChanged: (value) {
          setState(() => notifications = value);
          saveSetting('notifications_enabled', value);
        },
      ),
      _SettingSwitch(
        icon: Icons.location_on_outlined,
        title: 'Live Location',
        value: liveLocation,
        onChanged: (value) {
          setState(() => liveLocation = value);
          saveSetting('live_location_enabled', value);
        },
      ),
      _SettingSwitch(
        icon: Icons.alarm_rounded,
        title: 'Trip Reminders',
        value: tripReminders,
        onChanged: (value) {
          setState(() => tripReminders = value);
          saveSetting('trip_reminders_enabled', value);
        },
      ),
      const SizedBox(height: 10),
      const LanguageAction(),
    ],
  );

  Widget helpView() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
    children: [
      Text(
        tr(context, 'Frequently Asked Questions'),
        style: const TextStyle(
          color: navy,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 10),
      _FaqTile(
        question: 'How does live tracking work?',
        answer:
            'Live tracking uses the latest available bus location and route updates.',
      ),
      _FaqTile(
        question: 'Where can I use my bus pass?',
        answer:
            'Your active pass can be used on the city routes shown on the pass.',
      ),
      const SizedBox(height: 22),
      TextField(
        controller: issueController,
        minLines: 4,
        maxLines: 6,
        decoration: InputDecoration(
          labelText: tr(context, 'Report an Issue'),
          hintText: tr(context, 'Describe your issue'),
          alignLabelWithHint: true,
          prefixIcon: const Padding(
            padding: EdgeInsets.only(bottom: 72),
            child: Icon(Icons.support_agent_rounded, color: violet),
          ),
        ),
      ),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Submit',
        onPressed: () {
          if (issueController.text.trim().isEmpty) {
            notice(context, tr(context, 'Describe your issue'));
            return;
          }
          issueController.clear();
          notice(context, tr(context, 'Issue submitted.'));
        },
      ),
    ],
  );

  Widget busPassView() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
    children: [
      const PassCard(),
      const SizedBox(height: 18),
      _FeatureCard(
        icon: Icons.calendar_month_outlined,
        title: 'Monthly · All City Routes',
        subtitle: 'Valid until 30 Nov 2026',
        badge: 'Active',
        onTap: () {},
      ),
      const SizedBox(height: 22),
      PrimaryButton(
        label: 'Renew Pass',
        onPressed: () =>
            notice(context, tr(context, 'Pass renewal request submitted.')),
      ),
    ],
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .94),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            IconBox(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedValue(context, title),
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizedValue(context, subtitle),
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (badge != null) StatusChip(label: badge!),
            const SizedBox(width: 3),
            const Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      ),
    ),
  );
}

class PaymentAppTile extends StatelessWidget {
  const PaymentAppTile({
    super.key,
    required this.name,
    required this.shortName,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final String shortName;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .94),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Text(
                shortName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (selected)
              StatusChip(label: tr(context, 'Selected'), color: green)
            else
              const Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      ),
    ),
  );
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    secondary: Icon(icon, color: violet),
    title: Text(
      tr(context, title),
      style: const TextStyle(color: navy, fontWeight: FontWeight.w700),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
  );
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text(
      tr(context, question),
      style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
    ),
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(
          tr(context, answer),
          style: const TextStyle(color: muted, height: 1.45),
        ),
      ),
    ],
  );
}

class RouteStop {
  const RouteStop({required this.name, required this.time});
  final String name;
  final String time;
}

const defaultRouteStops = <RouteStop>[
  RouteStop(name: 'Airport', time: '10:00 AM'),
  RouteStop(name: 'HAL Main Gate', time: '10:06 AM'),
  RouteStop(name: 'Indiranagar', time: '10:12 AM'),
  RouteStop(name: 'Riverside Mall', time: '10:18 AM'),
  RouteStop(name: 'Domlur', time: '10:22 AM'),
  RouteStop(name: 'City Center', time: '10:42 AM'),
];

class KsrtcRouteCatalog {
  static final _bengaluruTumakuru = _routeStops([
    'Kempegowda Bus Station',
    'Navarang Theatre',
    'Yeshwanthpura',
    'Goraguntepalya',
    'Peenya',
    'Jalahalli Metro Station',
    'T Dasarahalli',
    'Hesaraghatta Cross',
    'Deepak Factory',
    'Jindal',
    'Anchepalya',
    'Madanayakanahalli',
    'Dasanapura (Towards Nelamangala)',
    'Arishinakunte',
    'Sondekoppa Cross Nelamangala',
    'Nelamangala (KSRTC)',
    'Nelamangala Bypass (KSRTC)',
    'KBD Factory',
    'Bommanahalli',
    'Budihal Gate',
    'Thonachinakuppe',
    'T. Begur',
    'Dodderi Tumkur Road',
    'Kuluvanahalli Tumkur Road',
    'Indiranagara Tumkur Road',
    'Billinakote',
    'Yedehalli Dabasapete',
    'Sompura Tumkur Road',
    'Dabasapete KSRTC Bus Stop',
    'Nandihalli',
    'Chikkahalli',
    'Hirehalli',
    'Pandithanahalli-1',
    'Pandithanahalli-2',
    'Manchakalkuppe',
    'Kyathsandra Railway Station',
    'Kyathsandra',
    'Tumkur Bus Stand',
  ]);

  static List<RouteStop> _routeStops(List<String> names) => [
    for (var i = 0; i < names.length; i++)
      RouteStop(name: names[i], time: _timeForStop(i)),
  ];

  static String _timeForStop(int index) {
    final totalMinutes = 10 * 60 + index * 3;
    final hour = (totalMinutes ~/ 60) % 24;
    final minute = totalMinutes % 60;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
  }

  static List<RouteStop>? stopsFor(String from, String to) {
    final fromKey = _normalise(from);
    final toKey = _normalise(to);
    final stops = _bengaluruTumakuru;
    final start = _findIndex(stops, fromKey, isFrom: true);
    final end = _findIndex(stops, toKey, isFrom: false);
    if (start == null || end == null || start == end) return null;
    if (start < end) return stops.sublist(start, end + 1);
    return stops.sublist(end, start + 1).reversed.toList();
  }

  static int? _findIndex(
    List<RouteStop> stops,
    String value, {
    required bool isFrom,
  }) {
    if (value.isEmpty) return null;
    final aliases = isFrom
        ? {'majestic', 'kempegowda', 'bengaluru', 'bangalore'}
        : {'tumkur', 'tumakuru', 'tumkurbusstand'};
    if (aliases.contains(value)) return isFrom ? 0 : stops.length - 1;
    for (var i = 0; i < stops.length; i++) {
      final stopKey = _normalise(stops[i].name);
      if (stopKey == value ||
          stopKey.contains(value) ||
          value.contains(stopKey)) {
        return i;
      }
    }
    return null;
  }

  static String _normalise(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static List<String> suggestionsFor(String query) {
    final value = _normalise(query);
    if (value.isEmpty) return const [];
    const expressStops = {
      'Majestic',
      'Navarang Theatre',
      'Yeshwanthpura',
      'Goraguntepalya',
      'Peenya',
      'Jalahalli Metro Station',
      'Nelamangala (KSRTC)',
      'KBD Factory',
      'Dabasapete KSRTC Bus Stop',
      'Kyathsandra',
      'Tumkur Bus Stand',
      'Hebbal Flyover',
      'Mekhri Circle Flyover',
      'Yeshwanthpur Flyover',
      'KR Puram Flyover',
      'Tin Factory Flyover',
      'Marathahalli Flyover',
      'Silk Board Flyover',
      'Electronic City Flyover',
      'Dairy Circle Flyover',
    };
    final seen = <String>{};
    return ['Majestic', ...expressStops]
        .where(
          (name) =>
              _normalise(name).contains(value) && seen.add(_normalise(name)),
        )
        .take(6)
        .toList();
  }
}

class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({super.key, required this.from, required this.to});
  final String from;
  final String to;
  @override
  Widget build(BuildContext context) {
    final stops = KsrtcRouteCatalog.stopsFor(from, to);
    final stopMeta = stops == null
        ? '28 stops · 42 min'
        : '${stops.length} stops · 42 min';
    return InnerScaffold(
      title: 'Search Results',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: card(shadow: true),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: violet),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$from → $to',
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        tr(context, 'Today, 10:30 AM'),
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const FilterRow(
            labels: ['All Buses', 'Direct', 'Faster', 'Less Crowded'],
          ),
          const SizedBox(height: 13),
          BusResult(
            bus: 'B-24',
            route: '$from → $to',
            meta: stopMeta,
            eta: '6 min',
            stops: stops,
          ),
          const SizedBox(height: 10),
          BusResult(
            bus: '102A',
            route: '$from → KR Puram',
            meta: '24 stops · 38 min',
            eta: '8 min',
            stops: stops,
          ),
          const SizedBox(height: 10),
          BusResult(
            bus: '301',
            route: 'City Center → $to',
            meta: '32 stops · 50 min',
            eta: '12 min',
            stops: stops,
          ),
          const SizedBox(height: 10),
          BusResult(
            bus: '500D',
            route: 'Airport → $to',
            meta: '18 stops · 46 min',
            eta: '15 min',
            stops: stops,
          ),
        ],
      ),
    );
  }
}

class LiveTrackingScreen extends StatelessWidget {
  const LiveTrackingScreen({super.key});
  @override
  Widget build(BuildContext context) => InnerScaffold(
    title: 'Live Tracking',
    trailing: Icons.share_outlined,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
      children: [
        const BusSummary(),
        const SizedBox(height: 12),
        const MapPanel(height: 340, route: true),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'ETA',
                value: '6 min',
                icon: Icons.schedule_rounded,
              ),
            ),
            SizedBox(width: 9),
            Expanded(
              child: StatCard(
                label: 'Next Stop',
                value: 'Riverside Mall',
                icon: Icons.location_on_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const MiniStats(),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'View Full Route',
          onPressed: () => pushPage(context, const RouteDetailsScreen()),
        ),
      ],
    ),
  );
}

class RouteDetailsScreen extends StatelessWidget {
  const RouteDetailsScreen({
    super.key,
    this.stops = defaultRouteStops,
    this.bus = '500D',
    this.routeName = 'Airport → City Center',
  });
  final List<RouteStop> stops;
  final String bus;
  final String routeName;
  @override
  Widget build(BuildContext context) => InnerScaffold(
    title: 'Route Details',
    trailing: Icons.favorite_border_rounded,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: card(shadow: true),
          child: Column(
            children: [
              BusSummaryContent(bus: bus, route: routeName),
              const SizedBox(height: 13),
              const MiniStats(),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Segmented(first: 'Stops', second: 'Timings'),
        const SizedBox(height: 16),
        for (var i = 0; i < stops.length; i++)
          TimelineStop(
            name: stops[i].name,
            time: stops[i].time,
            first: i == 0,
            last: i == stops.length - 1,
            current: i == 3,
          ),
      ],
    ),
  );
}

class InnerScaffold extends StatelessWidget {
  const InnerScaffold({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });
  final String title;
  final Widget child;
  final IconData? trailing;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: GandaberundaBackground(
      opacity: .065,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 3),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: Text(
                      tr(context, title),
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  if (trailing != null)
                    IconButton(onPressed: () {}, icon: Icon(trailing)),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: null,
    onPressed: () => showSosDialog(context),
    backgroundColor: const Color(0xFFD71920),
    foregroundColor: Colors.white,
    elevation: 8,
    icon: const Icon(Icons.sos_rounded, size: 25),
    label: const Text(
      'SOS',
      style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1),
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  );
}

Future<void> showSosDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const CircleAvatar(
        radius: 30,
        backgroundColor: Color(0xFFFFE6E7),
        child: Icon(Icons.sos_rounded, color: Color(0xFFD71920), size: 34),
      ),
      title: Text(
        tr(dialogContext, 'Emergency SOS'),
        textAlign: TextAlign.center,
        style: const TextStyle(color: navy, fontWeight: FontWeight.w900),
      ),
      content: Text(
        tr(
          dialogContext,
          'Use this only in an emergency. Do you want to call 112 now?',
        ),
        textAlign: TextAlign.center,
        style: const TextStyle(color: muted, height: 1.45),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(tr(dialogContext, 'Cancel')),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(dialogContext, true),
          icon: const Icon(Icons.call_rounded),
          label: Text(tr(dialogContext, 'Call 112')),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD71920),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  var launched = false;
  try {
    launched = await launchUrl(
      Uri(scheme: 'tel', path: '112'),
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    launched = false;
  }

  if (!launched && context.mounted) {
    notice(
      context,
      tr(context, 'Emergency calling is not supported on this device.'),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [violet, violetDark]),
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x407427F4),
          blurRadius: 16,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            tr(context, label),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(width: 7),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    ),
  );
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 52, this.onDark = false});
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .08),
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: onDark ? Colors.black26 : const Color(0x287427F4),
          blurRadius: size * .22,
          offset: Offset(0, size * .08),
        ),
      ],
    ),
    child: Image.asset('assets/images/ksrtc-logo.png', fit: BoxFit.contain),
  );
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const AppLogo(size: 56),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, "Where's My Bus"),
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
                fontSize: 22,
              ),
            ),
            Text(
              tr(context, 'BUS TRACKING & TRAVEL COMPANION'),
              style: const TextStyle(
                color: muted,
                fontSize: 9,
                letterSpacing: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      const LanguageButton(),
    ],
  );
}

class AuthTab extends StatelessWidget {
  const AuthTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        gradient: selected
            ? const LinearGradient(colors: [violet, violetDark])
            : null,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        tr(context, label),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: selected ? Colors.white : navy,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
  });
  final TextEditingController? controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    obscureText: obscure,
    validator: (value) {
      if (value == null || value.trim().isEmpty) {
        return '${tr(context, label)} ${LanguageScope.codeOf(context) == 'en'
            ? 'is required'
            : LanguageScope.codeOf(context) == 'kn'
            ? 'ಅಗತ್ಯವಿದೆ'
            : 'आवश्यक है'}';
      }
      if (label == 'Password' && value.length < 6) {
        return LanguageScope.codeOf(context) == 'kn'
            ? 'ಪಾಸ್‌ವರ್ಡ್ ಕನಿಷ್ಠ 6 ಅಕ್ಷರಗಳಿರಬೇಕು'
            : LanguageScope.codeOf(context) == 'hi'
            ? 'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए'
            : 'Password must be at least 6 characters';
      }
      return null;
    },
    decoration: InputDecoration(
      labelText: tr(context, label),
      hintText: tr(context, hint),
      prefixIcon: Icon(icon, color: violet),
      suffixIcon: suffix,
    ),
  );
}

class AuthSwitch extends StatelessWidget {
  const AuthSwitch({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });
  final String prompt;
  final String action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      Text('${tr(context, prompt)} ', style: const TextStyle(color: muted)),
      GestureDetector(
        onTap: onTap,
        child: Text(
          tr(context, action),
          style: const TextStyle(color: violet, fontWeight: FontWeight.w800),
        ),
      ),
    ],
  );
}

class SocialButton extends StatelessWidget {
  const SocialButton({super.key, this.label, this.icon});
  final String? label;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 58,
    height: 48,
    decoration: card(),
    alignment: Alignment.center,
    child: icon == null
        ? Text(
            label!,
            style: const TextStyle(
              color: violet,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          )
        : Icon(icon, color: navy),
  );
}

class Tag extends StatelessWidget {
  const Tag({super.key, required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white24),
    ),
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 15),
        const SizedBox(width: 5),
        Text(
          tr(context, label),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.icon,
    this.onPressed,
  });
  final String title;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          tr(context, title),
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w900,
            fontSize: 23,
          ),
        ),
      ),
      IconButton.filledTonal(
        onPressed: onPressed ?? () => notice(context, tr(context, title)),
        icon: Icon(icon),
      ),
    ],
  );
}

class LocationField extends StatefulWidget {
  const LocationField({
    super.key,
    required this.controller,
    required this.label,
    required this.color,
  });
  final TextEditingController controller;
  final String label;
  final Color color;
  @override
  State<LocationField> createState() => _LocationFieldState();
}

class _LocationFieldState extends State<LocationField> {
  bool showSuggestions = false;
  @override
  Widget build(BuildContext context) {
    final suggestions = KsrtcRouteCatalog.suggestionsFor(
      widget.controller.text,
    );
    return Column(
      children: [
        TextField(
          controller: widget.controller,
          onChanged: (_) => setState(() => showSuggestions = true),
          onTap: () => setState(() => showSuggestions = true),
          decoration: InputDecoration(
            labelText: tr(context, widget.label),
            prefixIcon: Icon(Icons.location_on_outlined, color: widget.color),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
        if (showSuggestions && suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Color(0x22000000), blurRadius: 8),
              ],
            ),
            child: Column(
              children: [
                for (final suggestion in suggestions)
                  ListTile(
                    dense: true,
                    leading: Text(
                      suggestion
                          .substring(
                            0,
                            suggestion.length >= 3 ? 3 : suggestion.length,
                          )
                          .toUpperCase(),
                      style: TextStyle(
                        color: widget.color,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    title: Text(
                      suggestion,
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () {
                      widget.controller.text = suggestion;
                      setState(() => showSuggestions = false);
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .9),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 7),
            Text(
              tr(context, label),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                height: 1.05,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, required this.action});
  final String title;
  final String action;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          tr(context, title),
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ),
      Text(
        tr(context, action),
        style: const TextStyle(
          color: violet,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    ],
  );
}

class PopularRoute extends StatelessWidget {
  const PopularRoute({
    super.key,
    required this.bus,
    required this.from,
    required this.to,
  });
  final String bus;
  final String from;
  final String to;
  @override
  Widget build(BuildContext context) => Container(
    width: 145,
    margin: const EdgeInsets.only(right: 10),
    padding: const EdgeInsets.all(13),
    decoration: card(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.directions_bus_rounded, color: violet, size: 18),
            const SizedBox(width: 5),
            Text(
              bus,
              style: const TextStyle(color: navy, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const Spacer(),
        Text(
          '${localizedValue(context, from)} →\n${localizedValue(context, to)}',
          style: const TextStyle(color: navy, fontSize: 12),
        ),
      ],
    ),
  );
}

class IconBox extends StatelessWidget {
  const IconBox({super.key, this.icon = Icons.directions_bus_rounded});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 47,
    height: 47,
    decoration: BoxDecoration(
      color: lavender,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: violet, size: 26),
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, this.color = green});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      localizedValue(context, label),
      style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 10),
    ),
  );
}

class BusSummary extends StatelessWidget {
  const BusSummary({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .94),
    borderRadius: BorderRadius.circular(19),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: const Padding(
        padding: EdgeInsets.all(14),
        child: BusSummaryContent(),
      ),
    ),
  );
}

class BusSummaryContent extends StatelessWidget {
  const BusSummaryContent({
    super.key,
    this.bus = '500D',
    this.route = 'Airport → City Center',
  });
  final String bus;
  final String route;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const IconBox(),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bus $bus',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
            Text(
              localizedValue(context, route),
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ),
      const StatusChip(label: 'Live'),
    ],
  );
}

class Segmented extends StatefulWidget {
  const Segmented({
    super.key,
    required this.first,
    required this.second,
    this.onChanged,
  });
  final String first;
  final String second;
  final ValueChanged<bool>? onChanged;
  @override
  State<Segmented> createState() => _SegmentedState();
}

class _SegmentedState extends State<Segmented> {
  bool first = true;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xFFE9E4F4),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        Expanded(child: segment(widget.first, first, true)),
        Expanded(child: segment(widget.second, !first, false)),
      ],
    ),
  );
  Widget segment(String label, bool selected, bool value) => InkWell(
    onTap: () {
      setState(() => first = value);
      widget.onChanged?.call(value);
    },
    borderRadius: BorderRadius.circular(12),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: selected ? violet : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tr(context, label),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: selected ? Colors.white : navy,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    ),
  );
}

class NearbyBus extends StatelessWidget {
  const NearbyBus({
    super.key,
    required this.bus,
    required this.stop,
    required this.eta,
  });
  final String bus;
  final String stop;
  final String eta;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: card(),
    child: Row(
      children: [
        const IconBox(),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bus,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '${tr(context, 'at')} ${localizedValue(context, stop)}',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
        StatusChip(label: eta),
      ],
    ),
  );
}

class SavedRoute extends StatelessWidget {
  const SavedRoute({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buses,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final String buses;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .93),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.star_rounded, color: violet),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedValue(context, title),
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    localizedValue(context, subtitle),
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                  Text(
                    buses,
                    style: const TextStyle(
                      color: violet,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.more_vert_rounded, color: muted),
          ],
        ),
      ),
    ),
  );
}

class RecentSearch extends StatelessWidget {
  const RecentSearch({super.key, required this.from, required this.to});
  final String from;
  final String to;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const CircleAvatar(
      backgroundColor: lavender,
      child: Icon(Icons.history_rounded, color: violet),
    ),
    title: Text(
      '${localizedValue(context, from)} → ${localizedValue(context, to)}',
      style: const TextStyle(color: navy, fontWeight: FontWeight.w700),
    ),
    trailing: const Icon(Icons.chevron_right_rounded),
  );
}

class FilterRow extends StatelessWidget {
  const FilterRow({super.key, required this.labels});
  final List<String> labels;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: i == 0 ? violet : Colors.white70,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: i == 0 ? violet : const Color(0xFFD9D2E8),
              ),
            ),
            child: Text(
              tr(context, labels[i]),
              style: TextStyle(
                color: i == 0 ? Colors.white : navy,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
      ],
    ),
  );
}

class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.time,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String time;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: card(),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: color.withValues(alpha: .13),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(context, title),
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                tr(context, body),
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        Text(
          tr(context, time),
          style: const TextStyle(color: muted, fontSize: 9),
        ),
      ],
    ),
  );
}

class PassCard extends StatelessWidget {
  const PassCard({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [violet, violetDark]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3B7427F4),
              blurRadius: 22,
              offset: Offset(0, 11),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.confirmation_number_outlined,
                  color: Colors.white,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, 'Bus Pass'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        tr(context, 'Monthly · All City Routes'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusChip(label: 'Active'),
              ],
            ),
            const SizedBox(height: 15),
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
              ),
              child: CustomPaint(painter: BarcodePainter()),
            ),
          ],
        ),
      ),
    ),
  );
}

class ProfileAction extends StatelessWidget {
  const ProfileAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: violet),
    title: Text(
      tr(context, label),
      style: const TextStyle(color: navy, fontWeight: FontWeight.w700),
    ),
    trailing: const Icon(Icons.chevron_right_rounded, color: muted),
  );
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: LanguageStore.selected,
    builder: (context, language, child) => OutlinedButton.icon(
      onPressed: () => showLanguagePicker(context),
      icon: const Icon(Icons.translate_rounded, size: 17),
      label: Text(
        LanguageStore.shortLabels[language]!,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: violet,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        minimumSize: const Size(0, 38),
        side: const BorderSide(color: Color(0xFFD8CCF0)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
  );
}

class LanguageAction extends StatelessWidget {
  const LanguageAction({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: LanguageStore.selected,
    builder: (context, language, child) => ListTile(
      onTap: () => showLanguagePicker(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: const Icon(Icons.translate_rounded, color: violet),
      title: Text(
        tr(context, 'Language'),
        style: const TextStyle(color: navy, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        LanguageStore.labels[language]!,
        style: const TextStyle(color: muted, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: muted),
    ),
  );
}

Future<void> showLanguagePicker(BuildContext context) async {
  final chosen = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: canvas,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      contentPadding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      title: Text(
        tr(dialogContext, 'Select language'),
        style: const TextStyle(
          color: navy,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(dialogContext, 'Choose your preferred app language'),
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            for (final entry in LanguageStore.labels.entries)
              ValueListenableBuilder<String>(
                valueListenable: LanguageStore.selected,
                builder: (context, selected, child) => ListTile(
                  onTap: () => Navigator.pop(dialogContext, entry.key),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: CircleAvatar(
                    backgroundColor: selected == entry.key ? violet : lavender,
                    child: Text(
                      entry.key.toUpperCase(),
                      style: TextStyle(
                        color: selected == entry.key ? Colors.white : violet,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  title: Text(
                    entry.value,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  trailing: selected == entry.key
                      ? const Icon(Icons.check_circle_rounded, color: violet)
                      : const Icon(
                          Icons.circle_outlined,
                          color: Color(0xFFC9C1D8),
                        ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  if (chosen != null) {
    await LanguageStore.select(chosen);
  }
}

class BusResult extends StatelessWidget {
  const BusResult({
    super.key,
    required this.bus,
    required this.route,
    required this.meta,
    required this.eta,
    this.stops,
  });
  final String bus;
  final String route;
  final String meta;
  final String eta;
  final List<RouteStop>? stops;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .94),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: () => pushPage(
        context,
        RouteDetailsScreen(
          stops: stops ?? defaultRouteStops,
          bus: bus,
          routeName: route,
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            const IconBox(),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        bus,
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const StatusChip(label: 'Live'),
                    ],
                  ),
                  Text(
                    localizedValue(context, route),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                  Text(
                    localizedValue(context, meta),
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tr(context, 'ETA'),
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
                Text(
                  localizedValue(context, eta),
                  style: const TextStyle(
                    color: violet,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: card(),
    child: Row(
      children: [
        Icon(icon, color: violet),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(context, label),
                style: const TextStyle(color: muted, fontSize: 10),
              ),
              Text(
                localizedValue(context, value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MiniStats extends StatelessWidget {
  const MiniStats({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: card(),
    child: const Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        MiniStat(icon: Icons.pin_drop_outlined, value: '12 Stops'),
        MiniStat(icon: Icons.route_outlined, value: '28 km'),
        MiniStat(icon: Icons.schedule_rounded, value: '~42 min'),
      ],
    ),
  );
}

class MiniStat extends StatelessWidget {
  const MiniStat({super.key, required this.icon, required this.value});
  final IconData icon;
  final String value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: violet, size: 17),
      const SizedBox(width: 4),
      Text(
        localizedValue(context, value),
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    ],
  );
}

class TimelineStop extends StatelessWidget {
  const TimelineStop({
    super.key,
    required this.name,
    required this.time,
    required this.first,
    required this.last,
    required this.current,
  });
  final String name;
  final String time;
  final bool first;
  final bool last;
  final bool current;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: Row(
      children: [
        SizedBox(
          width: 26,
          child: Column(
            children: [
              if (!first)
                Expanded(
                  child: Container(
                    width: 2,
                    color: violet.withValues(alpha: .45),
                  ),
                )
              else
                const Spacer(),
              Container(
                width: current ? 16 : 12,
                height: current ? 16 : 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current || first || last ? violet : Colors.white,
                  border: Border.all(color: violet, width: 2),
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    color: violet.withValues(alpha: .45),
                  ),
                )
              else
                const Spacer(),
            ],
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Container(
            padding: current
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                : EdgeInsets.zero,
            decoration: current
                ? BoxDecoration(
                    color: lavender,
                    borderRadius: BorderRadius.circular(12),
                  )
                : null,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizedValue(context, name),
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (current)
                        Text(
                          tr(context, 'Next Stop'),
                          style: const TextStyle(
                            color: violet,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: current ? violet : navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class MapPanel extends StatefulWidget {
  const MapPanel({super.key, required this.height, this.route = false});
  final double height;
  final bool route;

  @override
  State<MapPanel> createState() => _MapPanelState();
}

class _MapPanelState extends State<MapPanel> {
  static const cityCenter = LatLng(12.9716, 77.5946);
  static const airport = LatLng(13.1986, 77.7066);
  static const indiranagar = LatLng(12.9784, 77.6408);
  static const whitefield = LatLng(12.9698, 77.7500);
  static const majestic = LatLng(12.9779, 77.5727);
  GoogleMapController? controller;
  Position? currentPosition;
  StreamSubscription<Position>? positionSubscription;

  @override
  void initState() {
    super.initState();
    requestLiveLocation();
  }

  Future<void> requestLiveLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() => currentPosition = position);
      await recenter();
      positionSubscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).listen((updatedPosition) {
            if (mounted) setState(() => currentPosition = updatedPosition);
          });
    } catch (_) {
      // The map remains usable if the user declines location access.
    }
  }

  CameraPosition get initialCamera => CameraPosition(
    target: widget.route ? const LatLng(13.075, 77.650) : cityCenter,
    zoom: widget.route ? 10.6 : 11.7,
  );

  Set<Marker> markers(BuildContext context) => widget.route
      ? {
          Marker(
            markerId: const MarkerId('airport'),
            position: airport,
            infoWindow: InfoWindow(title: tr(context, 'Airport')),
          ),
          Marker(
            markerId: const MarkerId('bus-500d'),
            position: indiranagar,
            infoWindow: InfoWindow(
              title: 'Bus 500D',
              snippet: tr(context, 'Live'),
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueViolet,
            ),
          ),
          Marker(
            markerId: const MarkerId('city-center'),
            position: cityCenter,
            infoWindow: InfoWindow(title: tr(context, 'City Center')),
          ),
        }
      : {
          const Marker(
            markerId: MarkerId('majestic'),
            position: majestic,
            infoWindow: InfoWindow(title: 'Majestic Bus Station'),
          ),
          Marker(
            markerId: const MarkerId('bus-b24'),
            position: const LatLng(12.9865, 77.6150),
            infoWindow: InfoWindow(
              title: 'Bus B-24',
              snippet: localizedValue(context, '3 min'),
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueViolet,
            ),
          ),
          Marker(
            markerId: const MarkerId('bus-301'),
            position: const LatLng(12.9562, 77.6388),
            infoWindow: InfoWindow(
              title: 'Bus 301',
              snippet: localizedValue(context, '6 min'),
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueViolet,
            ),
          ),
          const Marker(
            markerId: MarkerId('whitefield'),
            position: whitefield,
            infoWindow: InfoWindow(title: 'Whitefield'),
          ),
        };

  Set<Polyline> get polylines => widget.route
      ? {
          const Polyline(
            polylineId: PolylineId('airport-city-route'),
            color: violet,
            width: 6,
            points: [
              airport,
              LatLng(13.1450, 77.6450),
              LatLng(13.0358, 77.5970),
              indiranagar,
              cityCenter,
            ],
          ),
        }
      : const {};

  Future<void> recenter() async {
    final position = currentPosition;
    if (position == null) {
      await requestLiveLocation();
      return;
    }
    await controller?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        15.5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    height: widget.height,
    decoration: card(shadow: true),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: initialCamera,
            onMapCreated: (mapController) {
              controller = mapController;
              if (currentPosition != null) recenter();
            },
            markers: markers(context),
            polylines: polylines,
            mapType: MapType.normal,
            trafficEnabled: true,
            buildingsEnabled: true,
            compassEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            myLocationEnabled: currentPosition != null,
            myLocationButtonEnabled: false,
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 4,
              child: IconButton(
                onPressed: recenter,
                tooltip: tr(context, 'Recenter map'),
                icon: const Icon(Icons.my_location_rounded, color: violet),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  void dispose() {
    positionSubscription?.cancel();
    controller?.dispose();
    super.dispose();
  }
}

class MapBus extends StatelessWidget {
  const MapBus({super.key, this.big = false});
  final bool big;
  @override
  Widget build(BuildContext context) => Container(
    width: big ? 52 : 38,
    height: big ? 52 : 38,
    decoration: BoxDecoration(
      color: violet,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x557427F4), blurRadius: 10)],
    ),
    child: Icon(
      Icons.directions_bus_rounded,
      color: Colors.white,
      size: big ? 28 : 20,
    ),
  );
}

class CurrentMarker extends StatelessWidget {
  const CurrentMarker({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    decoration: BoxDecoration(
      color: const Color(0xFF2B6FFF).withValues(alpha: .22),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: const Color(0xFF2B6FFF),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    ),
  );
}

class MapLabel extends StatelessWidget {
  const MapLabel({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
    ),
    child: Text(
      localizedValue(context, label),
      style: const TextStyle(
        color: navy,
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

BoxDecoration card({bool shadow = false}) => BoxDecoration(
  color: Colors.white.withValues(alpha: .93),
  borderRadius: BorderRadius.circular(18),
  border: Border.all(color: const Color(0xFFEAE5F2)),
  boxShadow: shadow
      ? const [
          BoxShadow(
            color: Color(0x160D123B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ]
      : null,
);

void notice(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

class WelcomePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * .86, size.height * .13),
      100,
      Paint()..color = Colors.white.withValues(alpha: .07),
    );
    canvas.drawCircle(
      Offset(size.width * .13, size.height * .9),
      120,
      Paint()..color = Colors.white.withValues(alpha: .07),
    );
    final path = Path()
      ..moveTo(-20, size.height * .78)
      ..cubicTo(
        size.width * .2,
        size.height * .88,
        size.width * .55,
        size.height * .3,
        size.width + 20,
        size.height * .43,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .2)
        ..strokeWidth = 58
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white54
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
    final center = Offset(size.width * .5, size.height * .56);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 125, height: 82),
        const Radius.circular(20),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - 12),
          width: 96,
          height: 34,
        ),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFFBCA1FF),
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - 29),
      Offset(center.dx, center.dy + 5),
      Paint()
        ..color = violet
        ..strokeWidth = 4,
    );
    for (final dx in [-42.0, 42.0]) {
      canvas.drawCircle(
        Offset(center.dx + dx, center.dy + 42),
        11,
        Paint()..color = navy,
      );
      canvas.drawCircle(
        Offset(center.dx + dx, center.dy + 42),
        4,
        Paint()..color = Colors.white70,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TransitMapPainter extends CustomPainter {
  const TransitMapPainter({this.route = false});
  final bool route;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEAF1EA),
    );
    final park = Paint()..color = const Color(0xFFD6EFD7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .06,
          size.height * .08,
          size.width * .31,
          size.height * .24,
        ),
        const Radius.circular(20),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .62,
          size.height * .62,
          size.width * .3,
          size.height * .25,
        ),
        const Radius.circular(20),
      ),
      park,
    );
    final roads = [
      Path()
        ..moveTo(-10, size.height * .2)
        ..lineTo(size.width + 10, size.height * .73),
      Path()
        ..moveTo(size.width * .12, -10)
        ..lineTo(size.width * .82, size.height + 10),
      Path()
        ..moveTo(-10, size.height * .8)
        ..cubicTo(
          size.width * .3,
          size.height * .64,
          size.width * .5,
          size.height * .25,
          size.width + 10,
          size.height * .2,
        ),
      Path()
        ..moveTo(size.width * .68, -10)
        ..lineTo(size.width * .2, size.height + 10),
    ];
    for (final road in roads) {
      canvas.drawPath(
        road,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 18
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        road,
        Paint()
          ..color = const Color(0xFFD7DDE7)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    if (route) {
      final p = Path()
        ..moveTo(size.width * .17, size.height * .18)
        ..cubicTo(
          size.width * .3,
          size.height * .35,
          size.width * .45,
          size.height * .62,
          size.width * .82,
          size.height * .8,
        );
      canvas.drawPath(
        p,
        Paint()
          ..color = violet
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant TransitMapPainter oldDelegate) =>
      oldDelegate.route != route;
}

class BarcodePainter extends CustomPainter {
  const BarcodePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = navy;
    var x = 18.0;
    for (var i = 0; i < 44 && x < size.width - 18; i++) {
      final width = i % 5 == 0 ? 4.0 : (i.isEven ? 2.0 : 1.0);
      canvas.drawRect(Rect.fromLTWH(x, 8, width, size.height - 16), paint);
      x += width + 2.2;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
