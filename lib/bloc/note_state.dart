import '../model/note_model.dart';

/// Abstract base class untuk semua state yang berkaitan dengan Note.
/// Semua state spesifik akan mewarisi kelas ini.
abstract class NoteState {}

/// State saat aplikasi sedang memuat data catatan dari database (Loading).
class NotesLoading extends NoteState {}

/// State saat daftar catatan sudah berhasil dimuat dari database (Loaded).
class NotesLoaded extends NoteState {
  final List<Note> notes;

  /// [notes]: Daftar objek Note yang berhasil dimuat.
  NotesLoaded(this.notes);
}

/// State saat terjadi error ketika memuat data catatan (Error).
class NotesError extends NoteState {
  final String error;

  /// [error]: Pesan error yang terjadi.
  NotesError(this.error);
}