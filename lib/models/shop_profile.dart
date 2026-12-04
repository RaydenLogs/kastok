/// Profil kasir dan informasi toko yang ditampilkan di header dan sidebar.
class ShopProfile {
  const ShopProfile({
    required this.name,
    required this.shop,
    required this.role,
    required this.address,
    this.photoPath,
  });

  static const defaultProfile = ShopProfile(
    name: 'Nama',
    shop: 'Nama Toko',
    role: 'kasir',
    address: 'Alamat',
  );

  final String name;
  final String shop;
  final String role;
  final String address;
  final String? photoPath;

  ShopProfile copyWith({
    String? name,
    String? shop,
    String? role,
    String? address,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return ShopProfile(
      name: name ?? this.name,
      shop: shop ?? this.shop,
      role: role ?? this.role,
      address: address ?? this.address,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, Object?> toMap() => {
    'name': name,
    'shop': shop,
    'role': role,
    'address': address,
    'photo_path': photoPath,
  };

  factory ShopProfile.fromMap(Map<String, Object?> row) => ShopProfile(
    name: (row['name'] as String?) ?? defaultProfile.name,
    shop: (row['shop'] as String?) ?? defaultProfile.shop,
    role: (row['role'] as String?) ?? defaultProfile.role,
    address: (row['address'] as String?) ?? defaultProfile.address,
    photoPath: row['photo_path'] as String?,
  );
}
