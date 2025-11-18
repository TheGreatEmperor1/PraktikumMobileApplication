import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../model/database_helper.dart';
import '../model/note_model.dart';
import 'package:intl/intl.dart';

/// Halaman detail catatan: menampilkan info lengkap sebuah note berdasarkan ID.
class DetailNoteScreen extends StatefulWidget {
  final int id; // ID catatan yang ingin ditampilkan

  const DetailNoteScreen({super.key, required this.id});

  @override
  DetailNoteScreenState createState() => DetailNoteScreenState();
}

class DetailNoteScreenState extends State<DetailNoteScreen> {
  Note? note; // Data note saat ini
  bool isLoading = true; // Status loading (untuk progress indicator)
  String errorMessage = ''; // Pesan error jika data gagal diambil

  @override
  void initState() {
    super.initState();
    _fetchNoteData(); // Ambil data note dari database saat screen pertama kali dibuat
  }

  /// Ambil data note dari database berdasarkan ID
  Future<void> _fetchNoteData() async {
    try {
      final fetchedNote = await DatabaseHelper.instance.getNoteById(widget.id);
      setState(() {
        note = fetchedNote;
        isLoading = false;
        if (fetchedNote == null) {
          errorMessage = 'No notes available'; // Jika tidak ada note
        }
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e'; // Jika gagal fetch, tampilkan error
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color customOrange = Colors.orange.shade700;

    // Format tanggal biar lebih ringkas
    String formatDate(DateTime date) {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Notes',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: customOrange,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            context.go('/'); // Kembali ke halaman utama
          },
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator()) // Loading saat fetch data
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage)) // Tampilkan pesan error
              : note == null
                  ? const Center(
                      child: Text("No notes available")) // Jika data kosong
                  : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SingleChildScrollView(
                        // Scroll jika content/panjang tanggal melebihi layar
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Judul note
                            Text(
                              note?.title ?? '',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: customOrange,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Konten note
                            Text(
                              note?.content ?? '',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            Divider(color: Colors.grey.shade400),

                            // Bagian tanggal, disusun vertikal agar tidak overflow
                            // FIXED: dari Row (dua kolom) --> jadi Column (vertikal), overflow hilang!
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Created At:",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  formatDate(note!.createdAt),
                                  style: const TextStyle(fontSize: 10),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  "Updated At:",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  formatDate(note!.updatedAt),
                                  style: const TextStyle(fontSize: 10),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),
                            // Tombol Edit
                            Center(
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: note != null
                                      ? () {
                                          context.push(
                                            '/edit-note/${note?.id ?? 0}',
                                            extra: {
                                              'title': note?.title ?? '',
                                              'content': note?.content ?? '',
                                            },
                                          ); // Navigasi ke EditNoteScreen
                                        }
                                      : null,
                                  icon: const Icon(Icons.edit,
                                      size: 20, color: Colors.white),
                                  label: const Text(
                                    "Edit Notes",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: customOrange,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
    );
  }
}