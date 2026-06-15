// lib/services/connectivity_service.dart
// ─────────────────────────────────────────────────────────────────────────────
// CONNECTIVITY SERVICE — lightweight online/offline detection.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  /// Returns true if there is an active network connection.
  /// connectivity_plus ^6.x: checkConnectivity() returns List<ConnectivityResult>
  Future<bool> isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      // results is List<ConnectivityResult> in v6+
      if (results is List) {
        return (results as List).any((r) => r != ConnectivityResult.none);
      }
      // Fallback for older API returning single value
      return results != ConnectivityResult.none;
    } catch (_) {
      // If connectivity check itself fails, assume online and let the
      // HTTP call fail naturally — repository will fall back to cache.
      return true;
    }
  }

  /// Stream of connectivity changes.
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;
}
