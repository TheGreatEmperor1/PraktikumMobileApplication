import 'package:go_router/go_router.dart';
import '../screen/list_note_screen.dart';
import '../screen/add_note_screen.dart';
import '../screen/detail_note_screen.dart';
import '../screen/edit_note_screen.dart';

/// AppRouter berisi konfigurasi semua route aplikasi menggunakan go_router.
/// Setiap route mengarahkan ke screen berbeda sesuai fitur aplikasi.
class AppRouter {
  /// Instance GoRouter dengan daftar route.
  final GoRouter router = GoRouter(
    routes: [
      // Route tampilan utama: daftar semua catatan
      GoRoute(
        path: '/',
        builder: (context, state) => const ListNoteScreen(),
      ),
      // Route untuk menambah catatan baru
      GoRoute(
        path: '/add-note',
        builder: (context, state) => const AddNoteScreen(),
      ),
      // Route untuk melihat detail note, menerima parameter ID
      GoRoute(
        path: '/detail-note/:id',
        builder: (context, state) {
          final id = int.tryParse(state.params['id']!) ?? 0;
          return DetailNoteScreen(id: id);
        },
      ),
      // Route untuk edit catatan, menerima ID, title, dan content sebagai parameter/query params
      GoRoute(
        path: '/edit-note/:id',
        builder: (context, state) {
          final id = int.tryParse(state.params['id'] ?? '0') ?? 0;
          final title = state.queryParams['title'] ?? '';
          final content = state.queryParams['content'] ?? '';
          return EditNoteScreen(
            id: id,
            title: title,
            content: content,
          );
        },
      ),
    ],
  );
}