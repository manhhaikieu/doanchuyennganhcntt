import '../models/flight.dart';
import '../services/api_result.dart';
import '../services/api_service.dart';
import 'flight_repository.dart';

class ApiFlightRepository implements FlightRepository {
  final ApiService _apiService;

  ApiFlightRepository(this._apiService);

  @override
  Future<ApiResult<List<Flight>>> search({
    required String from,
    required String to,
    String? date,
    int limit = 20,
  }) async {
    try {
      final flights = await _apiService.getList<Flight>(
        'flights',
        (json) => _flightFromApi(json),
        queryParameters: {
          'from': from,
          'to': to,
          if (date != null && date.isNotEmpty) 'date': date,
          'limit': limit.toString(),
        },
      );
      return ApiResult.ok(flights);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Flight?>> detail(String id) async {
    try {
      final flight = await _apiService.getOne<Flight>(
        'flights/$id',
        (json) => _flightFromApi(json),
      );
      return ApiResult.ok(flight);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Booking>> createBooking(Booking booking) async {
    // TODO: Implement booking API
    return ApiResult.err('Not implemented yet');
  }

  @override
  Future<ApiResult<Booking?>> getBooking(String id) async {
    // TODO: Implement booking API
    return ApiResult.err('Not implemented yet');
  }

  @override
  Future<ApiResult<List<Booking>>> getUserBookings(String userId) async {
    // TODO: Implement booking API
    return ApiResult.err('Not implemented yet');
  }

  Flight _flightFromApi(Map<String, dynamic> json) {
    // Map SQL Server data to Flight model
    return Flight.fromMap(json['id'] ?? '', {
      'airline': json['airline'],
      'flightNumber': json['flightNumber'],
      'from': json['origin'],
      'to': json['destination'],
      'departureDate': json['departureTime']?.toString().split('T')[0] ?? '',
      'departureTime':
          json['departureTime']?.toString().split('T')[1].substring(0, 5) ?? '',
      'arrivalTime':
          json['arrivalTime']?.toString().split('T')[1].substring(0, 5) ?? '',
      'duration': json['duration'] ?? '',
      'price': json['price'] ?? 0,
      'seats': json['availableSeats'] ?? 0,
    });
  }
}
