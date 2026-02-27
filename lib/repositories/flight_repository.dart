import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/flight.dart';
import '../services/api_result.dart';
import '../services/repository_base.dart';

abstract class FlightRepository {
  Future<ApiResult<List<Flight>>> search({
    required String from,
    required String to,
    String? date,
    int limit = 20,
  });
  Future<ApiResult<Flight?>> detail(String id);
  Future<ApiResult<Booking>> createBooking(Booking booking);
  Future<ApiResult<Booking?>> getBooking(String id);
  Future<ApiResult<List<Booking>>> getUserBookings(String userId);
}

class FirestoreFlightRepository extends RepositoryBase<Flight>
    implements FlightRepository {
  FirestoreFlightRepository(FirebaseFirestore firestore)
    : super(firestore, 'flights');

  @override
  Flight mapFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Flight.fromMap(doc.id, doc.data() ?? {});

  @override
  Future<ApiResult<Flight?>> detail(String id) async {
    try {
      final doc = await firestore.collection(collectionPath).doc(id).get();
      if (!doc.exists) return ApiResult.err('not_found');
      return ApiResult.ok(Flight.fromMap(doc.id, doc.data() ?? {}));
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<Flight>>> search({
    required String from,
    required String to,
    String? date,
    int limit = 20,
  }) async {
    try {
      Query<Map<String, dynamic>> query = firestore
          .collection(collectionPath)
          .where('from', isEqualTo: from)
          .where('to', isEqualTo: to)
          .limit(limit);

      if (date != null && date.isNotEmpty) {
        query = query.where('departureDate', isEqualTo: date);
      }

      final snap = await query.get();
      final items = snap.docs
          .map((d) => Flight.fromMap(d.id, d.data()))
          .toList(growable: false);
      return ApiResult.ok(items);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Booking>> createBooking(Booking booking) async {
    try {
      final doc = await firestore.collection('bookings').add(booking.toMap());
      return ApiResult.ok(Booking.fromMap(doc.id, booking.toMap()));
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Booking?>> getBooking(String id) async {
    try {
      final doc = await firestore.collection('bookings').doc(id).get();
      if (!doc.exists) return ApiResult.err('not_found');
      return ApiResult.ok(Booking.fromMap(doc.id, doc.data() ?? {}));
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<Booking>>> getUserBookings(String userId) async {
    try {
      final snap = await firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .orderBy('bookingDate', descending: true)
          .get();
      final items = snap.docs
          .map((d) => Booking.fromMap(d.id, d.data()))
          .toList(growable: false);
      return ApiResult.ok(items);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }
}

class MockFlightRepository implements FlightRepository {
  final List<Flight> _flights = const [
    Flight(
      id: 'f1',
      airline: 'Vietnam Airlines',
      flightNumber: 'R7957',
      logo:
          'https://upload.wikimedia.org/wikipedia/commons/4/42/Vietnam_Airlines_logo.svg',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '07:00 AM',
      arrivalTime: '09:00 AM',
      duration: '2h',
      price: 1250000,
      departureDate: '2024-05-04',
      availableSeats: 50,
      amenities: ['Wifi', 'Meals'],
    ),
    Flight(
      id: 'f2',
      airline: 'Bamboo Airways',
      flightNumber: 'BB6621',
      logo:
          'https://upload.wikimedia.org/wikipedia/commons/5/53/Bamboo_Airways_logo.svg',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '17:30 PM',
      arrivalTime: '19:30 PM',
      duration: '2h',
      price: 1550000,
      departureDate: '2024-05-04',
      availableSeats: 30,
    ),
    Flight(
      id: 'f3',
      airline: 'VietJet Air',
      flightNumber: 'VJ476B',
      logo:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f8/VietJet_Air_logo_2020.svg/1200px-VietJet_Air_logo_2020.svg.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '01:05 AM',
      arrivalTime: '03:04 AM',
      duration: '2h',
      price: 1530000,
      departureDate: '2024-05-04',
      availableSeats: 40,
    ),
    Flight(
      id: 'f4',
      airline: 'Jetstar Pacific',
      flightNumber: 'HA1267',
      logo:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5c/Pacific_Airlines_logo.svg/1200px-Pacific_Airlines_logo.svg.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '15:40 PM',
      arrivalTime: '17:40 PM',
      duration: '2h',
      price: 1550000,
      departureDate: '2024-05-04',
      availableSeats: 25,
    ),
  ];

  @override
  Future<ApiResult<Flight?>> detail(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final flight = _flights.cast<Flight?>().firstWhere(
      (e) => e?.id == id,
      orElse: () => null,
    );
    return ApiResult.ok(flight);
  }

  @override
  Future<ApiResult<List<Flight>>> search({
    required String from,
    required String to,
    String? date,
    int limit = 20,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final results = _flights
        .where(
          (f) =>
              f.from.toLowerCase().contains(from.toLowerCase()) &&
              f.to.toLowerCase().contains(to.toLowerCase()),
        )
        .take(limit)
        .toList();
    return ApiResult.ok(results);
  }

  @override
  Future<ApiResult<Booking>> createBooking(Booking booking) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ApiResult.ok(booking);
  }

  @override
  Future<ApiResult<Booking?>> getBooking(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ApiResult.ok(null);
  }

  @override
  Future<ApiResult<List<Booking>>> getUserBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ApiResult.ok([]);
  }
}
