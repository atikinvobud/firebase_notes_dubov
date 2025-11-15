import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'note.dart';
import 'note_with_id.dart';
import 'notes_service.dart';

class EditNoteScreen extends StatefulWidget {
  final NoteWithId? noteWithId;
  const EditNoteScreen({super.key, this.noteWithId});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final NotesService _notesService = NotesService();

  late String _title;
  late String _content;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _title = widget.noteWithId?.note.title ?? '';
    _content = widget.noteWithId?.note.content ?? '';
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isSaving = true);

    try {
      final now = Timestamp.now();
      final newNote = Note(
        title: _title,
        content: _content,
        createdAt: widget.noteWithId?.note.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.noteWithId == null) {
        await _notesService.addNote(newNote);
      } else {
        await _notesService.updateNote(widget.noteWithId!.id, newNote);
      }

      Navigator.pop(context); // Возвращаемся после сохранения
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при сохранении: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.noteWithId == null ? 'Новая заметка' : 'Редактировать'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveNote,
          ),
        ],
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      initialValue: _title,
                      decoration: const InputDecoration(labelText: 'Заголовок'),
                      validator: (v) => v!.isEmpty ? 'Введите заголовок' : null,
                      onSaved: (v) => _title = v!.trim(),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: _content,
                        decoration: const InputDecoration(labelText: 'Содержание'),
                        maxLines: null,
                        expands: true,
                        onSaved: (v) => _content = v ?? '',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
