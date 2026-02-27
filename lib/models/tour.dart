class ItineraryItem {
  final String title;
  final String time;
  final String? image;

  const ItineraryItem({required this.title, required this.time, this.image});

  factory ItineraryItem.fromMap(Map<String, dynamic> map) {
    return ItineraryItem(
      title: map['title']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
      image: map['image']?.toString(),
    );
  }

  Map<String, dynamic> toMap() =>
      {'title': title, 'time': time, 'image': image}
        ..removeWhere((k, v) => v == null);
}

class Tour {
  final String id;
  final String title;
  final String image;
  final String priceText; // e.g. 'đ 22.250.000'
  final double rating;
  final int reviews;
  final List<String> locations; // e.g. ['Hà Nội','Hạ Long','Tràng An']
  final int? days; // total days if multi-day tour
  final String? description;
  final List<String>? categories;
  final Map<String, List<ItineraryItem>>?
  itinerary; // Map with day keys (day1, day2, etc), each has list of activities

  const Tour({
    required this.id,
    required this.title,
    required this.image,
    required this.priceText,
    required this.rating,
    required this.reviews,
    this.locations = const [],
    this.days,
    this.description,
    this.categories,
    this.itinerary,
  });

  factory Tour.fromMap(String id, Map<String, dynamic> map) {
    Map<String, List<ItineraryItem>>? itinerary;
    if (map['itinerary'] is Map) {
      final itineraryMap = map['itinerary'] as Map<String, dynamic>;
      itinerary = {};
      itineraryMap.forEach((key, value) {
        if (value is List) {
          itinerary![key] = value
              .map(
                (item) => ItineraryItem.fromMap(item as Map<String, dynamic>),
              )
              .toList();
        }
      });
    }

    return Tour(
      id: id,
      title: map['title']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      priceText: map['price']?.toString() ?? map['priceText']?.toString() ?? '',
      rating: (map['rating'] is int)
          ? (map['rating'] as int).toDouble()
          : (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: (map['reviews'] is String)
          ? int.tryParse(map['reviews']) ?? 0
          : (map['reviews'] as num?)?.toInt() ?? 0,
      locations:
          (map['locations'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      days: (map['days'] as num?)?.toInt(),
      description: map['description']?.toString(),
      categories: (map['categories'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      itinerary: itinerary,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'image': image,
      'price': priceText,
      'rating': rating,
      'reviews': reviews,
      'locations': locations,
      'days': days,
      'description': description,
      'categories': categories,
      'itinerary': itinerary?.map(
        (key, value) =>
            MapEntry(key, value.map((item) => item.toMap()).toList()),
      ),
    }..removeWhere((key, value) => value == null);
  }
}
