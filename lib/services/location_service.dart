import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../providers/auth_provider.dart';

class LocationTrackingService {
  static final LocationTrackingService _instance = LocationTrackingService._internal();
  factory LocationTrackingService() => _instance;
  LocationTrackingService._internal();

  Timer? _timer;
  bool _isTracking = false;

  /// Start periodic location updates
  void startTracking(AuthProvider authProvider) {
    if (_isTracking) return;
    
    _isTracking = true;
    print('--- LOCATION TRACKING STARTED ---');
    
    // Initial update
    _updateLocation(authProvider);
    
    // Schedule periodic updates every 5 minutes
    _timer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (authProvider.isLoggedIn && authProvider.isCheckedIn) {
        _updateLocation(authProvider);
      } else {
        stopTracking();
      }
    });
  }

  /// Stop periodic location updates
  void stopTracking() {
    _timer?.cancel();
    _timer = null;
    _isTracking = false;
    print('--- LOCATION TRACKING STOPPED ---');
  }

  /// Private method to fetch location and send to backend
  Future<void> _updateLocation(AuthProvider authProvider) async {
    final token = authProvider.token;
    if (token == null) return;

    try {
      // 1. Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15),
      );

      final payload = {
        'location': {
          'type': 'Point',
          'coordinates': [position.longitude, position.latitude],
        },
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };

      // 2. Send to backend
      print('--- SENDING BACKGROUND LOCATION ---');
      print('Payload: ${jsonEncode(payload)}');

      final response = await http.post(
        Uri.parse(ApiConfig.updateLocationEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));

      print('Status Code: ${response.statusCode}');
      print('----------------------------------');

    } catch (e) {
      print('Failed to update background location: $e');
    }
  }
}
