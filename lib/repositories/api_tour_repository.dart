import '../models/tour.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';
import 'tour_repository.dart';

class ApiTourRepository implements TourRepository {
  final ApiService _apiService;

  ApiTourRepository(this._apiService);

  @override
  Future<ApiResult<List<Tour>>> hot({int limit = 10}) async {
    try {
      final tours = await _apiService.getList<Tour>(
        'tours',
        (json) => _tourFromApi(json),
        queryParameters: {'type': 'hot', 'limit': limit.toString()},
      );
      return ApiResult.ok(tours);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<Tour>>> dayTours({int limit = 10}) async {
    try {
      final tours = await _apiService.getList<Tour>(
        'tours',
        (json) => _tourFromApi(json),
        queryParameters: {'type': 'day', 'limit': limit.toString()},
      );
      return ApiResult.ok(tours);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Tour?>> detail(String id) async {
    try {
      final tour = await _apiService.getOne<Tour>(
        'tours/$id',
        (json) => _tourFromApi(json),
      );
      return ApiResult.ok(tour);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  Tour _tourFromApi(Map<String, dynamic> json) {
    // Parse locations from destination field or leave empty
    List<String> locations = [];
    if (json['destination'] != null && json['destination'] is String) {
      locations = [json['destination'] as String];
    }

    // Parse days from duration field (e.g., "3 ngày 2 đêm" -> 3)
    int? days;
    if (json['duration'] != null && json['duration'] is String) {
      final match = RegExp(
        r'(\d+)\s*ng[àa]y',
      ).firstMatch(json['duration'] as String);
      if (match != null) {
        days = int.tryParse(match.group(1) ?? '');
      }
    }

    // Parse categories (could be from category or a JSON field)
    List<String>? categories;
    if (json['category'] != null) {
      categories = [json['category'] as String];
    }

    // Parse itinerary from API (already parsed JSON from server)
    Map<String, List<ItineraryItem>>? itinerary;
    if (json['itinerary'] is Map) {
      final itineraryMap = json['itinerary'] as Map<String, dynamic>;
      itinerary = {};
      itineraryMap.forEach((key, value) {
        if (value is List) {
          itinerary![key] = value
              .map(
                (item) => ItineraryItem.fromMap(item as Map<String, dynamic>),
              )
              .toList();
        }
      });
    }

    return Tour(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      priceText: 'đ ${_formatPrice(json['price'])}',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: (json['reviewCount'] as int?) ?? 0,
      locations: locations,
      days: days,
      description: json['description'] as String?,
      categories: categories,
      itinerary: itinerary,
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    final num value = price is num ? price : 0;
    return value
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
