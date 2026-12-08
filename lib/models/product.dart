import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';

/// Mode penyesuaian stok pada bottom sheet stok.
enum StockMode { add, reduce }

/// Filter ketersediaan stok untuk pencarian produk.
enum StockStatus { all, available, low, out }

/// Pilihan urutan daftar produk.
enum ProductSort {
  defaultOrder,
  stockAsc,
  stockDesc,
  nameAsc,
  priceAsc,
  priceDesc,
}

String sortLabel(ProductSort sort) => switch (sort) {
  ProductSort.defaultOrder => 'Bawaan',
  ProductSort.stockAsc => 'Stok tersedikit',
  ProductSort.stockDesc => 'Stok terbanyak',
  ProductSort.nameAsc => 'Nama A-Z',
  ProductSort.priceAsc => 'Harga termurah',
  ProductSort.priceDesc => 'Harga termahal',
};

/// Representasi barang dagangan yang tersimpan di database lokal.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.minStock = 5,
    required this.category,
    required this.icon,
    this.imagePath,
  });

  final int id;
  final String name;
  final int price;
  final int stock;
  final int minStock;
  final String category;
  final IconData icon;
  final String? imagePath;

  /// Bernilai true jika stok benar-benar kosong.
  bool get isOut => stock <= 0;

  /// Bernilai true jika stok berada di batas minimum atau habis.
  bool get isLow => stock <= minStock;

  Product copyWith({
    int? id,
    String? name,
    int? price,
    int? stock,
    int? minStock,
    String? category,
    IconData? icon,
    String? imagePath,
    bool clearImage = false,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'stock': stock,
    'min_stock': minStock,
    'category': category,
    'image_path': imagePath,
  };

  factory Product.fromMap(Map<String, Object?> row) {
    final category = (row['category'] as String?) ?? '';
    return Product(
      id: row['id'] as int,
      name: (row['name'] as String?) ?? '',
      price: (row['price'] as int?) ?? 0,
      stock: (row['stock'] as int?) ?? 0,
      minStock: (row['min_stock'] as int?) ?? 5,
      category: category,
      icon: categoryIcon(category),
      imagePath: row['image_path'] as String?,
    );
  }
}

/// Kriteria filter dan pengurutan daftar produk di halaman Kasir dan Stok.
class ProductFilter {
  const ProductFilter({
    this.category = 'Semua',
    this.status = StockStatus.all,
    this.minPrice = 0,
    this.maxPrice,
    this.sort = ProductSort.defaultOrder,
  });

  final String category;
  final StockStatus status;
  final int minPrice;

  /// Batas harga atas; `null` berarti tanpa batas atas.
  final int? maxPrice;
  final ProductSort sort;

  bool get isCustom =>
      category != 'Semua' ||
      status != StockStatus.all ||
      minPrice > 0 ||
      maxPrice != null;

  ProductFilter copyWith({
    String? category,
    StockStatus? status,
    int? minPrice,
    int? maxPrice,
    bool clearMaxPrice = false,
    ProductSort? sort,
  }) {
    return ProductFilter(
      category: category ?? this.category,
      status: status ?? this.status,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sort: sort ?? this.sort,
    );
  }

  /// Menyaring dan mengurutkan daftar produk tanpa mengubah list aslinya.
  List<Product> apply(List<Product> source, {String query = ''}) {
    final q = query.trim().toLowerCase();
    final filtered = source.where((p) {
      if (q.isNotEmpty && !p.name.toLowerCase().contains(q)) return false;
      if (category != 'Semua' && p.category != category) return false;
      if (p.price < minPrice) return false;
      final max = maxPrice;
      if (max != null && p.price > max) return false;

      return switch (status) {
        StockStatus.all => true,
        StockStatus.available => !p.isOut,
        StockStatus.low => p.isLow && !p.isOut,
        StockStatus.out => p.isOut,
      };
    }).toList();

    switch (sort) {
      case ProductSort.defaultOrder:
        break;
      case ProductSort.stockAsc:
        filtered.sort((a, b) {
          final cmp = a.stock.compareTo(b.stock);
          return cmp != 0
              ? cmp
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      case ProductSort.stockDesc:
        filtered.sort((a, b) => b.stock.compareTo(a.stock));
      case ProductSort.nameAsc:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case ProductSort.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
    }
    return filtered;
  }
}
