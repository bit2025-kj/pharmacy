import 'dart:io';

class AppConstants {
  // Use 10.0.2.2 for Android Emulator, localhost for iOS simulator/web
  // ATTENTION: It's highly recommended to use environment variables (e.g., with flutter_dotenv)
  // to manage base URLs for different environments (dev, prod) instead of hardcoding them.
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://192.168.132.101:5000/api';
      // For Android emulator, '10.0.2.2' points to the host machine's localhost.
      // Use your machine's local network IP for physical devices.
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://192.168.132.101:5000/api';
    return 'http://localhost:5000/api'; // For iOS simulator, web, and desktop
  }
}
