import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FlightSearchHistory {
  final String from;
  final String to;
  final String date;
  final int passengers;
  final DateTime timestamp;

  FlightSearchHistory({
    required this.from,
    required this.to,
    required this.date,
    required this.passengers,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'from': from,
    'to': to,
    'date': date,
    'passengers': passengers,
    'timestamp': timestamp.toIso8601String(),
  };

  factory FlightSearchHistory.fromJson(Map<String, dynamic> json) {
    return FlightSearchHistory(
      from: json['from'] ?? '',
      to: json['to'] ?? '',
      date: json['date'] ?? '',
      passengers: json['passengers'] ?? 1,
      timestamp: DateTime.parse(
        json['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}

class FlightSearchHistoryService {
  static const _key = 'flight_search_history_v1';
  static const _max = 10;

  Future<List<FlightSearchHistory>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? <String>[];
    return jsonList.map((jsonStr) {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return FlightSearchHistory.fromJson(json);
    }).toList();
  }

  Future<void> add(FlightSearchHistory history) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await load();

    // Remove duplicates (same from/to)
    current.removeWhere(
      (h) =>
          h.from.toLowerCase() == history.from.toLowerCase() &&
          h.to.toLowerCase() == history.to.toLowerCase(),
    );

    // Add new to beginning
    current.insert(0, history);

    // Keep only max items
    while (current.length > _max) {
      current.removeLast();
    }

    // Save as JSON strings
    final jsonList = current.map((h) => jsonEncode(h.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
