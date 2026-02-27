import '../models/lodging_booking.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';

abstract class LodgingBookingRepository {
  Future<ApiResult<LodgingBooking>> createBooking(LodgingBooking booking);
  Future<ApiResult<List<LodgingBooking>>> getUserBookings(String userId);
}

class ApiLodgingBookingRepository implements LodgingBookingRepository {
  final ApiService _apiService;

  ApiLodgingBookingRepository(this._apiService);

  @override
  Future<ApiResult<LodgingBooking>> createBooking(
    LodgingBooking booking,
  ) async {
    try {
      final savedBooking = await _apiService.post<LodgingBooking>(
        'lodging-bookings',
        booking.toMap(),
        (json) => LodgingBooking.fromMap(json['id'] as String, json),
      );
      return ApiResult.ok(savedBooking);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<LodgingBooking>>> getUserBookings(String userId) async {
    try {
      final bookings = await _apiService.getList<LodgingBooking>(
        'lodging-bookings/user/$userId',
        (json) => LodgingBooking.fromMap(json['id'] as String, json),
      );
      return ApiResult.ok(bookings);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }
}
