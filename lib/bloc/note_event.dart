import '../model/note_model.dart';

/// Abstract base class untuk semua event yang berkaitan dengan Note.
/// Kelas ini digunakan sebagai parent untuk event-event spesifik.
abstract class NoteEvent {}

/// Event untuk melakukan load daftar catatan dari database (READ).
class LoadNotes extends NoteEvent {}

/// Event untuk menambah catatan baru ke database (CREATE).
class AddNote extends NoteEvent {
  final Note note;

  /// [note]: Objek Note yang akan ditambahkan.
  AddNote(this.note);
}

/// Event untuk memperbarui data catatan yang sudah ada (UPDATE).
class UpdateNote extends NoteEvent {
  final Note note;

  /// [note]: Objek Note yang akan diperbarui.
  UpdateNote(this.note);
}

/// Event untuk menghapus catatan dari database (DELETE).
class DeleteNote extends NoteEvent {
  final Note note;

  /// [note]: Objek Note yang akan dihapus.
  DeleteNote(this.note);
}