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
  });

  final int id;
  final String title;
  final String category;
  final int amount;
  final DateTime time;
  final String note;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'time': time.millisecondsSinceEpoch,
    'note': note,
  };

  factory Expense.fromMap(Map<String, Object?> row) => Expense(
    id: row['id'] as int,
    title: (row['title'] as String?) ?? '',
    category: (row['category'] as String?) ?? 'Lainnya',
    amount: (row['amount'] as int?) ?? 0,
    time: DateTime.fromMillisecondsSinceEpoch((row['time'] as int?) ?? 0),
    note: (row['note'] as String?) ?? '',
  );
}
