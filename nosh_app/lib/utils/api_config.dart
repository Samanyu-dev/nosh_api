// lib/utils/api_config.dart
import 'dart:io' show Platform;

/// Change this to your Mac's LAN IP when testing on a real device:
/// e.g. '192.168.1.7'
const String _devHostIp = '192.168.1.7';

/// Returns the correct API base depending on where the app runs:
/// - Android emulator -> 10.0.2.2
/// - iOS simulator -> localhost
/// - Physical device -> use _devHostIp
String get apiBase {
  try {
    if (Platform.isAndroid) {
      // Android emulator maps localhost of host machine to 10.0.2.2
      return 'http://10.0.2.2:3000';
    } else if (Platform.isIOS) {
      // iOS simulator can reach host's localhost directly
      return 'http://localhost:3000';
    } else {
      // fallback (web, desktop)
      return 'http://localhost:3000';
    }
  } catch (e) {
    // if Platform not available (web), fallback
    return 'http://localhost:3000';
  }
}

/// If you are testing on a physical phone, use:
String get apiBaseForPhysicalDevice => 'http://$_devHostIp:3000';
