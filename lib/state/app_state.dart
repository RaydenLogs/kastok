import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/accent_options.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/database_helper.dart';
import 'security_state.dart';
import '../models/expense.dart';
import '../models/product.dart';
import '../models/shop_profile.dart';
import '../models/transaction.dart';

/// State terpusat aplikasi Kastok (produk, transaksi, pengeluaran, kategori, profil, dan tema).
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  final List<Product> products = [];
  final List<Trx> transactions = []; // Urutan terbaru di indeks 0
  final List<Expense> expenses = [];
  final List<String> categories = [];
  final Map<String, String?> categoryImages = {};
  final Map<String, String?> categoryDescriptions = {};

  ThemeMode themeMode = ThemeMode.light;

  /// Warna aplikasi: id pilihan ([kAccentOptions]) atau [kCustomAccentId], plus warna kustom.
  String accentId = kDefaultAccentId;
  Color customAccent = kDefaultAccentColor;
  ShopProfile profile = ShopProfile.defaultProfile;

  int _nextTrxId = 1;
  int _lastGeneratedId = 0;
  bool isInitialized = false;
  Future<void>? _initialization;
  bool _categoryOpRunning = false;

  // Antrean penulisan DB agar operasi berurutan dan tidak saling balapan.
  Future<void> _writeQueue = Future<void>.value();

  Future<void> _enqueueWrite(Future<void> Function() task) {
    _writeQueue = _writeQueue.then((_) => task()).catchError((Object _) {
      // Menjaga antrean tetap hidup jika salah satu operasi gagal.
    });
    return _writeQueue;
  }

  /// Menghasilkan ID integer unik berbasis timestamp tanpa risiko tabrakan milidetik.
  int generateId(Iterable<int> existingIds) {
    var maxExisting = _lastGeneratedId;
    for (final id in existingIds) {
      if (id > maxExisting) maxExisting = id;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastGeneratedId = math.max(now, maxExisting + 1);
    return _lastGeneratedId;
  }

  int nextProductId() => generateId(products.map((p) => p.id));
  int nextExpenseId() => generateId(expenses.map((e) => e.id));

  /// Memuat seluruh data awal dari SQLite dan SharedPreferences.
  Future<void> initialize() {
    return _initialization ??= _initialize().catchError((Object error) {
      _initialization = null;
      throw error;
    });
  }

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

    accentId = prefs.getString('accent_id') ?? kDefaultAccentId;
    final savedCustom = prefs.getInt('accent_custom');
    if (savedCustom != null) customAccent = Color(savedCustom);
    if (accentId != kCustomAccentId && accentOptionById(accentId) == null) {
      accentId = kDefaultAccentId; // Id tidak dikenal
    }
    _applyPalette();

    await _loadCategories(db);
    await _loadProfile(db);
    await _loadProducts(db);
    await _loadExpenses(db);
    await _loadTransactions(db);

    isInitialized = true;
    notifyListeners();
  }

  Future<void> _loadCategories(DatabaseHelper db) async {
    final rows = await db.getCategories();
    categoryImages.clear();
    categoryDescriptions.clear();
    categories.clear();
    for (final row in rows) {
      final name = row['name'] as String;
      categories.add(name);
      categoryImages[name] = row['image_path'] as String?;
      categoryDescriptions[name] = row['description'] as String?;
    }
    categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Future<void> _loadProfile(DatabaseHelper db) async {
    final row = await db.getProfile();
    if (row == null || _isLegacyPlaceholder(row)) {
      profile = ShopProfile.defaultProfile;
      await db.upsertProfile(profile.toMap());
    } else {
      profile = ShopProfile.fromMap(row);
    }
  }

  Future<void> _loadProducts(DatabaseHelper db) async {
    final rows = await db.getProducts();
    products
      ..clear()
      ..addAll(rows.map(Product.fromMap));

    // Pastikan kategori yang masih dipakai produk tetap terdaftar di daftar kategori.
    var added = false;
    for (final product in products) {
      final cat = product.category.trim();
      if (cat.isEmpty) continue;
      if (!categories.any((c) => c.toLowerCase() == cat.toLowerCase())) {
        categories.add(cat);
        categoryImages.putIfAbsent(cat, () => null);
        categoryDescriptions.putIfAbsent(cat, () => null);
        await db.addCategory(cat);
        added = true;
      }
    }
    if (added) {
      categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    }
  }

  Future<void> _loadExpenses(DatabaseHelper db) async {
    final rows = await db.getExpenses();
    expenses
      ..clear()
      ..addAll(rows.map(Expense.fromMap));
  }

  Future<void> _loadTransactions(DatabaseHelper db) async {
    final rows = await db.getTransactions();
    final loaded = rows.map(Trx.fromMap).toList();

    // Hitung ulang nomor urut harian secara kronologis agar selalu rapi.
    loaded.sort((a, b) => a.time.compareTo(b.time));
    final dailyCounters = <String, int>{};
    final normalized = <Trx>[];

    for (final trx in loaded) {
      final dateKey = '${trx.time.year}-${trx.time.month}-${trx.time.day}';
      final seq = dailyCounters[dateKey] ?? 0;
      dailyCounters[dateKey] = seq + 1;
      normalized.add(
        Trx(
          id: trx.id,
          time: trx.time,
          items: trx.items,
          paid: trx.paid,
          sequence: seq,
        ),
      );
    }

    transactions
      ..clear()
      ..addAll(normalized.reversed);

    if (transactions.isNotEmpty) {
      final maxId = transactions.map((t) => t.id).reduce(math.max);
      if (maxId >= _nextTrxId) _nextTrxId = maxId + 1;
    }
  }

  bool _isLegacyPlaceholder(Map<String, Object?> row) =>
      row['name'] == 'Nama' &&
      row['shop'] == 'Toko' &&
      row['role'] == 'Kasir' &&
      row['address'] == 'Alamat' &&
      row['photo_path'] == null;

  // ---- Produk ----

  /// Mengembalikan `null` jika produk tidak ditemukan (misalnya sudah dihapus).
  Product? findProduct(int id) {
    final index = products.indexWhere((p) => p.id == id);
    return index == -1 ? null : products[index];
  }

  void upsertProduct(Product product) {
    final index = products.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      products.add(product);
    } else {
      products[index] = product;
    }
    _enqueueWrite(() => DatabaseHelper.instance.upsertProduct(product.toMap()));
    notifyListeners();
  }

  void deleteProduct(int id) {
    products.removeWhere((p) => p.id == id);
    _enqueueWrite(() => DatabaseHelper.instance.deleteProduct(id));
    notifyListeners();
  }

  /// Mengubah stok produk dengan batas bawah 0. Mengembalikan `true` jika berubah.
  bool adjustStock(int id, int delta) {
    if (delta == 0) return false;
    final index = products.indexWhere((p) => p.id == id);
    if (index == -1) return false;

    final nextStock = math.max(0, products[index].stock + delta);
    products[index] = products[index].copyWith(stock: nextStock);

    final updated = products[index];
    _enqueueWrite(() => DatabaseHelper.instance.upsertProduct(updated.toMap()));
    notifyListeners();
    return true;
  }

  // ---- Transaksi ----

  /// Memproses pembayaran keranjang dan mengurangi stok.
  /// Mengembalikan ID transaksi (>= 1) jika berhasil, atau -1 jika keranjang tidak valid.
  int checkout(Map<int, int> cart, int paid) {
    final items = <TrxItem>[];
    final pendingStockUpdates = <int, int>{};
    var computedTotal = 0;

    for (final entry in cart.entries) {
      final qty = entry.value;
      if (qty <= 0) continue;

      final product = findProduct(entry.key);
      if (product == null || product.stock < qty) continue;

      final item = TrxItem(product.id, product.name, qty, product.price);
      items.add(item);
      computedTotal += item.subtotal;
      pendingStockUpdates[product.id] = qty;
    }

    if (items.isEmpty || paid < computedTotal) return -1;

    // Kurangi stok di memori hanya setelah seluruh item dan pembayaran tervalidasi.
    for (final entry in pendingStockUpdates.entries) {
      final index = products.indexWhere((p) => p.id == entry.key);
      if (index == -1) continue;
      final nextStock = math.max(0, products[index].stock - entry.value);
      products[index] = products[index].copyWith(stock: nextStock);
    }

    final id = _nextTrxId++;
    final now = DateTime.now();

    // Cari sequence terbesar hari ini + 1 agar kode struk tidak bentrok walau ada riwayat terhapus.
    var maxTodaySeq = -1;
    for (final trx in transactions) {
      if (_isSameDay(trx.time, now) && trx.sequence > maxTodaySeq) {
        maxTodaySeq = trx.sequence;
      }
    }

    final trx = Trx(
      id: id,
      time: now,
      items: items,
      paid: paid,
      sequence: maxTodaySeq + 1,
    );
    transactions.insert(0, trx);

    final itemMaps = items.map((i) => i.toMap()).toList();
    _enqueueWrite(
      () => DatabaseHelper.instance.insertTransaction(
        id: id,
        time: trx.time.millisecondsSinceEpoch,
        paid: paid,
        dailyOrder: trx.sequence,
        items: itemMaps,
      ),
    );
    notifyListeners();
    return id;
  }

  void deleteTransaction(int id) {
    transactions.removeWhere((t) => t.id == id);
    _enqueueWrite(() => DatabaseHelper.instance.deleteTransaction(id));
    notifyListeners();
  }

  // ---- Pengeluaran ----

  void addExpense(Expense expense) {
    expenses.insert(0, expense);
    _enqueueWrite(() => DatabaseHelper.instance.upsertExpense(expense.toMap()));
    notifyListeners();
  }

  void updateExpense(Expense expense) {
    final index = expenses.indexWhere((item) => item.id == expense.id);
    if (index != -1) expenses[index] = expense;
    _enqueueWrite(() => DatabaseHelper.instance.upsertExpense(expense.toMap()));
    notifyListeners();
  }

  void deleteExpense(int id) {
    expenses.removeWhere((e) => e.id == id);
    _enqueueWrite(() => DatabaseHelper.instance.deleteExpense(id));
    notifyListeners();
  }

  // ---- Profil, Kategori & Pengaturan ----

  void saveProfile(ShopProfile updated) {
    profile = updated;
    _enqueueWrite(() => DatabaseHelper.instance.upsertProfile(updated.toMap()));
    notifyListeners();
  }

  /// Jumlah produk yang terdaftar pada kategori tertentu.
  int productCountOf(String category) =>
      products.where((p) => p.category == category).length;

  Future<String?> addCategory(
    String name, {
    String? imagePath,
    String? description,
  }) async {
    if (_categoryOpRunning) return null;
    _categoryOpRunning = true;

    try {
      final normalized = name.trim();
      if (normalized.isEmpty) return null;

      for (final existing in categories) {
        if (existing.toLowerCase() == normalized.toLowerCase()) {
          if (imagePath != null) {
            await DatabaseHelper.instance.updateCategoryImage(
              existing,
              imagePath,
            );
            categoryImages[existing] = imagePath;
            notifyListeners();
          }
          return existing;
        }
      }

      final desc = description?.trim();
      final cleanDesc = (desc == null || desc.isEmpty) ? null : desc;
      await DatabaseHelper.instance.addCategory(
        normalized,
        imagePath: imagePath,
        description: cleanDesc,
      );
      categories.add(normalized);
      categoryImages[normalized] = imagePath;
      categoryDescriptions[normalized] = cleanDesc;
      categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      notifyListeners();
      return normalized;
    } catch (_) {
      return null;
    } finally {
      _categoryOpRunning = false;
    }
  }

  Future<void> updateCategoryImage(String name, String? imagePath) async {
    await DatabaseHelper.instance.updateCategoryImage(name, imagePath);
    categoryImages[name] = imagePath;
    notifyListeners();
  }

  /// Mengubah data kategori. Mengembalikan pesan galat, atau `null` jika berhasil.
  Future<String?> updateCategory(
    String oldName, {
    required String newName,
    String? imagePath,
    String? description,
  }) async {
    final name = newName.trim();
    if (name.isEmpty) return 'Nama kategori wajib diisi';
    final taken = categories.any(
      (c) => c != oldName && c.toLowerCase() == name.toLowerCase(),
    );
    if (taken) return 'Nama kategori sudah dipakai';

    final desc = description?.trim();
    final cleanDesc = (desc == null || desc.isEmpty) ? null : desc;
    final path = (imagePath == null || imagePath.trim().isEmpty)
        ? null
        : imagePath;

    final oldImage = categoryImages[oldName];
    final oldDesc = categoryDescriptions[oldName];

    // Ubah di memori lebih dulu agar simpan produk berikutnya sudah memakai nama baru,
    // lalu tulis ke DB lewat antrean yang sama supaya urutannya terjaga.
    _applyCategoryRename(oldName, name, path, cleanDesc);
    notifyListeners();

    Object? failure;
    await _enqueueWrite(() async {
      try {
        await DatabaseHelper.instance.updateCategory(
          oldName,
          newName: name,
          imagePath: path,
          description: cleanDesc,
        );
      } catch (e) {
        failure = e;
      }
    });

    if (failure != null) {
      _applyCategoryRename(name, oldName, oldImage, oldDesc); // Batalkan
      notifyListeners();
      return 'Gagal menyimpan kategori';
    }
    return null;
  }

  void _applyCategoryRename(
    String from,
    String to,
    String? image,
    String? description,
  ) {
    final index = categories.indexOf(from);
    if (index != -1) categories[index] = to;
    categoryImages.remove(from);
    categoryDescriptions.remove(from);
    categoryImages[to] = image;
    categoryDescriptions[to] = description;
    categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    if (from != to) {
      for (var i = 0; i < products.length; i++) {
        if (products[i].category == from) {
          products[i] = products[i].copyWith(
            category: to,
            icon: categoryIcon(to),
          );
        }
      }
    }
  }

  /// Menghapus kategori hanya jika tidak punya produk. Mengembalikan `false` jika diblokir.
  Future<bool> deleteCategory(String name) async {
    if (productCountOf(name) > 0) return false;
    categories.remove(name);
    categoryImages.remove(name);
    categoryDescriptions.remove(name);
    await DatabaseHelper.instance.deleteCategory(name);
    notifyListeners();
    return true;
  }

  /// Warna aksen yang sedang dipilih.
  Color get accentColor => accentId == kCustomAccentId
      ? customAccent
      : (accentOptionById(accentId)?.color ?? kDefaultAccentColor);

  /// Nama pilihan warna untuk ditampilkan di menu.
  String get accentLabel => accentId == kCustomAccentId
      ? 'Kustom'
      : (accentOptionById(accentId)?.label ?? 'Oranye');

  void _applyPalette() {
    AppColors.apply(accentColor, isDark: themeMode == ThemeMode.dark);
  }

  /// Membangun ulang seluruh pohon widget tanpa menghilangkan state (keranjang, scroll, dll.).
  void _repaintApp() {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
  }

  /// Mengganti warna aplikasi. Untuk warna kustom, isi [custom] dengan id [kCustomAccentId].
  Future<void> setAccent(String id, {Color? custom}) async {
    if (id == kCustomAccentId) {
      if (custom == null) return;
      customAccent = custom;
    } else if (accentOptionById(id) == null) {
      return;
    }
    accentId = id;
    _applyPalette();

    // Simpan dulu sebelum UI diperbarui agar pilihan tidak hilang jika aplikasi langsung ditutup.
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('accent_id', accentId);
      await prefs.setInt('accent_custom', customAccent.toARGB32());
    } catch (_) {
      // Gagal menyimpan tidak boleh menghalangi perubahan tampilan.
    }

    notifyListeners();
    _repaintApp();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    _applyPalette();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'theme_mode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
    notifyListeners();
    _repaintApp();
  }

  Future<void> resetAllData() async {
    await _writeQueue;
    await DatabaseHelper.instance.clearAllData();

    products.clear();
    transactions.clear();
    expenses.clear();
    categories.clear();
    categoryImages.clear();
    categoryDescriptions.clear();
    themeMode = ThemeMode.light;
    accentId = kDefaultAccentId;
    customAccent = kDefaultAccentColor;
    _applyPalette();
    profile = ShopProfile.defaultProfile;
    _nextTrxId = 1;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', 'light');
    await prefs.remove('accent_id');
    await prefs.remove('accent_custom');
    await SecurityState.instance.reset();
    await DatabaseHelper.instance.upsertProfile(profile.toMap());
    notifyListeners();
    _repaintApp();
  }

  // ---- Ringkasan & Laporan ----

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isToday(DateTime time) => _isSameDay(time, DateTime.now());

  List<Trx> get todayTrx =>
      transactions.where((t) => _isToday(t.time)).toList();

  int get todayOmset => todayTrx.fold(0, (sum, t) => sum + t.total);
  int get todayItems => todayTrx.fold(0, (sum, t) => sum + t.count);
  int get todayExpense => expenses
      .where((e) => _isToday(e.time))
      .fold(0, (sum, e) => sum + e.amount);

  List<BestSeller> bestSellers({String category = 'Semua'}) {
    final qtyMap = <int, int>{};
    final revenueMap = <int, int>{};

    for (final trx in transactions) {
      for (final item in trx.items) {
        qtyMap[item.productId] = (qtyMap[item.productId] ?? 0) + item.qty;
        revenueMap[item.productId] =
            (revenueMap[item.productId] ?? 0) + item.subtotal;
      }
    }

    final productById = {for (final p in products) p.id: p};
    final result = <BestSeller>[];

    for (final entry in qtyMap.entries) {
      final product = productById[entry.key];
      if (product == null) continue;
      if (category != 'Semua' && product.category != category) continue;
      result.add(BestSeller(product, entry.value, revenueMap[entry.key] ?? 0));
    }

    result.sort((a, b) {
      final qtyCmp = b.qty.compareTo(a.qty);
      if (qtyCmp != 0) return qtyCmp;
      final revCmp = b.revenue.compareTo(a.revenue);
      return revCmp != 0
          ? revCmp
          : a.product.name.toLowerCase().compareTo(b.product.name.toLowerCase());
    });
    return result;
  }

  /// Menghitung seri data diagram batang omset berdasarkan rentang waktu dari transaksi nyata.
  ChartSeries omsetSeries(OmsetRange range) {
    final now = DateTime.now();

    switch (range) {
      case OmsetRange.hour:
        final values = List.filled(6, 0);
        for (final t in transactions) {
          final minutesAgo = now.difference(t.time).inMinutes;
          if (minutesAgo < 0 || minutesAgo >= 60) continue;
          values[5 - (minutesAgo ~/ 10)] += t.total;
        }
        return ChartSeries(
          const ['-50m', '-40m', '-30m', '-20m', '-10m', 'Kini'],
          values,
        );

      case OmsetRange.day:
        final values = List.filled(8, 0);
        for (final t in todayTrx) {
          final bucket = math.min(7, math.max(0, (t.time.hour - 6) ~/ 2));
          values[bucket] += t.total;
        }
        return ChartSeries(
          const ['06', '08', '10', '12', '14', '16', '18', '20'],
          values,
        );

      case OmsetRange.week:
        const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        final todayStart = DateTime(now.year, now.month, now.day);
        final labels = <String>[];
        final values = List.filled(7, 0);

        for (var i = 0; i < 7; i++) {
          final date = todayStart.subtract(Duration(days: 6 - i));
          labels.add(dayNames[date.weekday - 1]);
        }

        for (final t in transactions) {
          final trxDate = DateTime(t.time.year, t.time.month, t.time.day);
          final daysAgo = todayStart.difference(trxDate).inDays;
          if (daysAgo < 0 || daysAgo >= 7) continue;
          values[6 - daysAgo] += t.total;
        }
        return ChartSeries(labels, values);

      case OmsetRange.month:
        final todayStart = DateTime(now.year, now.month, now.day);
        final values = List.filled(4, 0);

        for (final t in transactions) {
          final trxDate = DateTime(t.time.year, t.time.month, t.time.day);
          final daysAgo = todayStart.difference(trxDate).inDays;
          if (daysAgo < 0 || daysAgo >= 28) continue;
          final weekIndex = 3 - (daysAgo ~/ 7);
          values[weekIndex] += t.total;
        }
        return ChartSeries(const ['Mg 1', 'Mg 2', 'Mg 3', 'Mg 4'], values);

      case OmsetRange.year:
        const monthNames = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
        ];
        final labels = <String>[];
        final values = List.filled(12, 0);

        // Urutkan 12 bulan terakhir hingga bulan ini.
        for (var i = 11; i >= 0; i--) {
          final targetMonth = DateTime(now.year, now.month - i, 1);
          labels.add(monthNames[targetMonth.month - 1]);
        }

        for (final t in transactions) {
          final monthsDiff =
              (now.year - t.time.year) * 12 + (now.month - t.time.month);
          if (monthsDiff < 0 || monthsDiff >= 12) continue;
          values[11 - monthsDiff] += t.total;
        }
        return ChartSeries(labels, values);
    }
  }
}
