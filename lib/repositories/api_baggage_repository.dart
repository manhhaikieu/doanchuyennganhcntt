import '../models/baggage.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';

abstract class BaggageRepository {
  Future<ApiResult<List<BaggageOption>>> getAllOptions();
  Future<ApiResult<BaggageOption?>> getOption(String id);
}

class ApiBaggageRepository implements BaggageRepository {
  final ApiService _apiService;

  ApiBaggageRepository(this._apiService);

  @override
  Future<ApiResult<List<BaggageOption>>> getAllOptions() async {
    try {
      final options = await _apiService.getList<BaggageOption>(
        'baggage-options',
        (json) => _baggageFromApi(json),
      );
      return ApiResult.ok(options);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<BaggageOption?>> getOption(String id) async {
    try {
      final option = await _apiService.getOne<BaggageOption>(
        'baggage-options/$id',
        (json) => _baggageFromApi(json),
      );
      return ApiResult.ok(option);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  BaggageOption _baggageFromApi(Map<String, dynamic> json) {
    return BaggageOption(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? 'cabin',
      maxWeight: (json['maxWeight'] as num?)?.toInt() ?? 0,
    );
  }
}
