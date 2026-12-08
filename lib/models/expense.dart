/// Kategori pengeluaran yang tersedia di formulir pencatatan biaya.
const kExpenseCategories = ['Bahan', 'Operasional', 'Gaji', 'Lainnya'];

/// Catatan pengeluaran toko (bahan baku, listrik, gaji, dll.).
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.time,
    this.note = '',
    this.updatedAt,
    this.pinned = false,
  });

  final int id;
  final String title;
  final String category;
  final int amount;
  final DateTime time;
  final String note;

  /// Waktu terakhir diedit; `null` berarti belum pernah diedit.
  final DateTime? updatedAt;

  /// Disematkan di halaman Catatan (tidak mengubah waktu diedit).
  final bool pinned;

  /// Waktu terakhir diubah (sama dengan waktu dibuat jika belum pernah diedit).
  DateTime get lastEdited => updatedAt ?? time;

  Expense copyWith({
    String? title,
    String? category,
    int? amount,
    String? note,
    DateTime? updatedAt,
    bool? pinned,
  }) => Expense(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    time: time,
    note: note ?? this.note,
    updatedAt: updatedAt ?? this.updatedAt,
    pinned: pinned ?? this.pinned,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'time': time.millisecondsSinceEpoch,
    'note': note,
    'updated_at': updatedAt?.millisecondsSinceEpoch,
    'pinned': pinned ? 1 : 0,
  };

  factory Expense.fromMap(Map<String, Object?> row) => Expense(
    id: row['id'] as int,
    title: (row['title'] as String?) ?? '',
    category: (row['category'] as String?) ?? 'Lainnya',
    amount: (row['amount'] as int?) ?? 0,
    time: DateTime.fromMillisecondsSinceEpoch((row['time'] as int?) ?? 0),
    note: (row['note'] as String?) ?? '',
    updatedAt: row['updated_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    pinned: (row['pinned'] as int?) == 1,
  );
}
