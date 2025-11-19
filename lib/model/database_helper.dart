import 'package:flutter/foundation.dart';
import '../model/note_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// DatabaseHelper adalah class untuk mengelola operasi database lokal SQLite.
/// Semua fungsionalitas CRUD catatan diakses melalui kelas ini.
class DatabaseHelper {
  // Singleton instance agar hanya satu DatabaseHelper yang aktif di aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Konstruktor privat untuk singleton.
  DatabaseHelper._init();

  /// Mengambil (init) instance database.
  Future<Database> get database async {
    // Jika database sudah pernah di-init, langsung dipakai.
    if (_database != null) return _database!;
    // Jika belum, inisialisasi dulu.
    _database = await _initDB('notes.db');
    return _database!;
  }

  /// Inisialisasi database SQLite (dengan path file dan version).
  Future<Database> _initDB(String filePath) async {
    String? path = filePath;
    // Jika bukan di web, tentukan path file di device.
    if (!kIsWeb) {
      final dbPath = await getApplicationDocumentsDirectory();
      path = join(dbPath.path, filePath);
    }
    // Open database, jalankan onCreate/onUpgrade jika perlu.
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Membuat struktur tabel database saat pertama kali dibuat.
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT, 
        title TEXT NOT NULL,                  
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
  }

  /// Meng-handle migrasi/upgrade database (misal jika version naik).
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Tambahkan kolom baru jika dari versi lama ke versi baru.
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE notes ADD COLUMN createdAt TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN updatedAt TEXT');
    }
  }

  /// Mendapatkan satu catatan berdasarkan id-nya.
  Future<Note?> getNoteById(int id) async {
    final db = await instance.database;
    final result = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
    // Jika data ditemukan, return Note.
    if (result.isNotEmpty) {
      return Note.fromMap(result.first);
    }
    return null;
  }

  /// Menambah catatan baru ke database.
  Future<int> create(Map<String, dynamic> note) async {
    final db = await instance.database;
    return await db.insert('notes', note);
  }

  /// Mengambil semua catatan dari database.
  Future<List<Map<String, dynamic>>> readAllNotes() async {
    final db = await instance.database;
    final result = await db.query('notes');
    debugPrint('Database result: $result');
    return result;
  }

  /// Update data catatan (edit).
  /// PERUBAHAN: 'createdAt' tidak di-update agar waktu pembuatan tetap asli.
  Future<int> update(Map<String, dynamic> note) async {
    final db = await instance.database;
    final id = note['id'];

    // Buat salinan map lalu hapus createdAt agar tidak tertimpa.
    final updateMap = Map<String, dynamic>.from(note);
    updateMap.remove('createdAt');

    return await db.update('notes', updateMap, where: 'id = ?', whereArgs: [id]);
  }

  /// Hapus catatan berdasarkan id-nya.
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}