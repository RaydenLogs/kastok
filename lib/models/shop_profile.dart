/// Profil kasir dan informasi toko yang ditampilkan di header, sidebar, dan struk.
class ShopProfile {
  const ShopProfile({
    required this.name,
    required this.shop,
    required this.role,
    required this.address,
    this.photoPath,
    this.phone = '',
    this.receiptFooter = 'Terima kasih telah berbelanja!',
    this.receiptLogoPath,
    this.showReceiptLogo = false,
    this.currencySymbol = 'Rp',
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
  final String phone;
  final String receiptFooter;
  final String? receiptLogoPath;
  final bool showReceiptLogo;
  final String currencySymbol;

  ShopProfile copyWith({
    String? name,
    String? shop,
    String? role,
    String? address,
    String? photoPath,
    bool clearPhoto = false,
    String? phone,
    String? receiptFooter,
    String? receiptLogoPath,
    bool clearReceiptLogo = false,
    bool? showReceiptLogo,
    String? currencySymbol,
  }) {
    return ShopProfile(
      name: name ?? this.name,
      shop: shop ?? this.shop,
      role: role ?? this.role,
      address: address ?? this.address,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      phone: phone ?? this.phone,
      receiptFooter: receiptFooter ?? this.receiptFooter,
      receiptLogoPath: clearReceiptLogo
          ? null
          : (receiptLogoPath ?? this.receiptLogoPath),
      showReceiptLogo: showReceiptLogo ?? this.showReceiptLogo,
      currencySymbol: currencySymbol ?? this.currencySymbol,
    );
  }

  Map<String, Object?> toMap() => {
    'name': name,
    'shop': shop,
    'role': role,
    'address': address,
    'photo_path': photoPath,
    'phone': phone,
    'receipt_footer': receiptFooter,
    'receipt_logo_path': receiptLogoPath,
    'show_receipt_logo': showReceiptLogo ? 1 : 0,
    'currency_symbol': currencySymbol,
  };

  factory ShopProfile.fromMap(Map<String, Object?> row) => ShopProfile(
    name: (row['name'] as String?) ?? defaultProfile.name,
    shop: (row['shop'] as String?) ?? defaultProfile.shop,
    role: (row['role'] as String?) ?? defaultProfile.role,
    address: (row['address'] as String?) ?? defaultProfile.address,
    photoPath: row['photo_path'] as String?,
    phone: (row['phone'] as String?) ?? '',
    receiptFooter:
        (row['receipt_footer'] as String?) ?? defaultProfile.receiptFooter,
    receiptLogoPath: row['receipt_logo_path'] as String?,
    showReceiptLogo: (row['show_receipt_logo'] as int?) == 1,
    currencySymbol:
        (row['currency_symbol'] as String?) ?? defaultProfile.currencySymbol,
  );
}
