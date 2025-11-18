import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/note_bloc.dart';
import '../bloc/note_event.dart';
import '../bloc/note_state.dart';
import 'package:go_router/go_router.dart';

/// Halaman utama untuk menampilkan daftar semua catatan.
/// Dapat melakukan navigasi ke detail, tambah, dan menghapus catatan.
class ListNoteScreen extends StatefulWidget {
  const ListNoteScreen({super.key});

  @override
  ListNoteScreenState createState() => ListNoteScreenState();
}

class ListNoteScreenState extends State<ListNoteScreen> {
  /// State hover tombol tambah dan tombol delete (untuk efek warna di desktop/web)
  bool _isHovered = false;
  bool _isHoveredDelete = false;

  @override
  Widget build(BuildContext context) {
    // Memastikan event LoadNotes hanya dipanggil sekali, saat widget ditampilkan.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoteBloc>().add(LoadNotes());
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Notes',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.orange.shade600,
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: true,
      ),
      // Tombol tambah catatan dengan efek hover
      floatingActionButton: MouseRegion(
        onEnter: (_) {
          setState(() {
            _isHovered = true;
          });
        },
        onExit: (_) {
          setState(() {
            _isHovered = false;
          });
        },
        child: FloatingActionButton(
          onPressed: () {
            context.push('/add-note'); // Navigasi ke halaman tambah catatan
          },
          backgroundColor: _isHovered
              ? Colors.orange.shade900
              : Colors.orange.shade700,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      // Body: Tampilkan daftar notes lewat BlocBuilder
      body: BlocBuilder<NoteBloc, NoteState>(
        builder: (context, state) {
          if (state is NotesLoading) {
            // State loading akan tampil progress indicator
            return const Center(child: CircularProgressIndicator());
          } else if (state is NotesLoaded) {
            final notes = state.notes;
            return notes.isEmpty
                // Jika tidak ada catatan, tampil pesan kosong
                ? const Center(child: Text('No notes available'))
                // Catatan ditampilkan dalam ListView dengan card
                : ListView.separated(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return GestureDetector(
                        onTap: () {
                          // Navigasi ke detail note menggunakan go_router
                          context.push(
                            '/detail-note/${note.id}',
                            extra: {
                              'title': note.title,
                              'content': note.content
                            },
                          );
                        },
                        child: Card(
                          elevation: 6,
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: Colors.white,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16.0),
                            // Judul note
                            title: Text(
                              note.title,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade700,
                              ),
                            ),
                            // Konten snippet dan tanggal dibuat
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  note.content.length > 30
                                      ? '${note.content.substring(0, 30)}...'
                                      : note.content,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Created at: ${DateFormat('dd MMM yyyy, hh:mm a').format(note.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            // Tombol hapus dengan efek hover
                            trailing: MouseRegion(
                              onEnter: (_) {
                                setState(() {
                                  _isHoveredDelete = true;
                                });
                              },
                              onExit: (_) {
                                setState(() {
                                  _isHoveredDelete = false;
                                });
                              },
                              child: IconButton(
                                icon: const Icon(Icons.delete),
                                iconSize: 24,
                                onPressed: () {
                                  // Event hapus note
                                  context.read<NoteBloc>().add(DeleteNote(note));
                                },
                                color: _isHoveredDelete
                                    ? Colors.orange.shade900
                                    : Colors.orange.shade700,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) => const Divider(),
                  );
          } else if (state is NotesError) {
            // Jika error, tampilkan pesan error
            return Center(child: Text('Error: ${state.error}'));
          }
          // Default state jika tidak ada state lainnya
          return const Center(child: Text('No notes available'));
        },
      ),
    );
  }
}