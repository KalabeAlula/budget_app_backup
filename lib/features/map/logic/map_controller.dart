// Moved from controllers/map_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

final mapControllerProvider = Provider<MapController>((ref) {
  return MapController();
});

class MapController {
  Future<Map<String, dynamic>> fetchLocationData(String locationId) async {
    // TODO: Implement actual location data fetching
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'id': locationId,
      'name': 'Sample Location',
      'latitude': 37.7749,
      'longitude': -122.4194,
      'address': '123 Main Street, San Francisco, CA',
    };
  }
}
