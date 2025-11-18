import 'package:get_it/get_it.dart';
import '../model/database_helper.dart';
import '../bloc/note_bloc.dart';

/// Inisialisasi instance GetIt untuk dependency injection.
final locator = GetIt.instance;

/// setupLocator digunakan untuk mendaftarkan dependency yang dibutuhkan aplikasi.
/// Dependency seperti DatabaseHelper dan NoteBloc di-register di sini agar bisa dipanggil
// ignore: unintended_html_in_doc_comment
/// dari file manapun dengan locator.get<T>() tanpa perlu inisialisasi manual.
void setupLocator() {
  // Register DatabaseHelper sebagai singleton (hanya dibuat sekali seumur aplikasi).
  locator.registerLazySingleton(() => DatabaseHelper.instance);

  // Register NoteBloc sebagai factory (setiap pemanggilan akan buat instance baru),
  // dengan dependency DatabaseHelper yang diambil dari singleton di atas.
  locator.registerFactory(() => NoteBloc(locator<DatabaseHelper>()));
}