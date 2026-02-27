import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentMethod {
  cash('Tiền mặt'),
  bankTransfer('Chuyển khoản ngân hàng'),
  vnpay('VNPay'),
  momo('MoMo');

  final String displayName;
  const PaymentMethod(this.displayName);

  String toJson() => name;

  static PaymentMethod fromJson(String json) {
    return PaymentMethod.values.firstWhere(
      (e) => e.name == json,
      orElse: () => PaymentMethod.cash,
    );
  }
}

class TourBooking {
  final String id;
  final String userId;
  final String tourId;
  final String tourTitle;
  final String tourImage;
  final String startDate; // Format: dd/MM/yyyy
  final int numberOfGuests;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final int totalPrice;
  final String status; // pending, confirmed, cancelled
  final PaymentMethod paymentMethod;
  final DateTime createdAt;

  const TourBooking({
    required this.id,
    required this.userId,
    required this.tourId,
    required this.tourTitle,
    required this.tourImage,
    required this.startDate,
    required this.numberOfGuests,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory TourBooking.fromMap(String id, Map<String, dynamic> map) {
    // Parse createdAt - handle both Firestore Timestamp and ISO string from API
    DateTime createdAt = DateTime.now();
    if (map['createdAt'] != null) {
      if (map['createdAt'] is Timestamp) {
        createdAt = (map['createdAt'] as Timestamp).toDate();
      } else if (map['createdAt'] is String) {
        createdAt =
            DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now();
      }
    }

    return TourBooking(
      id: id,
      userId: map['userId']?.toString() ?? '',
      tourId: map['tourId']?.toString() ?? '',
      tourTitle: map['tourTitle']?.toString() ?? '',
      tourImage: map['tourImage']?.toString() ?? '',
      startDate: map['startDate']?.toString() ?? '',
      numberOfGuests: (map['numberOfGuests'] as num?)?.toInt() ?? 1,
      guestName: map['guestName']?.toString() ?? '',
      guestEmail: map['guestEmail']?.toString() ?? '',
      guestPhone: map['guestPhone']?.toString() ?? '',
      totalPrice: (map['totalPrice'] as num?)?.toInt() ?? 0,
      status: map['status']?.toString() ?? 'pending',
      paymentMethod: PaymentMethod.fromJson(
        map['paymentMethod']?.toString() ?? 'cash',
      ),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'tourId': tourId,
      'tourTitle': tourTitle,
      'tourImage': tourImage,
      'startDate': startDate,
      'numberOfGuests': numberOfGuests,
      'guestName': guestName,
      'guestEmail': guestEmail,
      'guestPhone': guestPhone,
      'totalPrice': totalPrice,
      'status': status,
      'paymentMethod': paymentMethod.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'tourId': tourId,
      'tourTitle': tourTitle,
      'tourImage': tourImage,
      'startDate': startDate,
      'numberOfGuests': numberOfGuests,
      'guestName': guestName,
      'guestEmail': guestEmail,
      'guestPhone': guestPhone,
      'totalPrice': totalPrice,
      'status': status,
      'paymentMethod': paymentMethod.toJson(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
