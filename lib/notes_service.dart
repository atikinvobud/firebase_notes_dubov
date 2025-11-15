import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_notes_dubov/note_with_id.dart';
import 'note.dart'; 

class NotesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addNote(Note note) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Пользователь не авторизован');

    final notesRef = _firestore.collection('users').doc(user.uid).collection('notes');

    await notesRef.add({
      'title': note.title,
      'content': note.content,
      'createdAt': note.createdAt,
      'updatedAt': note.updatedAt,
    });
  }

  Stream<List<NoteWithId>> getNotesStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Пользователь не авторизован');

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return NoteWithId(
                id: doc.id,
                note: Note(
                  title: data['title'] ?? '',
                  content: data['content'] ?? '',
                  createdAt: data['createdAt'] ?? Timestamp.now(),
                  updatedAt: data['updatedAt'] ?? Timestamp.now(),
                ),
              );
            }).toList());
  }

  Future<void> updateNote(String noteId, Note note) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Пользователь не авторизован');

    final noteRef = _firestore.collection('users').doc(user.uid).collection('notes').doc(noteId);

    await noteRef.update({
      'title': note.title,
      'content': note.content,
      'updatedAt': note.updatedAt,
    });
  }

  Future<void> deleteNote(String noteId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Пользователь не авторизован');

    final noteRef = _firestore.collection('users').doc(user.uid).collection('notes').doc(noteId);
    await noteRef.delete();
  }
}
