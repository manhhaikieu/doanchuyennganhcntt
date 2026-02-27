import '../models/tour.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';
import 'tour_repository.dart';

class SqlTourRepository implements TourRepository {
  final ApiService _apiService;

  SqlTourRepository(this._apiService);

  @override
  Future<ApiResult<List<Tour>>> hot({int limit = 10}) async {
    try {
      final tours = await _apiService.getList<Tour>(
        'tours',
        (json) => Tour.fromMap(json['id'] as String, json),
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
        (json) => Tour.fromMap(json['id'] as String, json),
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
        (json) => Tour.fromMap(json['id'] as String, json),
      );
      return ApiResult.ok(tour);
    } catch (e) {
      if (e.toString().contains('Not found')) {
        return ApiResult.err('not_found');
      }
      return ApiResult.err(e.toString());
    }
  }
}
