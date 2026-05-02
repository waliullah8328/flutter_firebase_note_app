import 'package:flutter/material.dart';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/auth_service.dart';
import '../../../../route/route_helper.dart';
import '../controller/auth_controller_provider.dart';
import '../controller/home_note_controller.dart';
import '../controller/note_controller.dart';
import '../model/note_model.dart';

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;
    final notesAsync = ref.watch(notesProvider);
    final noteState = ref.watch(homeNoteControllerProvider);

    /// Logout
    Future<void> logout() async {
      await ref.read(authControllerProvider.notifier).signOut();
      if (context.mounted) context.go(AppRoutes.login);
    }

    /// Show snackbar for errors
    ref.listen(homeNoteControllerProvider, (prev, next) {
      next.whenOrNull(
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        },
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),

      /// ➕ Add Note Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6C63FF),
        onPressed: () => _openNoteDialog(context, ref),
        child: const Icon(Icons.add),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              /// Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Hello ${user?.displayName ?? user?.email ?? ''}",
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18),
                  ),
                  IconButton(
                    onPressed: logout,
                    icon:
                    const Icon(Icons.logout, color: Colors.white),
                  )
                ],
              ),

              const SizedBox(height: 10),

              /// 🔄 Loading indicator (controller)
              if (noteState.isLoading)
                const LinearProgressIndicator(),

              const SizedBox(height: 10),

              /// Notes List
              Expanded(
                child: notesAsync.when(
                  data: (notes) {
                    if (notes.isEmpty) {
                      return const Center(
                        child: Text(
                          "No Notes Yet",
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: notes.length,
                      itemBuilder: (_, i) {
                        final note = notes[i];

                        return Card(
                          color: const Color(0xFF16161F),
                          child: ListTile(
                            title: Text(
                              note.title,
                              style: const TextStyle(
                                  color: Colors.white),
                            ),
                            subtitle: Text(
                              note.description,
                              style: const TextStyle(
                                  color: Colors.white70),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                /// ✏️ Edit
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blue),
                                  onPressed: () => _openNoteDialog(
                                    context,
                                    ref,
                                    note: note,
                                  ),
                                ),

                                /// 🗑 Delete
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    ref
                                        .read(
                                        homeNoteControllerProvider
                                            .notifier)
                                        .deleteNote(note.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },

                  loading: () => const Center(
                      child: CircularProgressIndicator()),

                  error: (e, _) => Center(
                    child: Text(
                      e.toString(),
                      style:
                      const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
void _openNoteDialog(BuildContext context, WidgetRef ref,
    {Note? note}) {
  final title = TextEditingController(text: note?.title);
  final desc = TextEditingController(text: note?.description);

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(note == null ? "Add Note" : "Edit Note"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(hintText: "Title"),
          ),
          TextField(
            controller: desc,
            decoration:
            const InputDecoration(hintText: "Description"),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            final controller =
            ref.read(homeNoteControllerProvider.notifier);

            /// Validation
            if (title.text.trim().isEmpty) return;

            if (note == null) {
              await controller.addNote(
                title.text.trim(),
                desc.text.trim(),
              );
            } else {
              await controller.updateNote(
                Note(
                  id: note.id,
                  title: title.text.trim(),
                  description: desc.text.trim(),
                ),
              );
            }

            if (context.mounted) Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    ),
  );
}