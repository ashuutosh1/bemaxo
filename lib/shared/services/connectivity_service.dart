import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityServiceProvider = Provider((_) => ConnectivityService());

class ConnectivityService {
  // You can expand with connectivity_plus package later
  Future<bool> isConnected() async {
    try {
      return true; // Replace with actual connectivity check
    } catch (_) {
      return false;
    }
  }
}