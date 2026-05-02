import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../feature/home_section/home/model/note_model.dart';

final noteServiceProvider = Provider((ref) => NoteService());

class NoteService {
  final _db = FirebaseFirestore.instance;

  Stream<List<Note>> getNotes(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('notes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Note.fromMap(doc.id, doc.data()))
        .toList());
  }

  Future<void> addNote(String uid, Note note) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('notes')
        .add(note.toMap());
  }

  Future<void> updateNote(String uid, Note note) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('notes')
        .doc(note.id)
        .update(note.toMap());
  }

  Future<void> deleteNote(String uid, String noteId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('notes')
        .doc(noteId)
        .delete();
  }
}