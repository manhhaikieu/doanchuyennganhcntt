import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LocationService {
  final String _liBase = 'https://us1.locationiq.com/v1';

  String get _key => dotenv.env['LOCATIONIQ_API_KEY'] ?? '';
  String? get _apiBase => dotenv.env['API_BASE_URL']?.trim().isEmpty == true
      ? null
      : dotenv.env['API_BASE_URL']?.trim();

  /// Search (forward geocoding)
  Future<List<Map<String, dynamic>>> search(
    String query, {
    int limit = 10,
  }) async {
    if (_apiBase != null && _apiBase!.isNotEmpty) {
      try {
        final url = Uri.parse(
          '${_apiBase}/proxy/location/search?q=${Uri.encodeQueryComponent(query)}&limit=$limit',
        );
        final res = await http.get(url).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final data = json.decode(res.body) as List;
          return data.map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (e) {
        // fallback to direct
      }
    }

    if (_key.isEmpty) throw Exception('LOCATIONIQ_API_KEY is not set');
    final url = Uri.parse(
      '$_liBase/search.php?key=$_key&q=${Uri.encodeQueryComponent(query)}&format=json&limit=$limit',
    );
    final res = await http.get(url).timeout(const Duration(seconds: 15));
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception('LocationIQ search failed: ${res.statusCode} ${res.body}');
  }

  /// Reverse geocoding
  Future<Map<String, dynamic>> reverse(double lat, double lon) async {
    if (_apiBase != null && _apiBase!.isNotEmpty) {
      try {
        final url = Uri.parse(
          '${_apiBase}/proxy/location/reverse?lat=$lat&lon=$lon',
        );
        final res = await http.get(url).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          return Map<String, dynamic>.from(json.decode(res.body));
        }
      } catch (e) {
        // fallback to direct
      }
    }

    if (_key.isEmpty) throw Exception('LOCATIONIQ_API_KEY is not set');
    final url = Uri.parse(
      '$_liBase/reverse.php?key=$_key&lat=$lat&lon=$lon&format=json',
    );
    final res = await http.get(url).timeout(const Duration(seconds: 15));
    if (res.statusCode == 200)
      return Map<String, dynamic>.from(json.decode(res.body));
    throw Exception('LocationIQ reverse failed: ${res.statusCode} ${res.body}');
  }

  /// Autocomplete / suggestions
  Future<List<Map<String, dynamic>>> autocomplete(
    String query, {
    int limit = 5,
  }) async {
    if (_apiBase != null && _apiBase!.isNotEmpty) {
      try {
        final url = Uri.parse(
          '${_apiBase}/proxy/location/autocomplete?q=${Uri.encodeQueryComponent(query)}&limit=$limit',
        );
        final res = await http.get(url).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final data = json.decode(res.body) as List;
          return data.map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (e) {
        // fallback to direct
      }
    }

    if (_key.isEmpty) throw Exception('LOCATIONIQ_API_KEY is not set');
    final url = Uri.parse(
      '$_liBase/autocomplete.php?key=$_key&q=${Uri.encodeQueryComponent(query)}&limit=$limit&format=json',
    );
    final res = await http.get(url).timeout(const Duration(seconds: 15));
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception(
      'LocationIQ autocomplete failed: ${res.statusCode} ${res.body}',
    );
  }
}
