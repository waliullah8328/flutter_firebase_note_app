import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/auth_service.dart';
import '../../../../core/services/note_service.dart';
import '../model/note_model.dart';


final notesProvider = StreamProvider<List<Note>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;

  // No user → empty stream
  if (user == null) return const Stream.empty();

  // watch noteServiceProvider so it rebuilds when user changes
  return ref.watch(noteServiceProvider).getNotes(user.uid);
});