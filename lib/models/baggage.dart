class BaggageOption {
  final String id;
  final String name;
  final String description;
  final int price;
  final String type; // 'cabin' or 'checked'
  final int maxWeight;

  BaggageOption({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.type,
    required this.maxWeight,
  });

  factory BaggageOption.fromMap(String id, Map<String, dynamic> map) {
    return BaggageOption(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: map['price'] ?? 0,
      type: map['type'] ?? 'cabin',
      maxWeight: map['maxWeight'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'type': type,
      'maxWeight': maxWeight,
    };
  }

  String get formattedPrice {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
