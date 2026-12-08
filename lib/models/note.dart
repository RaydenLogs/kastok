/// Catatan biasa buatan pengguna.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.pinned = false,
  });

  final int id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Disematkan di bagian atas halaman Catatan. Menyematkan bukan termasuk mengedit.
  final bool pinned;

  Note copyWith({
    String? title,
    String? content,
    DateTime? updatedAt,
    bool? pinned,
  }) => Note(
    id: id,
    title: title ?? this.title,
    content: content ?? this.content,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    pinned: pinned ?? this.pinned,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'content': content,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'pinned': pinned ? 1 : 0,
  };

  factory Note.fromMap(Map<String, Object?> row) {
    final created = DateTime.fromMillisecondsSinceEpoch(
      (row['created_at'] as int?) ?? 0,
    );
    return Note(
      id: row['id'] as int,
      title: (row['title'] as String?) ?? '',
      content: (row['content'] as String?) ?? '',
      createdAt: created,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (row['updated_at'] as int?) ?? created.millisecondsSinceEpoch,
      ),
      pinned: (row['pinned'] as int?) == 1,
    );
  }
}

/// Jenis kartu di halaman Catatan.
enum NoteKind { note, expense }

/// Satu kartu di halaman Catatan: catatan biasa atau catatan pengeluaran.
class NoteEntry {
  const NoteEntry({
    required this.kind,
    required this.id,
    required this.title,
    required this.snippet,
    required this.createdAt,
    required this.updatedAt,
    this.pinned = false,
  });

  final NoteKind kind;
  final int id;
  final String title;
  final String snippet;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool pinned;
}
