class LodgingDeal {
  final String id;
  final String imageUrl;
  final String category; // 'hotel', 'homestay', 'guesthouse'
  final String title;
  final String? description;
  final bool isActive;
  final int priority;

  const LodgingDeal({
    required this.id,
    required this.imageUrl,
    required this.category,
    required this.title,
    this.description,
    this.isActive = true,
    this.priority = 0,
  });

  factory LodgingDeal.fromMap(String id, Map<String, dynamic> map) {
    return LodgingDeal(
      id: id,
      imageUrl: map['imageUrl']?.toString() ?? '',
      category: map['category']?.toString() ?? 'hotel',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString(),
      isActive: map['isActive'] == true,
      priority: (map['priority'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'imageUrl': imageUrl,
    'category': category,
    'title': title,
    'description': description,
    'isActive': isActive,
    'priority': priority,
  }..removeWhere((k, v) => v == null);
}

class Lodging {
  final String id;
  final String title;
  final String image;
  final double rating;
  final String? bookedLabel; // e.g. '1K+'
  final String priceText;
  final String? oldPriceText;
  final String location;
  final String? description;
  final List<RoomPackage>? packages;

  const Lodging({
    required this.id,
    required this.title,
    required this.image,
    required this.rating,
    required this.priceText,
    required this.location,
    this.bookedLabel,
    this.oldPriceText,
    this.description,
    this.packages,
  });

  factory Lodging.fromMap(String id, Map<String, dynamic> map) {
    return Lodging(
      id: id,
      title: map['title']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      rating: (map['rating'] is int)
          ? (map['rating'] as int).toDouble()
          : (map['rating'] as num?)?.toDouble() ?? 0.0,
      bookedLabel: map['booked']?.toString(),
      priceText: map['price']?.toString() ?? '',
      oldPriceText: map['oldPrice']?.toString(),
      location: map['location']?.toString() ?? '',
      description: map['description']?.toString(),
      packages: (map['packages'] as List?)
          ?.map((e) => RoomPackage.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'image': image,
    'rating': rating,
    'booked': bookedLabel,
    'price': priceText,
    'oldPrice': oldPriceText,
    'location': location,
    'description': description,
    'packages': packages?.map((e) => e.toMap()).toList(),
  }..removeWhere((k, v) => v == null);
}

class RoomPackage {
  final String name;
  final String desc;
  final String priceText;

  const RoomPackage({
    required this.name,
    required this.desc,
    required this.priceText,
  });

  factory RoomPackage.fromMap(Map<String, dynamic> map) => RoomPackage(
    name: map['name']?.toString() ?? '',
    desc: map['desc']?.toString() ?? '',
    priceText: map['price']?.toString() ?? '',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'desc': desc,
    'price': priceText,
  };
}
