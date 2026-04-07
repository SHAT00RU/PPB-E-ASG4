// ============================================================
//  CONTROLLER — lib/controllers/note_controller.dart
//  Mediates between the View and the DatabaseHelper.
//  Holds app state and exposes CRUD methods + notifier.
// ============================================================

import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../db/database_helper.dart';

class NoteController extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // ── State ────────────────────────────────────────────────
  List<Note>  _notes        = [];
  bool        _isLoading    = false;
  String?     _errorMessage;
  String      _searchQuery  = '';

  // ── Getters ──────────────────────────────────────────────
  List<Note>  get notes        => _notes;
  bool        get isLoading    => _isLoading;
  String?     get errorMessage => _errorMessage;
  String      get searchQuery  => _searchQuery;

  // ── Internal helpers ─────────────────────────────────────
  void _setLoading(bool v)      { _isLoading = v;    notifyListeners(); }
  void _setError(String? msg)   { _errorMessage = msg; notifyListeners(); }

  List<Note> _mapRows(List<Map<String, dynamic>> rows) =>
      rows.map(Note.fromMap).toList();

  // ── READ ─────────────────────────────────────────────────

  /// Load all notes (or filtered notes if a search is active).
  Future<void> loadNotes() async {
    _setLoading(true);
    _setError(null);
    try {
      final rows = _searchQuery.isEmpty
          ? await _db.fetchAll()
          : await _db.search(_searchQuery);
      _notes = _mapRows(rows);
    } catch (e) {
      _setError('Failed to load notes: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Update search query and reload.
  Future<void> search(String query) async {
    _searchQuery = query.trim();
    await loadNotes();
  }

  /// Clear the active search.
  Future<void> clearSearch() => search('');

  // ── CREATE ───────────────────────────────────────────────

  /// Add a new note and refresh the list.
  Future<bool> addNote({
    required String title,
    required String content,
    String color = '#FFFFFF',
  }) async {
    if (title.trim().isEmpty) {
      _setError('Title cannot be empty.');
      return false;
    }
    _setError(null);
    try {
      final note = Note(
        title:   title.trim(),
        content: content.trim(),
        color:   color,
      );
      await _db.insert(note);
      await loadNotes();
      return true;
    } catch (e) {
      _setError('Failed to save note: $e');
      return false;
    }
  }

  // ── UPDATE ───────────────────────────────────────────────

  /// Update an existing note and refresh the list.
  Future<bool> updateNote({
    required Note original,
    required String title,
    required String content,
    String? color,
  }) async {
    if (title.trim().isEmpty) {
      _setError('Title cannot be empty.');
      return false;
    }
    _setError(null);
    try {
      final updated = original.copyWith(
        title:     title.trim(),
        content:   content.trim(),
        color:     color ?? original.color,
        updatedAt: DateTime.now(),
      );
      await _db.update(updated);
      await loadNotes();
      return true;
    } catch (e) {
      _setError('Failed to update note: $e');
      return false;
    }
  }

  // ── DELETE ───────────────────────────────────────────────

  /// Delete a note by id and refresh the list.
  Future<bool> deleteNote(int id) async {
    _setError(null);
    try {
      await _db.delete(id);
      await loadNotes();
      return true;
    } catch (e) {
      _setError('Failed to delete note: $e');
      return false;
    }
  }

  /// Delete all notes.
  Future<bool> deleteAll() async {
    _setError(null);
    try {
      await _db.deleteAll();
      await loadNotes();
      return true;
    } catch (e) {
      _setError('Failed to delete all notes: $e');
      return false;
    }
  }
}
