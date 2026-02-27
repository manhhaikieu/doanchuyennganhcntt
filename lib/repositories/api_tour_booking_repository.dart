import '../models/tour_booking.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';

abstract class TourBookingRepository {
  Future<ApiResult<TourBooking>> createBooking(TourBooking booking);
  Future<ApiResult<List<TourBooking>>> getUserBookings(String userId);
  Future<ApiResult<TourBooking?>> getBooking(String id);
}

class ApiTourBookingRepository implements TourBookingRepository {
  final ApiService _apiService;

  ApiTourBookingRepository(this._apiService);

  @override
  Future<ApiResult<TourBooking>> createBooking(TourBooking booking) async {
    try {
      final savedBooking = await _apiService.post<TourBooking>(
        'tour-bookings',
        booking.toMap(),
        (json) => TourBooking.fromMap(json['id'] as String, json),
      );
      return ApiResult.ok(savedBooking);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<TourBooking>>> getUserBookings(String userId) async {
    try {
      final bookings = await _apiService.getList<TourBooking>(
        'tour-bookings/user/$userId',
        (json) => TourBooking.fromMap(json['id'] as String, json),
      );
      return ApiResult.ok(bookings);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<TourBooking?>> getBooking(String id) async {
    try {
      final booking = await _apiService.getOne<TourBooking>(
        'tour-bookings/$id',
        (json) => TourBooking.fromMap(json['id'] as String, json),
      );
      return ApiResult.ok(booking);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }
}
