class UserProfile {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String address;
  final String gender; // Nam, Nữ, Khác
  final String dateOfBirth; // dd/MM/yyyy
  final String favoritePlace;
  final String? avatar;

  const UserProfile({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.address,
    required this.gender,
    required this.dateOfBirth,
    required this.favoritePlace,
    this.avatar,
  });

  factory UserProfile.fromMap(String id, Map<String, dynamic> map) {
    return UserProfile(
      id: id,
      email: map['email']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      gender: map['gender']?.toString() ?? '',
      dateOfBirth: map['dateOfBirth']?.toString() ?? '',
      favoritePlace: map['favoritePlace']?.toString() ?? '',
      avatar: map['avatar']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'name': name,
    'phone': phone,
    'address': address,
    'gender': gender,
    'dateOfBirth': dateOfBirth,
    'favoritePlace': favoritePlace,
    'avatar': avatar,
  }..removeWhere((k, v) => v == null);
}
