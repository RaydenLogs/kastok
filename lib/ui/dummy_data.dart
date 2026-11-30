import 'package:flutter/material.dart';

const kCategories = <String>[];

IconData categoryIcon(String c) => switch (c) {
  'Minuman' => Icons.local_cafe_rounded,
  'Snack' => Icons.cookie_rounded,
  _ => Icons.category_rounded,
};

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

  bool get isOut => stock == 0;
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
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

const dummyProducts = <Product>[];
