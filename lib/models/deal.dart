class Deal {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String type; // 'discount', 'voucher', 'special'
  final int? discountPercent;
  final int? discountAmount;
  final String? voucherCode;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? targetService; // 'flight', 'hotel', 'tour', 'all'
  final int? minPurchase;
  final int? maxDiscount;
  final String? termsAndConditions;
  final int priority; // For sorting (higher = show first)

  const Deal({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.type,
    this.discountPercent,
    this.discountAmount,
    this.voucherCode,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    this.targetService,
    this.minPurchase,
    this.maxDiscount,
    this.termsAndConditions,
    this.priority = 0,
  });

  factory Deal.fromMap(String id, Map<String, dynamic> map) {
    return Deal(
      id: id,
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      type: map['type']?.toString() ?? 'discount',
      discountPercent: map['discountPercent'] as int?,
      discountAmount: map['discountAmount'] as int?,
      voucherCode: map['voucherCode']?.toString(),
      startDate: _parseDateTime(map['startDate']),
      endDate: _parseDateTime(map['endDate']),
      isActive: map['isActive'] == true,
      targetService: map['targetService']?.toString(),
      minPurchase: map['minPurchase'] as int?,
      maxDiscount: map['maxDiscount'] as int?,
      termsAndConditions: map['termsAndConditions']?.toString(),
      priority: (map['priority'] as num?)?.toInt() ?? 0,
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();

    // Firestore Timestamp object (cloud_firestore package)
    try {
      if (value.runtimeType.toString().contains('Timestamp')) {
        // Get seconds field from Timestamp
        final dynamic timestamp = value;
        final seconds = timestamp.seconds;
        final nanoseconds = timestamp.nanoseconds ?? 0;
        return DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000 + (nanoseconds / 1000000).round(),
        );
      }
    } catch (e) {
      print('Error parsing Timestamp: $e');
    }

    // String ISO format
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        print('Error parsing date string: $e');
      }
    }

    // DateTime object
    if (value is DateTime) return value;

    print(
      'Warning: Could not parse date, using current time. Value type: ${value.runtimeType}',
    );
    return DateTime.now();
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'type': type,
    'discountPercent': discountPercent,
    'discountAmount': discountAmount,
    'voucherCode': voucherCode,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'isActive': isActive,
    'targetService': targetService,
    'minPurchase': minPurchase,
    'maxDiscount': maxDiscount,
    'termsAndConditions': termsAndConditions,
    'priority': priority,
  }..removeWhere((k, v) => v == null);

  bool get isValid {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  String get formattedDiscount {
    if (discountPercent != null) {
      return 'Giảm ${discountPercent}%';
    } else if (discountAmount != null) {
      return 'Giảm ${_formatPrice(discountAmount!)}đ';
    }
    return 'Ưu đãi';
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
