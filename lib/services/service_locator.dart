import 'package:cloud_firestore/cloud_firestore.dart';

import '../repositories/tour_repository.dart';
import '../repositories/lodging_repository.dart';
import '../repositories/flight_repository.dart';
import '../repositories/api_tour_repository.dart';
import '../repositories/api_lodging_repository.dart';
import '../repositories/api_flight_repository.dart';
import '../repositories/api_baggage_repository.dart';
import '../repositories/api_tour_booking_repository.dart';
import '../repositories/api_lodging_booking_repository.dart';
import 'api_service.dart';

/// Tiny service locator to swap between mock, Firestore, and API backends easily.
class Services {
  static late TourRepository tours;
  static late LodgingRepository lodging;
  static late FlightRepository flights;
  static BaggageRepository? baggage;
  static TourBookingRepository? tourBookings;
  static LodgingBookingRepository? lodgingBookings;
  static ApiService? _apiService;

  static void useMocks() {
    tours = MockTourRepository();
    lodging = MockLodgingRepository();
    flights = MockFlightRepository();
  }

  static void useFirestore(FirebaseFirestore firestore) {
    tours = FirestoreTourRepository(firestore);
    lodging = FirestoreLodgingRepository(firestore);
    flights = FirestoreFlightRepository(firestore);
  }

  /// Use REST API backend (SQL Server)
  static void useApi() {
    _apiService = ApiService();
    tours = ApiTourRepository(_apiService!);
    lodging = ApiLodgingRepository(_apiService!);
    flights = ApiFlightRepository(_apiService!);
    baggage = ApiBaggageRepository(_apiService!);
    tourBookings = ApiTourBookingRepository(_apiService!);
    lodgingBookings = ApiLodgingBookingRepository(_apiService!);
  }
}
