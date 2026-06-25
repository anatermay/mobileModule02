import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'city.dart';

class GeocodingService {
  Future<List<City>> searchCity(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=${Uri.encodeComponent(trimmed)}'
      '&count=10'
      '&language=es'
      '&format=json',
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        debugPrint('Geocoding HTTP error: ${response.statusCode}');
        return [];
      }

      final data = jsonDecode(response.body);
      final results = data['results'] as List<dynamic>? ?? [];

      return results.map((json) => City.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Geocoding error: $e');
      return [];
    }
  }
}
