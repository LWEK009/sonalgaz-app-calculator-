/// Data model representing a registered Taqa Plus user stored in Hive.
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String passwordHash;
  final String address;
  final String city;
  final String wilaya;
  final String apartmentOrHouse;
  final String residenceType; // 'apartment', 'house', 'commercial'
  final String meterNumber;
  final int householdSize;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.address,
    required this.city,
    required this.wilaya,
    required this.apartmentOrHouse,
    required this.residenceType,
    required this.meterNumber,
    required this.householdSize,
    required this.createdAt,
  });

  /// Returns 1-2 uppercase initials derived from [fullName].
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Formatted single-line address summary.
  String get formattedAddress {
    final segments = <String>[
      if (apartmentOrHouse.trim().isNotEmpty) apartmentOrHouse.trim(),
      if (address.trim().isNotEmpty) address.trim(),
      if (city.trim().isNotEmpty) city.trim(),
      if (wilaya.trim().isNotEmpty) wilaya.trim(),
    ];
    return segments.join(', ');
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? passwordHash,
    String? address,
    String? city,
    String? wilaya,
    String? apartmentOrHouse,
    String? residenceType,
    String? meterNumber,
    int? householdSize,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      address: address ?? this.address,
      city: city ?? this.city,
      wilaya: wilaya ?? this.wilaya,
      apartmentOrHouse: apartmentOrHouse ?? this.apartmentOrHouse,
      residenceType: residenceType ?? this.residenceType,
      meterNumber: meterNumber ?? this.meterNumber,
      householdSize: householdSize ?? this.householdSize,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'passwordHash': passwordHash,
      'address': address,
      'city': city,
      'wilaya': wilaya,
      'apartmentOrHouse': apartmentOrHouse,
      'residenceType': residenceType,
      'meterNumber': meterNumber,
      'householdSize': householdSize,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      fullName: map['fullName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      passwordHash: map['passwordHash']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      wilaya: map['wilaya']?.toString() ?? '',
      apartmentOrHouse: map['apartmentOrHouse']?.toString() ?? '',
      residenceType: map['residenceType']?.toString() ?? 'apartment',
      meterNumber: map['meterNumber']?.toString() ?? '',
      householdSize: (map['householdSize'] is int)
          ? map['householdSize'] as int
          : int.tryParse(map['householdSize']?.toString() ?? '') ?? 1,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
