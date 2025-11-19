import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/note_bloc.dart';
import '../bloc/note_event.dart';
import '../model/note_model.dart';
import '../model/database_helper.dart';

/// Halaman EditNoteScreen digunakan untuk membuat atau mengedit catatan.
/// Form diisi judul dan deskripsi, jika data awal sudah ada maka akan diedit.
/// Tanggal pembuatan dan update ditampilkan jika note sudah ada.
class EditNoteScreen extends StatefulWidget {
  final int? id;
  final String? title;
  final String? content;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EditNoteScreen({
    super.key,
    this.id,
    this.title,
    this.content,
    this.createdAt,
    this.updatedAt,
  });

  @override
  EditNoteScreenState createState() => EditNoteScreenState();
}

class EditNoteScreenState extends State<EditNoteScreen> {
  Note? _note; // catatan yang sedang diedit/disimpan
  late TextEditingController _titleController;
  late TextEditingController _contentController;

  bool _isLoading = false;        // PERUBAHAN: state loading untuk fetch existing note
  String _loadError = '';         // PERUBAHAN: error saat gagal fetch

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller field judul dan konten
    _titleController = TextEditingController();
    _contentController = TextEditingController();

    // PERUBAHAN: Muat note dari database jika ID ada (mode edit).
    _initNote();
  }

  /// PERUBAHAN: Mengambil note asli dari DB agar createdAt tidak terganti DateTime.now.
  Future<void> _initNote() async {
    if (widget.id != null) {
      setState(() {
        _isLoading = true;
      });
      try {
        final existing = await DatabaseHelper.instance.getNoteById(widget.id!);
        if (existing != null) {
          _note = existing;
          _titleController.text = existing.title;
          _contentController.text = existing.content;
        } else {
          _loadError = 'Note not found';
        }
      } catch (e) {
        _loadError = 'Failed to load note: $e';
      }
      setState(() {
        _isLoading = false;
      });
    } else {
      // Mode tambah (note baru)
      _note = null;
    }
  }

  @override
  void dispose() {
    // Bersihkan resource controller
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color customOrange = Colors.orange.shade700;
    final Color darkOrange = Colors.orange.shade900;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _note?.id == null ? 'Add Notes' : 'Edit Notes', // judul dinamis
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: customOrange,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
            color: Colors.white,
          onPressed: () {
            context.pop(); // Kembali ke screen sebelumnya
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError.isNotEmpty
              ? Center(child: Text(_loadError))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Card input judul dan deskripsi
                      Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 16),
                              // Input judul note
                              TextField(
                                controller: _titleController,
                                decoration: InputDecoration(
                                  labelText: 'Title',
                                  labelStyle: TextStyle(color: customOrange),
                                  filled: true,
                                  fillColor: Colors.orange.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide:
                                        BorderSide(color: customOrange),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Input deskripsi note
                              TextField(
                                controller: _contentController,
                                maxLines: 5,
                                decoration: InputDecoration(
                                  labelText: 'Description',
                                  labelStyle: TextStyle(color: customOrange),
                                  filled: true,
                                  fillColor: Colors.orange.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide:
                                        BorderSide(color: customOrange),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Tampilkan tanggal jika note sudah ada
                              if (_note != null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Created on: ${_note!.formattedCreatedAt}',
                                      style: TextStyle(
                                          color: Colors.grey.shade600),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Last updated: ${_note!.formattedUpdatedAt}',
                                      style: TextStyle(
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Tombol Save/Update
                      ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.pressed)) {
                              return darkOrange;
                            }
                            return customOrange;
                          }),
                          foregroundColor:
                              WidgetStateProperty.all(Colors.white),
                          overlayColor:
                              WidgetStateProperty.all(
                                  Colors.orange.withOpacity(0.1)),
                          padding: WidgetStateProperty.all(
                            const EdgeInsets.symmetric(vertical: 16.0),
                          ),
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          elevation:
                              WidgetStateProperty.resolveWith((states) {
                            return states.contains(WidgetState.pressed)
                                ? 2
                                : 4;
                          }),
                        ),
                        onPressed: _saveNote, // Simpan perubahan note
                        child: Text(
                          _note?.id == null ? 'Add Notes' : 'Update Notes',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  /// Fungsi untuk menyimpan ataupun mengupdate note berdasarkan input
  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // Validasi input tidak boleh kosong
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Title and Description cannot be empty!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_note == null) {
      // Tambah note baru: createdAt & updatedAt dari konstruktor
      final newNote = Note(
        title: title,
        content: content,
      );
      BlocProvider.of<NoteBloc>(context).add(AddNote(newNote));
      context.pop();
      return;
    }

    // Update: pertahankan createdAt asli
    final updatedNote = Note(
      id: _note!.id,
      title: title,
      content: content,
      createdAt: _note!.createdAt, // DIPERTAHANKAN
      updatedAt: DateTime.now(),   // Diubah ke waktu sekarang
    );

    BlocProvider.of<NoteBloc>(context).add(UpdateNote(updatedNote));

    // Tutup layar edit
    context.pop();
    // (Navigasi ke detail bisa ditambah jika diperlukan, dibiarkan minimal sesuai instruksi)
  }
}