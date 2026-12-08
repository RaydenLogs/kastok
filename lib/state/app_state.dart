import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/services/app_logger.dart';
import '../core/theme/accent_options.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/database_helper.dart';
import 'security_state.dart';
import '../models/expense.dart';
import '../models/note.dart';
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
  final List<Note> notes = [];
  final List<HeldOrder> heldOrders = []; // Pesanan yang ditahan, terbaru di indeks 0

  /// Isi keranjang yang belum dibayar (productId -> qty); disimpan otomatis.
  final Map<int, int> cartDraft = {};

  /// Persen PPN yang terakhir dipakai di layar pembayaran.
  int taxPercent = 11;

  /// Jumlah kolom grid di halaman Catatan (2, 3, atau 4).
  int notesColumns = 2;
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
    _writeQueue = _writeQueue.then((_) => task()).catchError((
      Object error,
      StackTrace stack,
    ) {
      // Menjaga antrean tetap hidup dan mencatat error ke log lokal.
      AppLogger.instance.logError('AppState.writeQueue', error, stack);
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
    taxPercent = (prefs.getInt('tax_percent') ?? 11).clamp(0, 100).toInt();
    _loadCartDraft(prefs.getString('cart_draft'));
    final savedColumns = prefs.getInt('notes_columns');
    if (savedColumns != null && savedColumns >= 2 && savedColumns <= 4) {
      notesColumns = savedColumns;
    }

    await _loadCategories(db);
    await _loadProfile(db);
    await _loadProducts(db);
    await _loadExpenses(db);
    await _loadNotes(db);
    await _loadHeldOrders(db);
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

  Future<void> _loadNotes(DatabaseHelper db) async {
    final rows = await db.getNotes();
    notes
      ..clear()
      ..addAll(rows.map(Note.fromMap));
  }

  Future<void> _loadHeldOrders(DatabaseHelper db) async {
    final rows = await db.getHeldOrders();
    heldOrders.clear();
    for (final row in rows) {
      try {
        final decoded = jsonDecode(row['items'] as String) as Map<String, dynamic>;
        heldOrders.add(
          HeldOrder(
            id: row['id'] as int,
            name: (row['name'] as String?) ?? '',
            items: {
              for (final e in decoded.entries) int.parse(e.key): e.value as int,
            },
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              (row['created_at'] as int?) ?? 0,
            ),
          ),
        );
      } catch (_) {
        // Data pesanan rusak dilewati.
      }
    }
  }

  void _loadCartDraft(String? raw) {
    cartDraft.clear();
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final e in decoded.entries) {
        final qty = e.value as int;
        if (qty > 0) cartDraft[int.parse(e.key)] = qty;
      }
    } catch (_) {
      cartDraft.clear();
    }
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
      normalized.add(trx.copyWith(sequence: seq));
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
      (row['shop'] == 'Toko' || row['shop'] == 'Nama Toko') &&
      (row['role'] == 'Kasir' || row['role'] == 'kasir') &&
      row['address'] == 'Alamat' &&
      row['photo_path'] == null &&
      ((row['phone'] as String?) ?? '').isEmpty &&
      row['receipt_logo_path'] == null;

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
    if (cartDraft.remove(id) != null) {
      saveCartDraft(cartDraft);
    }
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

  /// Subtotal keranjang berdasarkan harga produk saat ini (item yang valid saja).
  int cartSubtotal(Map<int, int> cart) => cart.entries.fold(0, (sum, entry) {
    final product = findProduct(entry.key);
    return product == null ? sum : sum + product.price * entry.value;
  });

  /// Memproses pembayaran keranjang dan mengurangi stok.
  /// Mengembalikan ID transaksi (>= 1) jika berhasil, atau -1 jika keranjang/pembayaran tidak valid.
  int checkout(Map<int, int> cart, CheckoutOptions options) {
    final items = <TrxItem>[];
    final pendingStockUpdates = <int, int>{};
    var subtotal = 0;

    for (final entry in cart.entries) {
      final qty = entry.value;
      if (qty <= 0) continue;

      final product = findProduct(entry.key);
      if (product == null || product.stock < qty) continue;

      final item = TrxItem(product.id, product.name, qty, product.price);
      items.add(item);
      subtotal += item.subtotal;
      pendingStockUpdates[product.id] = qty;
    }
    if (items.isEmpty) return -1;

    final totals = TrxTotals.compute(
      subtotal: subtotal,
      discountPercent: options.discountPercent,
      discountNominal: options.discountNominal,
      taxPercent: options.taxPercent,
    );
    // Non-tunai dibayar pas; tunai harus cukup.
    final paid = options.method.isCash ? options.paid : totals.total;
    if (paid < totals.total) return -1;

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

    final note = options.note.trim();
    final trx = Trx(
      id: id,
      time: now,
      items: items,
      paid: paid,
      sequence: maxTodaySeq + 1,
      discount: totals.discount,
      discountPercent: options.discountPercent.clamp(0, 100).toInt(),
      tax: totals.tax,
      taxPercent: options.taxPercent,
      method: options.method,
      note: note,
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
        discount: trx.discount,
        discountPercent: trx.discountPercent,
        tax: trx.tax,
        taxPercent: trx.taxPercent,
        paymentMethod: trx.method.id,
        note: note,
      ),
    );
    if (options.taxPercent != taxPercent && options.taxPercent > 0) {
      setTaxPercent(options.taxPercent);
    }
    notifyListeners();
    return id;
  }

  Trx? findTrx(int id) {
    for (final trx in transactions) {
      if (trx.id == id) return trx;
    }
    return null;
  }

  /// Membatalkan transaksi: stok barang yang belum diretur dikembalikan dan
  /// transaksi tidak dihitung lagi di laporan. Mengembalikan `false` jika tidak bisa.
  bool voidTransaction(int id, String reason) {
    final index = transactions.indexWhere((t) => t.id == id);
    if (index == -1 || transactions[index].voided) return false;
    final trx = transactions[index];
    final now = DateTime.now();

    for (final item in trx.items) {
      final remaining = item.netQty;
      if (remaining <= 0) continue;
      final p = products.indexWhere((product) => product.id == item.productId);
      if (p != -1) {
        products[p] = products[p].copyWith(stock: products[p].stock + remaining);
      }
    }
    final cleanReason = reason.trim();
    transactions[index] = trx.copyWith(
      voided: true,
      voidReason: cleanReason,
      voidedAt: now,
    );
    _enqueueWrite(
      () => DatabaseHelper.instance.voidTransaction(
        id: id,
        reason: cleanReason,
        voidedAt: now.millisecondsSinceEpoch,
      ),
    );
    notifyListeners();
    return true;
  }

  /// Retur sebagian ([returns]: productId -> jumlah). Stok dikembalikan.
  /// Mengembalikan jumlah uang yang harus dikembalikan ke pembeli, atau -1 jika tidak valid.
  int returnItems(int id, Map<int, int> returns) {
    final index = transactions.indexWhere((t) => t.id == id);
    if (index == -1) return -1;
    final trx = transactions[index];
    if (trx.voided) return -1;

    final valid = <int, int>{};
    for (final entry in returns.entries) {
      if (entry.value <= 0) continue;
      final item = trx.items.where((i) => i.productId == entry.key);
      if (item.isEmpty || entry.value > item.first.remainingReturnable) {
        return -1;
      }
      valid[entry.key] = entry.value;
    }
    if (valid.isEmpty) return -1;

    final refundBefore = trx.refund;
    final newItems = [
      for (final item in trx.items)
        valid.containsKey(item.productId)
            ? item.copyWith(returnedQty: item.returnedQty + valid[item.productId]!)
            : item,
    ];
    for (final entry in valid.entries) {
      final p = products.indexWhere((product) => product.id == entry.key);
      if (p != -1) {
        products[p] = products[p].copyWith(stock: products[p].stock + entry.value);
      }
    }
    final updated = trx.copyWith(items: newItems);
    transactions[index] = updated;
    _enqueueWrite(
      () => DatabaseHelper.instance.returnItems(id: id, returns: valid),
    );
    notifyListeners();
    return updated.refund - refundBefore;
  }

  // ---- Pesanan ditahan dan draf keranjang ----

  Future<void> setTaxPercent(int percent) async {
    taxPercent = percent.clamp(0, 100).toInt();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('tax_percent', taxPercent);
    } catch (_) {
      // Abaikan kegagalan menyimpan preferensi.
    }
  }

  /// Menyimpan draf keranjang agar tidak hilang saat aplikasi ditutup.
  void saveCartDraft(Map<int, int> cart) {
    cartDraft
      ..clear()
      ..addAll({
        for (final e in cart.entries)
          if (e.value > 0) e.key: e.value,
      });
    final isEmpty = cartDraft.isEmpty;
    final json = jsonEncode({for (final e in cartDraft.entries) '${e.key}': e.value});
    _enqueueWrite(() async {
      final prefs = await SharedPreferences.getInstance();
      if (isEmpty) {
        await prefs.remove('cart_draft');
      } else {
        await prefs.setString('cart_draft', json);
      }
    });
  }

  int nextHeldOrderId() => generateId(heldOrders.map((h) => h.id));

  /// Menahan keranjang sebagai pesanan sementara. Mengembalikan pesanan yang dibuat.
  HeldOrder? holdOrder(String name, Map<int, int> cart) {
    final items = {
      for (final e in cart.entries)
        if (e.value > 0) e.key: e.value,
    };
    if (items.isEmpty) return null;
    final id = nextHeldOrderId();
    final cleanName = name.trim().isEmpty ? 'Pesanan #$id' : name.trim();
    final held = HeldOrder(
      id: id,
      name: cleanName,
      items: items,
      createdAt: DateTime.now(),
    );
    heldOrders.insert(0, held);
    final data = {
      'id': id,
      'name': cleanName,
      'items': jsonEncode({for (final e in items.entries) '${e.key}': e.value}),
      'created_at': held.createdAt.millisecondsSinceEpoch,
    };
    _enqueueWrite(() => DatabaseHelper.instance.upsertHeldOrder(data));
    notifyListeners();
    return held;
  }

  void removeHeldOrder(int id) {
    heldOrders.removeWhere((h) => h.id == id);
    _enqueueWrite(() => DatabaseHelper.instance.deleteHeldOrder(id));
    notifyListeners();
  }

  void deleteTransaction(int id) {
    transactions.removeWhere((t) => t.id == id);
    _enqueueWrite(() => DatabaseHelper.instance.deleteTransaction(id));
    notifyListeners();
  }

  // ---- Catatan ----

  int nextNoteId() => generateId(notes.map((n) => n.id));

  Future<void> setNotesColumns(int columns) async {
    if (columns < 2 || columns > 4 || columns == notesColumns) return;
    notesColumns = columns;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('notes_columns', columns);
    } catch (_) {
      // Gagal menyimpan tidak menghalangi perubahan tampilan.
    }
  }

  /// Semua kartu di halaman Catatan (catatan biasa + catatan pengeluaran),
  /// diurutkan dari yang terakhir diubah.
  List<NoteEntry> get noteEntries {
    final entries = <NoteEntry>[
      for (final note in notes)
        NoteEntry(
          kind: NoteKind.note,
          id: note.id,
          title: note.title,
          snippet: note.content,
          createdAt: note.createdAt,
          updatedAt: note.updatedAt,
          pinned: note.pinned,
        ),
      for (final expense in expenses)
        NoteEntry(
          kind: NoteKind.expense,
          id: expense.id,
          title: expense.title,
          snippet:
              '${rupiah(expense.amount)} • ${expense.category}'
              '${expense.note.isEmpty ? '' : '\n${expense.note}'}',
          createdAt: expense.time,
          updatedAt: expense.lastEdited,
          pinned: expense.pinned,
        ),
    ];
    entries.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1; // Yang disematkan di atas
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return entries;
  }

  /// Menyematkan atau melepas sematan kartu. Tidak mengubah waktu "diedit".
  /// Mengembalikan status sematan yang baru.
  bool togglePin(NoteEntry entry) {
    if (entry.kind == NoteKind.note) {
      final i = notes.indexWhere((n) => n.id == entry.id);
      if (i == -1) return false;
      final next = !notes[i].pinned;
      updateNote(notes[i].copyWith(pinned: next));
      return next;
    }
    final i = expenses.indexWhere((e) => e.id == entry.id);
    if (i == -1) return false;
    final next = !expenses[i].pinned;
    updateExpense(expenses[i].copyWith(pinned: next));
    return next;
  }

  void addNote(Note note) {
    notes.insert(0, note);
    _enqueueWrite(() => DatabaseHelper.instance.upsertNote(note.toMap()));
    notifyListeners();
  }

  void updateNote(Note note) {
    final index = notes.indexWhere((item) => item.id == note.id);
    if (index != -1) notes[index] = note;
    _enqueueWrite(() => DatabaseHelper.instance.upsertNote(note.toMap()));
    notifyListeners();
  }

  void deleteNote(int id) {
    notes.removeWhere((n) => n.id == id);
    _enqueueWrite(() => DatabaseHelper.instance.deleteNote(id));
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

  /// Memuat ulang seluruh state dari database lokal (dipakai setelah pemulihan backup).
  Future<void> reloadFromDatabase() async {
    await _writeQueue;
    final db = DatabaseHelper.instance;
    _nextTrxId = 1;
    await _loadCategories(db);
    await _loadProfile(db);
    await _loadProducts(db);
    await _loadExpenses(db);
    await _loadNotes(db);
    await _loadHeldOrders(db);
    await _loadTransactions(db);
    notifyListeners();
    _repaintApp();
  }

  Future<void> resetAllData() async {
    await _writeQueue;
    await DatabaseHelper.instance.clearAllData();

    products.clear();
    transactions.clear();
    expenses.clear();
    notes.clear();
    heldOrders.clear();
    cartDraft.clear();
    taxPercent = 11;
    notesColumns = 2;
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
    await prefs.remove('notes_columns');
    await prefs.remove('cart_draft');
    await prefs.remove('tax_percent');
    await SecurityState.instance.reset();
    await DatabaseHelper.instance.upsertProfile(profile.toMap());
    notifyListeners();
    _repaintApp();
  }

  // ---- Ringkasan & Laporan ----

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isToday(DateTime time) => _isSameDay(time, DateTime.now());

  /// Transaksi hari ini yang tidak dibatalkan.
  List<Trx> get todayTrx =>
      transactions.where((t) => !t.voided && _isToday(t.time)).toList();

  int get todayOmset => todayTrx.fold(0, (sum, t) => sum + t.netTotal);
  int get todayItems => todayTrx.fold(0, (sum, t) => sum + t.netCount);
  int get todayExpense => expenses
      .where((e) => _isToday(e.time))
      .fold(0, (sum, e) => sum + e.amount);

  List<BestSeller> bestSellers({String category = 'Semua'}) {
    final qtyMap = <int, int>{};
    final revenueMap = <int, int>{};

    for (final trx in transactions) {
      if (trx.voided) continue;
      for (final item in trx.items) {
        if (item.netQty <= 0) continue;
        qtyMap[item.productId] = (qtyMap[item.productId] ?? 0) + item.netQty;
        revenueMap[item.productId] =
            (revenueMap[item.productId] ?? 0) + item.netQty * item.price;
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
          if (t.voided) continue;
          final minutesAgo = now.difference(t.time).inMinutes;
          if (minutesAgo < 0 || minutesAgo >= 60) continue;
          values[5 - (minutesAgo ~/ 10)] += t.netTotal;
        }
        return ChartSeries(
          const ['-50m', '-40m', '-30m', '-20m', '-10m', 'Kini'],
          values,
        );

      case OmsetRange.day:
        final values = List.filled(8, 0);
        for (final t in todayTrx) {
          final bucket = math.min(7, math.max(0, (t.time.hour - 6) ~/ 2));
          values[bucket] += t.netTotal;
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
          if (t.voided) continue;
          final trxDate = DateTime(t.time.year, t.time.month, t.time.day);
          final daysAgo = todayStart.difference(trxDate).inDays;
          if (daysAgo < 0 || daysAgo >= 7) continue;
          values[6 - daysAgo] += t.netTotal;
        }
        return ChartSeries(labels, values);

      case OmsetRange.month:
        final todayStart = DateTime(now.year, now.month, now.day);
        final values = List.filled(4, 0);

        for (final t in transactions) {
          if (t.voided) continue;
          final trxDate = DateTime(t.time.year, t.time.month, t.time.day);
          final daysAgo = todayStart.difference(trxDate).inDays;
          if (daysAgo < 0 || daysAgo >= 28) continue;
          final weekIndex = 3 - (daysAgo ~/ 7);
          values[weekIndex] += t.netTotal;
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
          if (t.voided) continue;
          final monthsDiff =
              (now.year - t.time.year) * 12 + (now.month - t.time.month);
          if (monthsDiff < 0 || monthsDiff >= 12) continue;
          values[11 - monthsDiff] += t.netTotal;
        }
        return ChartSeries(labels, values);
    }
  }
}
