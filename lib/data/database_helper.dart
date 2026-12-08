import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Pengelola koneksi dan query SQLite lokal untuk aplikasi Kastok.
class DatabaseHelper {
  DatabaseHelper._();
  static final instance = DatabaseHelper._();

  Future<Database>? _openFuture;

  /// Mengembalikan instance database yang sama meski dipanggil bersamaan saat startup.
  Future<Database> get database {
    return _openFuture ??= _open().catchError((Object error) {
      _openFuture = null;
      throw error;
    });
  }

  Future<Database> _open() async {
    final dbPath = p.join(await getDatabasesPath(), 'kastok.db');
    return openDatabase(
      dbPath,
      version: 8,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            name TEXT PRIMARY KEY,
            image_path TEXT,
            description TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE profile (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            shop TEXT NOT NULL,
            role TEXT NOT NULL,
            address TEXT NOT NULL,
            photo_path TEXT,
            phone TEXT NOT NULL DEFAULT '',
            receipt_footer TEXT NOT NULL DEFAULT 'Terima kasih telah berbelanja!',
            receipt_logo_path TEXT,
            show_receipt_logo INTEGER NOT NULL DEFAULT 0,
            currency_symbol TEXT NOT NULL DEFAULT 'Rp'
          )
        ''');
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            price INTEGER NOT NULL,
            stock INTEGER NOT NULL,
            min_stock INTEGER NOT NULL,
            category TEXT NOT NULL,
            image_path TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY,
            time INTEGER NOT NULL,
            paid INTEGER NOT NULL,
            daily_order INTEGER NOT NULL,
            discount INTEGER NOT NULL DEFAULT 0,
            discount_percent INTEGER NOT NULL DEFAULT 0,
            tax INTEGER NOT NULL DEFAULT 0,
            tax_percent INTEGER NOT NULL DEFAULT 0,
            payment_method TEXT NOT NULL DEFAULT 'tunai',
            note TEXT NOT NULL DEFAULT '',
            status TEXT NOT NULL DEFAULT 'selesai',
            void_reason TEXT NOT NULL DEFAULT '',
            voided_at INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE transaction_items (
            transaction_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            qty INTEGER NOT NULL,
            price INTEGER NOT NULL,
            returned_qty INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY(transaction_id) REFERENCES transactions(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE held_orders (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            items TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            amount INTEGER NOT NULL,
            time INTEGER NOT NULL,
            note TEXT NOT NULL,
            updated_at INTEGER,
            pinned INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            pinned INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute(
          'CREATE TABLE IF NOT EXISTS categories (name TEXT PRIMARY KEY, image_path TEXT)',
        );
        final categoryCols = await db.rawQuery('PRAGMA table_info(categories)');
        if (!categoryCols.any((col) => col['name'] == 'image_path')) {
          await db.execute('ALTER TABLE categories ADD COLUMN image_path TEXT');
        }
        if (!categoryCols.any((col) => col['name'] == 'description')) {
          await db.execute('ALTER TABLE categories ADD COLUMN description TEXT');
        }

        await db.execute('''
          CREATE TABLE IF NOT EXISTS notes (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        final expenseCols = await db.rawQuery('PRAGMA table_info(expenses)');
        if (expenseCols.isNotEmpty &&
            !expenseCols.any((col) => col['name'] == 'updated_at')) {
          await db.execute('ALTER TABLE expenses ADD COLUMN updated_at INTEGER');
        }

        if (expenseCols.isNotEmpty &&
            !expenseCols.any((col) => col['name'] == 'pinned')) {
          await db.execute(
            'ALTER TABLE expenses ADD COLUMN pinned INTEGER NOT NULL DEFAULT 0',
          );
        }
        final noteCols = await db.rawQuery('PRAGMA table_info(notes)');
        if (noteCols.isNotEmpty &&
            !noteCols.any((col) => col['name'] == 'pinned')) {
          await db.execute(
            'ALTER TABLE notes ADD COLUMN pinned INTEGER NOT NULL DEFAULT 0',
          );
        }

        final trxCols = await db.rawQuery('PRAGMA table_info(transactions)');
        if (!trxCols.any((col) => col['name'] == 'daily_order')) {
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN daily_order INTEGER NOT NULL DEFAULT 0',
          );
        }

        // v7: diskon, pajak, metode bayar, catatan, void, retur, dan pesanan ditahan.
        Future<void> addColumn(String table, String column, String ddl) async {
          final cols = await db.rawQuery('PRAGMA table_info($table)');
          if (cols.isNotEmpty && !cols.any((c) => c['name'] == column)) {
            await db.execute('ALTER TABLE $table ADD COLUMN $column $ddl');
          }
        }

        await addColumn('transactions', 'discount', 'INTEGER NOT NULL DEFAULT 0');
        await addColumn(
          'transactions',
          'discount_percent',
          'INTEGER NOT NULL DEFAULT 0',
        );
        await addColumn('transactions', 'tax', 'INTEGER NOT NULL DEFAULT 0');
        await addColumn(
          'transactions',
          'tax_percent',
          'INTEGER NOT NULL DEFAULT 0',
        );
        await addColumn(
          'transactions',
          'payment_method',
          "TEXT NOT NULL DEFAULT 'tunai'",
        );
        await addColumn('transactions', 'note', "TEXT NOT NULL DEFAULT ''");
        await addColumn(
          'transactions',
          'status',
          "TEXT NOT NULL DEFAULT 'selesai'",
        );
        await addColumn(
          'transactions',
          'void_reason',
          "TEXT NOT NULL DEFAULT ''",
        );
        await addColumn('transactions', 'voided_at', 'INTEGER');
        await addColumn(
          'transaction_items',
          'returned_qty',
          'INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute('''
          CREATE TABLE IF NOT EXISTS held_orders (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            items TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');

        // v8: pengaturan toko tambahan untuk struk (telepon, footer, logo, mata uang).
        await addColumn('profile', 'phone', "TEXT NOT NULL DEFAULT ''");
        await addColumn(
          'profile',
          'receipt_footer',
          "TEXT NOT NULL DEFAULT 'Terima kasih telah berbelanja!'",
        );
        await addColumn('profile', 'receipt_logo_path', 'TEXT');
        await addColumn(
          'profile',
          'show_receipt_logo',
          'INTEGER NOT NULL DEFAULT 0',
        );
        await addColumn(
          'profile',
          'currency_symbol',
          "TEXT NOT NULL DEFAULT 'Rp'",
        );
      },
    );
  }

  Future<Map<String, Object?>?> getProfile() async {
    final db = await database;
    final rows = await db.query('profile', where: 'id = ?', whereArgs: [1]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> upsertProfile(Map<String, Object?> data) async {
    final db = await database;
    await db.insert(
      'profile',
      {...data, 'id': 1},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, Object?>>> getProducts() async {
    final db = await database;
    return db.query('products', orderBy: 'id ASC');
  }

  Future<void> upsertProduct(Map<String, Object?> data) async {
    final db = await database;
    await db.insert(
      'products',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getExpenses() async {
    final db = await database;
    return db.query('expenses', orderBy: 'time DESC');
  }

  Future<void> upsertExpense(Map<String, Object?> data) async {
    final db = await database;
    await db.insert(
      'expenses',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getNotes() async {
    final db = await database;
    return db.query('notes', orderBy: 'updated_at DESC');
  }

  Future<void> upsertNote(Map<String, Object?> data) async {
    final db = await database;
    await db.insert('notes', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteNote(int id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  /// Mengambil semua transaksi beserta itemnya hanya dengan 2 query (menghindari N+1 query).
  Future<List<Map<String, Object?>>> getTransactions() async {
    final db = await database;
    final trxRows = await db.query('transactions', orderBy: 'time DESC');
    if (trxRows.isEmpty) return const [];

    final allItems = await db.query('transaction_items');
    final itemsByTrx = <int, List<Map<String, Object?>>>{};
    for (final item in allItems) {
      final trxId = item['transaction_id'] as int?;
      if (trxId == null) continue;
      itemsByTrx.putIfAbsent(trxId, () => []).add(item);
    }

    return [
      for (final row in trxRows)
        {
          ...row,
          'items': itemsByTrx[row['id'] as int] ?? const <Map<String, Object?>>[],
        },
    ];
  }

  /// Menyimpan transaksi, detail item, dan pengurangan stok secara atomik.
  Future<void> insertTransaction({
    required int id,
    required int time,
    required int paid,
    required int dailyOrder,
    required List<Map<String, Object?>> items,
    int discount = 0,
    int discountPercent = 0,
    int tax = 0,
    int taxPercent = 0,
    String paymentMethod = 'tunai',
    String note = '',
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('transactions', {
        'id': id,
        'time': time,
        'paid': paid,
        'daily_order': dailyOrder,
        'discount': discount,
        'discount_percent': discountPercent,
        'tax': tax,
        'tax_percent': taxPercent,
        'payment_method': paymentMethod,
        'note': note,
        'status': 'selesai',
      });
      for (final item in items) {
        await txn.insert('transaction_items', {
          ...item,
          'transaction_id': id,
        });
        await txn.rawUpdate(
          'UPDATE products SET stock = MAX(0, stock - ?) WHERE id = ?',
          [item['qty'], item['product_id']],
        );
      }
    });
  }

  /// Membatalkan transaksi: stok barang yang belum diretur dikembalikan, status menjadi batal.
  Future<void> voidTransaction({
    required int id,
    required String reason,
    required int voidedAt,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      final items = await txn.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [id],
      );
      for (final item in items) {
        final remaining =
            ((item['qty'] as int?) ?? 0) - ((item['returned_qty'] as int?) ?? 0);
        if (remaining > 0) {
          await txn.rawUpdate(
            'UPDATE products SET stock = stock + ? WHERE id = ?',
            [remaining, item['product_id']],
          );
        }
      }
      await txn.update(
        'transactions',
        {'status': 'batal', 'void_reason': reason, 'voided_at': voidedAt},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  /// Mencatat retur sebagian: menambah returned_qty dan mengembalikan stok. [returns] = productId -> jumlah.
  Future<void> returnItems({
    required int id,
    required Map<int, int> returns,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final entry in returns.entries) {
        if (entry.value <= 0) continue;
        await txn.rawUpdate(
          'UPDATE transaction_items SET returned_qty = returned_qty + ? '
          'WHERE transaction_id = ? AND product_id = ?',
          [entry.value, id, entry.key],
        );
        await txn.rawUpdate(
          'UPDATE products SET stock = stock + ? WHERE id = ?',
          [entry.value, entry.key],
        );
      }
    });
  }

  Future<List<Map<String, Object?>>> getHeldOrders() async {
    final db = await database;
    return db.query('held_orders', orderBy: 'created_at DESC');
  }

  Future<void> upsertHeldOrder(Map<String, Object?> data) async {
    final db = await database;
    await db.insert(
      'held_orders',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHeldOrder(int id) async {
    final db = await database;
    await db.delete('held_orders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// Mengambil semua kategori beserta path gambar dan deskripsinya.
  Future<List<Map<String, Object?>>> getCategories() async {
    final db = await database;
    return db.query('categories', orderBy: 'name ASC');
  }

  Future<void> addCategory(
    String name, {
    String? imagePath,
    String? description,
  }) async {
    final db = await database;
    await db.insert('categories', {
      'name': name,
      'image_path': imagePath,
      'description': description,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> updateCategoryImage(String name, String? imagePath) async {
    final db = await database;
    await db.update(
      'categories',
      {'image_path': imagePath},
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  /// Mengubah nama, gambar, dan deskripsi kategori; produk ikut dipindah ke nama baru secara atomik.
  Future<void> updateCategory(
    String oldName, {
    required String newName,
    String? imagePath,
    String? description,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'categories',
        {'name': newName, 'image_path': imagePath, 'description': description},
        where: 'name = ?',
        whereArgs: [oldName],
      );
      if (newName != oldName) {
        await txn.update(
          'products',
          {'category': newName},
          where: 'category = ?',
          whereArgs: [oldName],
        );
      }
    });
  }

  Future<void> deleteCategory(String name) async {
    final db = await database;
    await db.delete('categories', where: 'name = ?', whereArgs: [name]);
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transaction_items');
      await txn.delete('transactions');
      await txn.delete('held_orders');
      await txn.delete('expenses');
      await txn.delete('notes');
      await txn.delete('products');
      await txn.delete('categories');
      await txn.delete('profile');
    });
  }

  /// Mengambil seluruh isi tabel database untuk keperluan backup lokal.
  Future<Map<String, dynamic>> exportAllTables() async {
    final db = await database;
    return {
      'profile': await db.query('profile'),
      'categories': await db.query('categories'),
      'products': await db.query('products'),
      'transactions': await db.query('transactions'),
      'transaction_items': await db.query('transaction_items'),
      'held_orders': await db.query('held_orders'),
      'expenses': await db.query('expenses'),
      'notes': await db.query('notes'),
    };
  }

  /// Memulihkan seluruh tabel database dari data backup secara atomik.
  Future<void> restoreAllTables(Map<String, dynamic> tables) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transaction_items');
      await txn.delete('transactions');
      await txn.delete('held_orders');
      await txn.delete('expenses');
      await txn.delete('notes');
      await txn.delete('products');
      await txn.delete('categories');
      await txn.delete('profile');

      Future<void> insertRows(String table, List<dynamic>? rows) async {
        if (rows == null) return;
        for (final row in rows) {
          if (row is Map) {
            await txn.insert(
              table,
              Map<String, Object?>.from(row),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      await insertRows('profile', tables['profile'] as List<dynamic>?);
      await insertRows('categories', tables['categories'] as List<dynamic>?);
      await insertRows('products', tables['products'] as List<dynamic>?);
      await insertRows('transactions', tables['transactions'] as List<dynamic>?);
      await insertRows(
        'transaction_items',
        tables['transaction_items'] as List<dynamic>?,
      );
      await insertRows('held_orders', tables['held_orders'] as List<dynamic>?);
      await insertRows('expenses', tables['expenses'] as List<dynamic>?);
      await insertRows('notes', tables['notes'] as List<dynamic>?);
    });
  }
}
