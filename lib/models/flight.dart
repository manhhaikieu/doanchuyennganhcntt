class Flight {
  final String id;
  final String airline;
  final String flightNumber;
  final String logo;
  final String from;
  final String to;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int price;
  final String departureDate;
  final int availableSeats;
  final List<String>? amenities;

  const Flight({
    required this.id,
    required this.airline,
    required this.flightNumber,
    required this.logo,
    required this.from,
    required this.to,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.price,
    required this.departureDate,
    required this.availableSeats,
    this.amenities,
  });

  factory Flight.fromMap(String id, Map<String, dynamic> map) {
    return Flight(
      id: id,
      airline: map['airline']?.toString() ?? '',
      flightNumber: map['flightNumber']?.toString() ?? '',
      logo: map['logo']?.toString() ?? '',
      from: map['from']?.toString() ?? '',
      to: map['to']?.toString() ?? '',
      departureTime: map['departureTime']?.toString() ?? '',
      arrivalTime: map['arrivalTime']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '',
      price: (map['price'] is int)
          ? map['price'] as int
          : (map['price'] as num?)?.toInt() ?? 0,
      departureDate: map['departureDate']?.toString() ?? '',
      availableSeats: (map['availableSeats'] is int)
          ? map['availableSeats'] as int
          : (map['availableSeats'] as num?)?.toInt() ?? 0,
      amenities: (map['amenities'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'airline': airline,
    'flightNumber': flightNumber,
    'logo': logo,
    'from': from,
    'to': to,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'duration': duration,
    'price': price,
    'departureDate': departureDate,
    'availableSeats': availableSeats,
    'amenities': amenities,
  }..removeWhere((k, v) => v == null);

  String get formattedPrice {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}

class Booking {
  final String id;
  final String userId;
  final String flightId;
  final String passengerName; // Deprecated: use passengers instead
  final String email;
  final String phone;
  final String address;
  final List<String> seats;
  final String seatClass;
  final int totalPrice;
  final String bookingDate;
  final String status; // pending, confirmed, cancelled
  final String? paymentId;
  final List<Map<String, dynamic>>? passengers; // New: list of all passengers
  final Map<int, String?>? selectedBaggage; // New: baggage per passenger

  const Booking({
    required this.id,
    required this.userId,
    required this.flightId,
    required this.passengerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.seats,
    required this.seatClass,
    required this.totalPrice,
    required this.bookingDate,
    required this.status,
    this.paymentId,
    this.passengers,
    this.selectedBaggage,
  });

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      userId: map['userId']?.toString() ?? '',
      flightId: map['flightId']?.toString() ?? '',
      passengerName: map['passengerName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      seats: (map['seats'] as List?)?.map((e) => e.toString()).toList() ?? [],
      seatClass: map['seatClass']?.toString() ?? '',
      totalPrice: (map['totalPrice'] is int)
          ? map['totalPrice'] as int
          : (map['totalPrice'] as num?)?.toInt() ?? 0,
      bookingDate: map['bookingDate']?.toString() ?? '',
      status: map['status']?.toString() ?? 'pending',
      paymentId: map['paymentId']?.toString(),
      passengers: (map['passengers'] as List?)
          ?.map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      selectedBaggage: map['selectedBaggage'] != null
          ? Map<int, String?>.from(
              (map['selectedBaggage'] as Map).map(
                (k, v) => MapEntry(int.parse(k.toString()), v?.toString()),
              ),
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'flightId': flightId,
    'passengerName': passengerName,
    'email': email,
    'phone': phone,
    'address': address,
    'seats': seats,
    'seatClass': seatClass,
    'totalPrice': totalPrice,
    'bookingDate': bookingDate,
    'status': status,
    'paymentId': paymentId,
    'passengers': passengers,
    'selectedBaggage': selectedBaggage?.map(
      (k, v) => MapEntry(k.toString(), v),
    ),
  }..removeWhere((k, v) => v == null);

  String get formattedPrice {
    return totalPrice.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
