// Moved from controllers/generateGeojson.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class GeoJsonGenerator {
  /// Generates a GeoJSON FeatureCollection from a list of coordinates
  static Map<String, dynamic> generateFromCoordinates(List<List<double>> coordinates, {String type = 'LineString'}) {
    return {
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {},
          'geometry': {
            'type': type,
            'coordinates': coordinates,
          }
        }
      ]
    };
  }

  /// Generates a GeoJSON Point from a single position
  static Map<String, dynamic> generatePoint(double longitude, double latitude, {Map<String, dynamic>? properties}) {
    return {
      'type': 'Feature',
      'properties': properties ?? {},
      'geometry': {
        'type': 'Point',
        'coordinates': [longitude, latitude],
      }
    };
  }

  /// Converts a Position object to a GeoJSON Point
  static Map<String, dynamic> positionToGeoJson(Position position, {Map<String, dynamic>? properties}) {
    return generatePoint(position.longitude, position.latitude, properties: properties);
  }

  /// Fetches GeoJSON data from a remote URL
  static Future<Map<String, dynamic>?> fetchGeoJson(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        if (kDebugMode) {
          print('Failed to load GeoJSON: ${response.statusCode}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching GeoJSON: $e');
      }
      return null;
    }
  }

  /// Converts a GeoJSON object to a formatted string
  static String formatGeoJson(Map<String, dynamic> geoJson) {
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(geoJson);
  }
}
