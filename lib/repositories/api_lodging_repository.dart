import '../models/lodging.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';
import 'lodging_repository.dart';

class ApiLodgingRepository implements LodgingRepository {
  final ApiService _apiService;

  ApiLodgingRepository(this._apiService);

  @override
  Future<ApiResult<List<Lodging>>> search({
    required String city,
    int limit = 20,
    String? category,
  }) async {
    try {
      final lodgings = await _apiService.getList<Lodging>(
        'lodgings',
        (json) => _lodgingFromApi(json),
        queryParameters: {
          if (city.isNotEmpty) 'city': city,
          'limit': limit.toString(),
          if (category != null && category.isNotEmpty) 'category': category,
        },
      );
      return ApiResult.ok(lodgings);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Lodging?>> detail(String id) async {
    try {
      final lodging = await _apiService.getOne<Lodging>(
        'lodgings/$id',
        (json) => _lodgingFromApi(json),
      );
      return ApiResult.ok(lodging);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  Lodging _lodgingFromApi(Map<String, dynamic> json) {
    // Parse roomTypes (from API) as packages
    List<RoomPackage>? packages;
    if (json['roomTypes'] != null && json['roomTypes'] is List) {
      packages = (json['roomTypes'] as List)
          .map(
            (rt) => RoomPackage(
              name: rt['name'] as String? ?? '',
              desc: rt['desc'] as String? ?? '',
              priceText: rt['price'] as String? ?? 'đ 0',
            ),
          )
          .toList();
    }

    // Determine base price: prefer numeric price from SQL; fallback to first package price string
    String priceText;
    String? oldPriceText;
    final dynamic rawPrice = json['price'];
    if (rawPrice is num && rawPrice > 0) {
      priceText = 'đ ${_formatPrice(rawPrice)}';
      oldPriceText = 'đ ${_formatPrice((rawPrice * 1.2))}';
    } else if (packages != null && packages.isNotEmpty) {
      // Use first package price string directly
      priceText = packages.first.priceText;
      // Try to parse numeric value out to make an oldPrice
      final parsed = _parsePriceString(packages.first.priceText);
      if (parsed != null) {
        oldPriceText = 'đ ${_formatPrice(parsed * 1.15)}';
      }
    } else {
      priceText = 'đ 0';
    }

    return Lodging(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      bookedLabel: '${json['reviewCount'] ?? 0}+',
      priceText: priceText,
      oldPriceText: oldPriceText,
      location: json['location'] as String? ?? '',
      description: json['description'] as String? ?? '',
      packages: packages,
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

  num? _parsePriceString(String s) {
    // Strip currency symbol and thousand separators; handle dots as separators
    final cleaned = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return num.tryParse(cleaned);
  }
}
