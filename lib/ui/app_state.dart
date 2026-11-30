import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database_helper.dart';
import 'dummy_data.dart';

// State bersama (UI saja). Ganti dengan repository/SQLite di tahap sistem.

enum OmsetRange {
  hour('1 Jam', 'Dalam 1 jam terakhir'),
  day('1 Hari', 'Hari ini'),
  week('1 Minggu', '7 hari terakhir'),
  month('1 Bulan', '4 minggu terakhir'),
  year('1 Tahun', '12 bulan terakhir');

  const OmsetRange(this.label, this.desc);
  final String label;
  final String desc;
}

class ChartSeries {
  const ChartSeries(this.labels, this.values);
  final List<String> labels;
  final List<int> values;
  int get total => values.fold(0, (s, v) => s + v);
}

// Data laporan dibangun sepenuhnya dari transaksi lokal.

class TrxItem {
  const TrxItem(this.productId, this.name, this.qty, this.price);
  final int productId;
  final String name;
  final int qty;
  final int price;
  int get subtotal => qty * price;
}

class Trx {
  const Trx({
    required this.id,
    required this.time,
    required this.items,
    required this.paid,
    this.sequence = 0,
  });
  final int id;
  final DateTime time;
  final List<TrxItem> items;
  final int paid;
  final int sequence;

  String get code {
    final hh = time.day.toString().padLeft(2, '0');
    final bb = time.month.toString().padLeft(2, '0');
    final yyyy = time.year.toString().padLeft(4, '0');
    final xxx = sequence.toString().padLeft(3, '0');
    final clock =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return 'Transaksi #$hh-$bb-$yyyy-$xxx || $clock';
  }

  int get total => items.fold(0, (s, i) => s + i.subtotal);
  int get count => items.fold(0, (s, i) => s + i.qty);
  String get summary => items.map((i) => '${i.qty}x ${i.name}').join(', ');
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.time,
    this.note = '',
  });
  final int id;
  final String title;
  final String category;
  final int amount;
  final DateTime time;
  final String note;
}

class ShopProfile {
  const ShopProfile({
    required this.name,
    required this.shop,
    required this.role,
    required this.address,
    this.photoPath,
  });
  final String name;
  final String shop;
  final String role;
  final String address;
  final String? photoPath;

