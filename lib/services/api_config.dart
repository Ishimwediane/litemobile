import 'package:flutter/foundation.dart';

class ApiConfig {
  // Can be modified to a physical IP (e.g., 'http://192.168.1.100:8000') for physical device testing.
  static const String customIp = 'https://mobikd-backend.onrender.com';

  static String get baseUrl {
    if (customIp.isNotEmpty) {
      return customIp;
    }
    if (kIsWeb) {
      return 'http://localhost:8001';
    }
    // Android emulator routes standard localhost (127.0.0.1) of host machine to 10.0.2.2
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8001'
        : 'http://localhost:8001';
  }

  static Map<String, String> headers(String? phone) {
    final Map<String, String> h = {
      'Content-Type': 'application/json',
    };
    if (phone != null && phone.isNotEmpty) {
      h['X-User-Phone'] = phone;
    }
    return h;
  }
}
