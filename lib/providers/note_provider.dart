// lib/providers/note_provider.dart
import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/note.dart';

class NoteProvider extends ChangeNotifier {
  // danh sách ghi chú trong bộ nhớ
  List<Note> _notes = [];
  List<Note> get notes => _notes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // đọc tất cả note từ DB
  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    _notes = await DatabaseHelper.instance.readAll();

    _isLoading = false;
    notifyListeners();
  }

  // tạo note mới
  Future<void> addNote(String title, String content) async {
    final now = DateTime.now();
    final note = Note(
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );

    await DatabaseHelper.instance.create(note);
    await loadNotes(); // reload list để UI tự update
  }

  // cập nhật note cũ
  Future<void> updateNote(Note oldNote, String title, String content) async {
    final updated = Note(
      id: oldNote.id,
      title: title,
      content: content,
      createdAt: oldNote.createdAt,
      updatedAt: DateTime.now(),
    );

    await DatabaseHelper.instance.update(updated);
    await loadNotes();
  }

  // xoá note
  Future<void> deleteNote(Note note) async {
    if (note.id == null) return;
    await DatabaseHelper.instance.delete(note.id!);
    await loadNotes();
  }
}
