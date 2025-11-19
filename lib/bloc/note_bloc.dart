import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'note_event.dart';
import 'note_state.dart';
import '../model/database_helper.dart';
import '../model/note_model.dart';

/// NoteBloc adalah class utama untuk manajemen state catatan.
/// Meng-handle semua event CRUD (Create, Read, Update, Delete) menggunakan BLoC.
class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final DatabaseHelper _databaseHelper;

  /// Konstruktor: menerima DatabaseHelper sebagai dependency injection.
  /// Setiap event dipetakan ke handler method terkait.
  NoteBloc(this._databaseHelper) : super(NotesLoading()) {
    // Saat event LoadNotes dipanggil, jalankan handler _onLoadNotes.
    on<LoadNotes>(_onLoadNotes);

    // Saat event AddNote dipanggil, jalankan handler _onAddNote.
    on<AddNote>(_onAddNote);

    // Saat event UpdateNote dipanggil, jalankan handler _onUpdateNote.
    on<UpdateNote>(_onUpdateNote);

    // Saat event DeleteNote dipanggil, jalankan handler _onDeleteNote.
    on<DeleteNote>(_onDeleteNote);
  }

  /// Fungsi bantu untuk membaca semua catatan dari database dan emit state NotesLoaded.
  Future<void> _loadAndEmitNotes(Emitter<NoteState> emit) async {
    try {
      // Ambil semua catatan dari database sebagai List<Map>.
      final data = await _databaseHelper.readAllNotes();
      // Mapping setiap map menjadi objek Note.
      final notes = data.map((note) => Note.fromMap(note)).toList();
      debugPrint('Loaded notes: $notes');
      // Emit state berisi daftar catatan.
      emit(NotesLoaded(notes));
    } catch (e) {
      // Emit state error jika ada kegagalan saat membaca.
      emit(NotesError("Failed to load notes: $e"));
    }
  }

  /// Handler untuk event LoadNotes.
  /// Me-reset ke state loading, lalu muat seluruh catatan.
  Future<void> _onLoadNotes(LoadNotes event, Emitter<NoteState> emit) async {
    log('Loading notes...');
    emit(NotesLoading());
    await _loadAndEmitNotes(emit);
  }

  /// Handler untuk event AddNote.
  /// Menambah data catatan baru ke database lalu reload daftar catatan.
  Future<void> _onAddNote(AddNote event, Emitter<NoteState> emit) async {
    try {
      // Buat objek Note baru dengan waktu created & updated saat ini.
      final newNote = event.note.copyWith(
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _databaseHelper.create(newNote.toMap());
      debugPrint('Note added successfully');
      // Setelah tambah, reload daftar catatan.
      await _loadAndEmitNotes(emit);
    } catch (e) {
      // Emit state error jika gagal tambah data.
      emit(NotesError("Failed to add note: $e"));
    }
  }

  /// Handler untuk event UpdateNote.
  /// Mengedit data catatan yang sudah ada lalu reload daftar catatan.
  /// PERUBAHAN: createdAt tidak disentuh (dipertahankan dari event.note).
  Future<void> _onUpdateNote(UpdateNote event, Emitter<NoteState> emit) async {
    try {
      // Buat objek Note baru dengan waktu updated sekarang.
      final updatedNote = event.note.copyWith(
        updatedAt: DateTime.now(),
      );
      await _databaseHelper.update(updatedNote.toMap());
      debugPrint('Note with ID ${event.note.id} updated successfully');
      // Setelah update, reload daftar catatan.
      await _loadAndEmitNotes(emit);
    } catch (e) {
      // Emit state error jika gagal update data.
      emit(NotesError("Failed to update note: $e"));
    }
  }

  /// Handler untuk event DeleteNote.
  /// Menghapus catatan berdasarkan ID, lalu reload daftar catatan.
  Future<void> _onDeleteNote(DeleteNote event, Emitter<NoteState> emit) async {
    try {
      await _databaseHelper.delete(event.note.id ?? 0);
      debugPrint('Note with ID ${event.note.id} deleted successfully');
      // Setelah hapus, reload daftar catatan.
      await _loadAndEmitNotes(emit);
    } catch (e) {
      // Emit state error jika gagal hapus data.
      emit(NotesError("Failed to delete note: $e"));
    }
  }
}