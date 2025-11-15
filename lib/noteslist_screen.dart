import 'package:flutter/material.dart';
import 'note_with_id.dart';
import 'notes_service.dart';
import 'auth_service.dart';
import 'edit_note_screen.dart';
import 'note_tile.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final NotesService _notesService = NotesService();
  final AuthService _authService = AuthService();

  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeUser();
  }

  Future<void> _initializeUser() async {
    try {
      await _authService.signInAnonymously();
    } catch (e) {
      debugPrint('Ошибка при авторизации: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addOrEditNote({NoteWithId? noteWithId}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditNoteScreen(noteWithId: noteWithId),
      ),
    );
  }

  Future<void> _deleteNote(NoteWithId noteWithId) async {
    await _notesService.deleteNote(noteWithId.id);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(
            hintText: 'Поиск...',
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _searchQuery = value),
        ),
      ),
      body: StreamBuilder<List<NoteWithId>>(
        stream: _notesService.getNotesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }

          final notes = snapshot.data ?? [];
          final filteredNotes = notes
              .where((n) =>
                  n.note.title.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();

          if (filteredNotes.isEmpty) {
            return const Center(child: Text('Нет заметок'));
          }

          return ListView.builder(
            itemCount: filteredNotes.length,
            itemBuilder: (context, index) {
              final noteWithId = filteredNotes[index];
              final note = noteWithId.note;

              return Dismissible(
                key: Key(noteWithId.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => _deleteNote(noteWithId),
                child: NoteTile(
                  note: note,
                  onTap: () => _addOrEditNote(noteWithId: noteWithId),
                  onDelete: () => _deleteNote(noteWithId),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditNote(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