  ShopProfile copyWith({
    String? name,
    String? shop,
    String? address,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return ShopProfile(
      name: name ?? this.name,
      shop: shop ?? this.shop,
      role: role,
      address: address ?? this.address,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }
}

class BestSeller {
  const BestSeller(this.product, this.qty, this.revenue);
  final Product product;
  final int qty;
  final int revenue;
}

class AppState extends ChangeNotifier {
  AppState._() {
    initialize();
  }
  static final AppState instance = AppState._();

  final List<Product> products = List.of(dummyProducts);
  final List<Trx> transactions = []; // terbaru di depan
  final List<Expense> expenses = [];
  final List<String> categories = [];
  final Map<String, String?> categoryImages = {};
  ThemeMode themeMode = ThemeMode.light;

  ShopProfile profile = const ShopProfile(
    name: 'Nama',
    shop: 'Nama Toko',
    role: 'kasir',
    address: 'Alamat',
  );
  int _nextTrxId = 1;
  bool isInitialized = false;
  Future<void>? _initialization;

  Future<void> initialize() => _initialization ??= _initialize();
  Future<void> _initialize() async {
    final db = DatabaseHelper.instance;
    final prefs = await SharedPreferences.getInstance();

    if (!(prefs.getBool('fresh_start_v1') ?? false)) {
      await db.clearAllData();
      await prefs.setBool('fresh_start_v1', true);
    }

    themeMode = prefs.getString('theme_mode') == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    categories
      ..clear()
      ..addAll(await db.getCategories());
    categoryImages
      ..clear()
      ..addAll(await db.getCategoryImages());

    final profileRow = await db.getProfile();
    if (profileRow == null) {
      await db.upsertProfile(_profileMap(profile));
    } else if (_isLegacyPlaceholder(profileRow)) {
      // Baris default versi lama dianggap "belum diisi", timpa dengan data prototype.
      await db.upsertProfile(_profileMap(profile));
    } else {
      profile = ShopProfile(
        name: profileRow['name'] as String,
        shop: profileRow['shop'] as String,
        role: profileRow['role'] as String,
        address: profileRow['address'] as String,
        photoPath: profileRow['photo_path'] as String?,
      );
    }

    final productRows = await db.getProducts();
    if (productRows.isEmpty) {
      for (final p in dummyProducts) {
        await db.upsertProduct(_productMap(p));
      }
    } else {
      products
        ..clear()
        ..addAll(productRows.map(_productFromMap));
      for (final row in productRows) {
        final category = row['category'] as String;
        if (category.trim().isEmpty) continue;
        if (!categories.any((c) => c.toLowerCase() == category.toLowerCase())) {
          categories.add(category);
          await db.addCategory(category);
        }
      }
      categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    }

    final expenseRows = await db.getExpenses();
    if (expenseRows.isEmpty && expenses.isNotEmpty) {
      for (final e in List<Expense>.of(expenses)) {
        await db.upsertExpense(_expenseMap(e));
      }
    } else {
      expenses
        ..clear()
        ..addAll(expenseRows.map(_expenseFromMap));
    }

    final transactionRows = await db.getTransactions();
    if (transactionRows.isEmpty && transactions.isNotEmpty) {
      for (final trx in List<Trx>.of(transactions)) {
        await db.insertTransaction(
          id: trx.id,
          time: trx.time.millisecondsSinceEpoch,
          paid: trx.paid,
          dailyOrder: trx.sequence,
          items: trx.items
              .map(
                (i) => <String, Object?>{
                  'product_id': i.productId,
                  'name': i.name,
                  'qty': i.qty,
                  'price': i.price,
                },
              )
              .toList(),
        );
      }
    } else {
      transactions
        ..clear()
        ..addAll(transactionRows.map(_transactionFromMap));

      final ascending = [...transactions]
        ..sort((a, b) => a.time.compareTo(b.time));
      final counters = <String, int>{};
      final normalized = <Trx>[];
      for (final trx in ascending) {
        final key = '${trx.time.year}-${trx.time.month}-${trx.time.day}';
        final sequence = counters[key] ?? 0;
        counters[key] = sequence + 1;
        normalized.add(
          Trx(
            id: trx.id,
            time: trx.time,
            items: trx.items,
            paid: trx.paid,
            sequence: sequence,
          ),
        );
      }
      transactions
        ..clear()
        ..addAll(normalized.reversed);
    }

    if (transactions.isNotEmpty) {
      final maxId = transactions.map((t) => t.id).reduce(math.max);
      if (maxId >= _nextTrxId) _nextTrxId = maxId + 1;
    }
    isInitialized = true;
    notifyListeners();
  }

  bool _isLegacyPlaceholder(Map<String, Object?> row) =>
      row['name'] == 'Nama' &&
      row['shop'] == 'Toko' &&
      row['role'] == 'Kasir' &&
      row['address'] == 'Alamat' &&
      row['photo_path'] == null;

  Map<String, Object?> _profileMap(ShopProfile p) => {
    'name': p.name,
    'shop': p.shop,
    'role': p.role,
    'address': p.address,
    'photo_path': p.photoPath,
  };

  Map<String, Object?> _productMap(Product p) => {
    'id': p.id,
    'name': p.name,
    'price': p.price,
    'stock': p.stock,
    'min_stock': p.minStock,
    'category': p.category,
    'image_path': p.imagePath,
  };

  Product _productFromMap(Map<String, Object?> row) => Product(
    id: row['id'] as int,
    name: row['name'] as String,
    price: row['price'] as int,
    stock: row['stock'] as int,
    minStock: row['min_stock'] as int,
    category: row['category'] as String,
    icon: categoryIcon(row['category'] as String),
    imagePath: row['image_path'] as String?,
  );

  Map<String, Object?> _expenseMap(Expense e) => {
    'id': e.id,
    'title': e.title,
    'category': e.category,
    'amount': e.amount,
    'time': e.time.millisecondsSinceEpoch,
    'note': e.note,
  };

  Expense _expenseFromMap(Map<String, Object?> row) => Expense(
    id: row['id'] as int,
    title: row['title'] as String,
    category: row['category'] as String,
    amount: row['amount'] as int,
    time: DateTime.fromMillisecondsSinceEpoch(row['time'] as int),
    note: row['note'] as String,
  );

  Trx _transactionFromMap(Map<String, Object?> row) {
    final itemRows = row['items'] as List<Map<String, Object?>>;
    return Trx(
      id: row['id'] as int,
      time: DateTime.fromMillisecondsSinceEpoch(row['time'] as int),
      paid: row['paid'] as int,
      items: itemRows
          .map(
            (i) => TrxItem(
              i['product_id'] as int,
              i['name'] as String,
              i['qty'] as int,
              i['price'] as int,
            ),
          )
          .toList(),
      sequence: (row['daily_order'] as int?) ?? 0,
    );
  }

  // ---- Produk ----
  // Null bila produk sudah dihapus (mis. masih tersisa di keranjang).
  Product? findProduct(int id) {
    final i = products.indexWhere((p) => p.id == id);
    return i == -1 ? null : products[i];
  }

  void upsertProduct(Product p) {
    final i = products.indexWhere((e) => e.id == p.id);
    if (i == -1) {
      products.add(p);
    } else {
      products[i] = p;
    }
    DatabaseHelper.instance.upsertProduct(_productMap(p));
    notifyListeners();
  }

  void deleteProduct(int id) {
    products.removeWhere((e) => e.id == id);
    DatabaseHelper.instance.deleteProduct(id);
    notifyListeners();
  }

  void _stock(int id, int delta) {
    final i = products.indexWhere((p) => p.id == id);
    if (i == -1) return;
    products[i] = products[i].copyWith(
      stock: math.max(0, products[i].stock + delta),
    );
  }

  void adjustStock(int id, int delta) {
    final i = products.indexWhere((p) => p.id == id);
    if (i == -1) return;

    final current = products[i].stock;
    final next = delta < 0 ? math.max(0, current + delta) : current + delta;
    products[i] = products[i].copyWith(stock: next);
    DatabaseHelper.instance.upsertProduct(_productMap(products[i]));
    notifyListeners();
  }

  // ---- Transaksi ----
  // Mengembalikan -1 bila tidak ada produk valid yang tersisa di keranjang.
  int checkout(Map<int, int> cart, int paid) {
    final items = <TrxItem>[];
    for (final e in cart.entries) {
      final p = findProduct(e.key);
      if (p == null) continue;
      items.add(TrxItem(p.id, p.name, e.value, p.price));
      _stock(p.id, -e.value);
    }
    if (items.isEmpty) return -1;
    final id = _nextTrxId++;
    final now = DateTime.now();
    final sequence = transactions.where((trx) {
      return trx.time.year == now.year &&
          trx.time.month == now.month &&
          trx.time.day == now.day;
    }).length;
    final trx = Trx(
      id: id,
      time: now,
      items: items,
      paid: paid,
      sequence: sequence,
    );
    transactions.insert(0, trx);

    DatabaseHelper.instance.insertTransaction(
      id: id,
      time: trx.time.millisecondsSinceEpoch,
      paid: paid,
      dailyOrder: trx.sequence,
      items: items
          .map(
            (i) => <String, Object?>{
              'product_id': i.productId,
              'name': i.name,
              'qty': i.qty,
              'price': i.price,
            },
          )
          .toList(),
    );
    notifyListeners();
    return id;
  }

  void addExpense(Expense e) {
    expenses.insert(0, e);
    DatabaseHelper.instance.upsertExpense(_expenseMap(e));
    notifyListeners();
  }

  void updateExpense(Expense e) {
    final i = expenses.indexWhere((item) => item.id == e.id);
    if (i != -1) expenses[i] = e;
    DatabaseHelper.instance.upsertExpense(_expenseMap(e));
    notifyListeners();
  }

  void deleteExpense(int id) {
    expenses.removeWhere((e) => e.id == id);
    DatabaseHelper.instance.deleteExpense(id);
    notifyListeners();
  }

  void deleteTransaction(int id) {
    transactions.removeWhere((t) => t.id == id);
    DatabaseHelper.instance.deleteTransaction(id);
    notifyListeners();
  }

  void saveProfile(ShopProfile p) {
    profile = p;
    DatabaseHelper.instance.upsertProfile({
      'name': p.name,
      'shop': p.shop,
      'role': p.role,
      'address': p.address,
      'photo_path': p.photoPath,
    });
    notifyListeners();
  }

  bool _categoryOperationRunning = false;

  Future<String?> addCategory(String name, {String? imagePath}) async {
    if (_categoryOperationRunning) return null;
    _categoryOperationRunning = true;

    final normalized = name.trim();
    if (normalized.isEmpty) {
      _categoryOperationRunning = false;
      return null;
    }

    for (final category in categories) {
      if (category.toLowerCase() == normalized.toLowerCase()) {
        if (imagePath != null) {
          await DatabaseHelper.instance.updateCategoryImage(
            category,
            imagePath,
          );
          categoryImages[category] = imagePath;
          notifyListeners();
        }
        _categoryOperationRunning = false;
        return category;
      }
    }

    try {
      await DatabaseHelper.instance.addCategory(
        normalized,
        imagePath: imagePath,
      );
    } catch (_) {
      _categoryOperationRunning = false;
      return null;
    }
    categories.add(normalized);
    categoryImages[normalized] = imagePath;
    categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    _categoryOperationRunning = false;
    notifyListeners();
    return normalized;
  }

  Future<void> updateCategoryImage(String name, String? imagePath) async {
    await DatabaseHelper.instance.updateCategoryImage(name, imagePath);
    categoryImages[name] = imagePath;
    notifyListeners();
  }

  Future<void> deleteCategory(String name) async {
    categories.remove(name);
    categoryImages.remove(name);
    await DatabaseHelper.instance.deleteCategory(name);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'theme_mode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
    notifyListeners();
  }

  Future<void> resetAllData() async {
    await DatabaseHelper.instance.clearAllData();

    products.clear();
    transactions.clear();
    expenses.clear();
    categories.clear();
    categoryImages.clear();
    themeMode = ThemeMode.light;
    profile = const ShopProfile(name: '', shop: '', role: 'kasir', address: '');
    _nextTrxId = 1;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', 'light');
    await DatabaseHelper.instance.upsertProfile(_profileMap(profile));
    notifyListeners();
  }

  // ---- Ringkasan ----
  bool _isToday(DateTime t) {
    final n = DateTime.now();
    return t.year == n.year && t.month == n.month && t.day == n.day;
  }

  List<Trx> get todayTrx =>
      transactions.where((t) => _isToday(t.time)).toList();
  int get todayOmset => todayTrx.fold(0, (s, t) => s + t.total);
  int get todayItems => todayTrx.fold(0, (s, t) => s + t.count);
  int get todayExpense =>
      expenses.where((e) => _isToday(e.time)).fold(0, (s, e) => s + e.amount);

  List<BestSeller> bestSellers({String category = 'Semua'}) {
    final qty = <int, int>{};
    final rev = <int, int>{};
    for (final t in transactions) {
      for (final i in t.items) {
        qty[i.productId] = (qty[i.productId] ?? 0) + i.qty;
        rev[i.productId] = (rev[i.productId] ?? 0) + i.subtotal;
      }
    }
    final list = <BestSeller>[];
    for (final e in qty.entries) {
      final idx = products.indexWhere((p) => p.id == e.key);
      if (idx == -1) continue;
      final p = products[idx];
      if (category != 'Semua' && p.category != category) continue;
      list.add(BestSeller(p, e.value, rev[e.key] ?? 0));
    }
    list.sort((a, b) => b.qty.compareTo(a.qty));
    return list;
  }

  // Data diagram batang omset. 1 Jam & 1 Hari dari transaksi nyata.
  ChartSeries omsetSeries(OmsetRange r) {
    final now = DateTime.now();
    switch (r) {
      case OmsetRange.hour:
        final v = List.filled(6, 0);
        for (final t in transactions) {
          final m = now.difference(t.time).inMinutes;
          if (m < 0 || m >= 60) continue;
          v[5 - m ~/ 10] += t.total;
        }
        return ChartSeries(const [
          '-50m',
          '-40m',
          '-30m',
          '-20m',
          '-10m',
          'Kini',
        ], v);
      case OmsetRange.day:
        final v = List.filled(8, 0);
        for (final t in todayTrx) {
          final i = math.min(7, math.max(0, (t.time.hour - 6) ~/ 2));
          v[i] += t.total;
        }
        return ChartSeries(const [
          '06',
          '08',
          '10',
          '12',
          '14',
          '16',
          '18',
          '20',
        ], v);
      case OmsetRange.week:
        return ChartSeries(const [
          'Sen',
          'Sel',
          'Rab',
          'Kam',
          'Jum',
          'Sab',
          'Min',
        ], List.filled(7, 0));
      case OmsetRange.month:
        return ChartSeries(const [
          'Mg 1',
          'Mg 2',
          'Mg 3',
          'Mg 4',
        ], List.filled(4, 0));
      case OmsetRange.year:
        return ChartSeries(const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'Mei',
          'Jun',
          'Jul',
          'Agu',
          'Sep',
          'Okt',
          'Nov',
          'Des',
        ], List.filled(12, 0));
    }
  }
}
