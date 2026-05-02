import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/auth_service.dart';
import '../../../../core/services/note_service.dart';

import '../model/note_model.dart';

final homeNoteControllerProvider =
StateNotifierProvider<HomeNoteController, AsyncValue<void>>((ref) {
  return HomeNoteController(ref);
});

class HomeNoteController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  HomeNoteController(this.ref) : super(const AsyncData(null));

  String? get _uid => ref.read(authServiceProvider).currentUser?.uid;

  /// 🔥 reusable runner
  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  /// ✅ Add Note
  Future<void> addNote(String title, String description) async {
    if (_uid == null) return;

    await _run(() async {
      final note = Note(
        id: '',
        title: title,
        description: description,
      );

      await ref.read(noteServiceProvider).addNote(_uid!, note);
    });
  }

  /// ✅ Update Note
  Future<void> updateNote(Note note) async {
    if (_uid == null) return;

    await _run(() async {
      await ref.read(noteServiceProvider).updateNote(_uid!, note);
    });
  }

  /// ✅ Delete Note
  Future<void> deleteNote(String noteId) async {
    if (_uid == null) return;

    await _run(() async {
      await ref.read(noteServiceProvider).deleteNote(_uid!, noteId);
    });
  }
}