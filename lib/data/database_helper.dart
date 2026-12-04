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
      version: 4,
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
            photo_path TEXT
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
            daily_order INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE transaction_items (
            transaction_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            qty INTEGER NOT NULL,
            price INTEGER NOT NULL,
            FOREIGN KEY(transaction_id) REFERENCES transactions(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            amount INTEGER NOT NULL,
            time INTEGER NOT NULL,
            note TEXT NOT NULL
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
          await db.execute(
            'ALTER TABLE categories ADD COLUMN description TEXT',
          );
        }

        final trxCols = await db.rawQuery('PRAGMA table_info(transactions)');
        if (!trxCols.any((col) => col['name'] == 'daily_order')) {
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN daily_order INTEGER NOT NULL DEFAULT 0',
          );
        }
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
    await db.insert('profile', {
      ...data,
      'id': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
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
          'items':
              itemsByTrx[row['id'] as int] ?? const <Map<String, Object?>>[],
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
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('transactions', {
        'id': id,
        'time': time,
        'paid': paid,
        'daily_order': dailyOrder,
      });
      for (final item in items) {
        await txn.insert('transaction_items', {...item, 'transaction_id': id});
        await txn.rawUpdate(
          'UPDATE products SET stock = MAX(0, stock - ?) WHERE id = ?',
          [item['qty'], item['product_id']],
        );
      }
    });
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
      await txn.delete('expenses');
      await txn.delete('products');
      await txn.delete('categories');
      await txn.delete('profile');
    });
  }
}
