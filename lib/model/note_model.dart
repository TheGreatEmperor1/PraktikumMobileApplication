// The Note class represents a note with its fields and behaviors.
class Note {
  int? id;                // ID unik untuk setiap catatan (nullable)
  String title;           // Judul catatan
  String content;         // Isi catatan
  DateTime createdAt;     // Tanggal pembuatan catatan
  DateTime updatedAt;     // Tanggal pembaruan terakhir

  /// Konstruktor: Membuat objek Note baru. Jika tanggal tidak diberikan, otomatis memakai waktu saat ini.
  Note({
    this.id,
    required this.title,
    required this.content,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Mengubah objek Note menjadi Map (untuk penyimpanan ke database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Membuat objek Note dari Map (misal hasil fetch dari database)
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  /// Menghasilkan Note baru dengan nilai field yang sudah di-update (immutable)
  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Format tampilan createdAt, misal "16/11/2025 15:45"
  String get formattedCreatedAt {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute}';
  }

  /// Format tampilan updatedAt
  String get formattedUpdatedAt {
    return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year} ${updatedAt.hour}:${updatedAt.minute}';
  }
}