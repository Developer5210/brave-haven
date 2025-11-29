import 'dart:io';

class NetworkHelper {
  static Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  static bool isNetworkError(String errorMessage) {
    final lowerError = errorMessage.toLowerCase();
    return lowerError.contains('network') ||
        lowerError.contains('connection') ||
        lowerError.contains('internet') ||
        lowerError.contains('timeout') ||
        lowerError.contains('unreachable') ||
        lowerError.contains('unavailable');
  }
}
