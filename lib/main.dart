import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:universal_platform/universal_platform.dart';
import 'di/locator.dart';
import 'routes/go_router.dart';
import 'package:provider/provider.dart';
import 'bloc/note_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Entry point utama aplikasi.
/// Menginisialisasi database tergantung platform, setup dependency injection GetIt,
/// dan menjalankan aplikasi NoteApp.
void main() {
  // Inisialisasi sqflite untuk desktop/web (ffi)
  if (UniversalPlatform.isWindows ||
      UniversalPlatform.isLinux ||
      UniversalPlatform.isMacOS) {
    sqfliteFfiInit(); // Untuk platform desktop
  }

  // Pilih database factory sesuai platform (web, mobile, desktop)
  if (kIsWeb) {
    log('Running on Web');
    databaseFactory = databaseFactoryFfiWeb; // Untuk web
  } else {
    databaseFactory = databaseFactoryFfi; // Untuk mobile/desktop lainnya
  }

  setupLocator(); // Setup dependency injection GetIt
  runApp(const NoteApp());
}

/// Root widget utama aplikasi.
/// Sumber Bloc diinject lewat Provider (GetIt).
class NoteApp extends StatelessWidget {
  const NoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider untuk inject NoteBloc ke seluruh aplikasi. 
        // Diambil dari locator GetIt, dan dibersihkan saat widget disposed.
        Provider<NoteBloc>(
          create: (_) => locator<NoteBloc>(),
          dispose: (_, bloc) => bloc.close(),
        ),
      ],
      child: MaterialApp.router(
        // Konfigurasi go_router untuk navigasi antar halaman
        routerConfig: AppRouter().router,
        debugShowCheckedModeBanner: false, // Hilangkan banner debug
      ),
    );
  }
}