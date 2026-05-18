import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' as flutter_dotenv;

class AppConfig {
  // Mapbox Configuration
  static String get mapboxAccessToken => flutter_dotenv.dotenv.get('MAPBOX_ACCESS_TOKEN');
  
  // App Configuration
  static const String appName = 'Budget App';
  static const String appVersion = '1.0.0';
  
  // Debug mode flag
  static bool get isDebugMode => kDebugMode;
  
  // Base URLs
  static String get apiBaseUrl => flutter_dotenv.dotenv.get('API_BASE_URL');
}
