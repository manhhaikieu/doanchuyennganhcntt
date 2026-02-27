import 'package:cloud_firestore/cloud_firestore.dart';

class LodgingBooking {
  final String id;
  final String userId;
  final String lodgingId;
  final String lodgingTitle;
  final String lodgingImage;
  final String packageName;
  final String packageDesc;
  final String packagePrice;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfGuests;
  final int numberOfRooms;
  final String totalPrice;
  final String status; // 'pending', 'confirmed', 'cancelled'
  final DateTime createdAt;

  const LodgingBooking({
    required this.id,
    required this.userId,
    required this.lodgingId,
    required this.lodgingTitle,
    required this.lodgingImage,
    required this.packageName,
    required this.packageDesc,
    required this.packagePrice,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfGuests,
    required this.numberOfRooms,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  factory LodgingBooking.fromMap(String id, Map<String, dynamic> map) {
    // Parse dates - handle both Firestore Timestamp and ISO string from API
    DateTime parseDate(dynamic value, DateTime defaultValue) {
      if (value == null) return defaultValue;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    return LodgingBooking(
      id: id,
      userId: map['userId']?.toString() ?? '',
      lodgingId: map['lodgingId']?.toString() ?? '',
      lodgingTitle: map['lodgingTitle']?.toString() ?? '',
      lodgingImage: map['lodgingImage']?.toString() ?? '',
      packageName: map['packageName']?.toString() ?? '',
      packageDesc: map['packageDesc']?.toString() ?? '',
      packagePrice: map['packagePrice']?.toString() ?? '',
      guestName: map['guestName']?.toString() ?? '',
      guestEmail: map['guestEmail']?.toString() ?? '',
      guestPhone: map['guestPhone']?.toString() ?? '',
      checkInDate: parseDate(map['checkInDate'], DateTime.now()),
      checkOutDate: parseDate(map['checkOutDate'], DateTime.now()),
      numberOfGuests: (map['numberOfGuests'] as num?)?.toInt() ?? 1,
      numberOfRooms: (map['numberOfRooms'] as num?)?.toInt() ?? 1,
      totalPrice: map['totalPrice']?.toString() ?? '',
      status: map['status']?.toString() ?? 'pending',
      createdAt: parseDate(map['createdAt'], DateTime.now()),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'lodgingId': lodgingId,
    'lodgingTitle': lodgingTitle,
    'lodgingImage': lodgingImage,
    'packageName': packageName,
    'packageDesc': packageDesc,
    'packagePrice': packagePrice,
    'guestName': guestName,
    'guestEmail': guestEmail,
    'guestPhone': guestPhone,
    'checkInDate': checkInDate.toIso8601String(),
    'checkOutDate': checkOutDate.toIso8601String(),
    'numberOfGuests': numberOfGuests,
    'numberOfRooms': numberOfRooms,
    'totalPrice': totalPrice,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
  };
}
