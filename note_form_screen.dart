// ============================================================
//  VIEW — lib/views/note_form_screen.dart
//  Create a new note OR edit an existing one.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/note_controller.dart';
import '../models/note_model.dart';

/// Pastel palette users can pick for note cards.
const List<String> kNoteColors = [
  '#FFFFFF', '#FFD6D6', '#FFE9C9', '#FFF9C4',
  '#D4F4DD', '#D6ECFF', '#E8D6FF', '#FFD6F0',
];

class NoteFormScreen extends StatefulWidget {
  final Note? existingNote;

  const NoteFormScreen({super.key, this.existingNote});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _titleCtrl   = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _formKey     = GlobalKey<FormState>();

  String _selectedColor = '#FFFFFF';
  bool   _isSaving      = false;

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleCtrl.text   = widget.existingNote!.title;
      _contentCtrl.text = widget.existingNote!.content;
      _selectedColor    = widget.existingNote!.color;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final ctrl   = context.read<NoteController>();
    bool success;

    if (_isEditing) {
      success = await ctrl.updateNote(
        original: widget.existingNote!,
        title:    _titleCtrl.text,
        content:  _contentCtrl.text,
        color:    _selectedColor,
      );
    } else {
      success = await ctrl.addNote(
        title:   _titleCtrl.text,
        content: _contentCtrl.text,
        color:   _selectedColor,
      );
    }

    setState(() => _isSaving = false);

    if (success && mounted) {
      Navigator.pop(context);
    } else if (ctrl.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ctrl.errorMessage!),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: _hexToColor(_selectedColor),
      appBar: AppBar(
        backgroundColor: _hexToColor(_selectedColor),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Note' : 'New Note',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? SizedBox(
                    width: 16, height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: scheme.primary,
                    ),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(_isEditing ? 'Update' : 'Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Color picker ──────────────────────────────
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kNoteColors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final hex    = kNoteColors[i];
                  final isActive = hex == _selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = hex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width:  isActive ? 44 : 36,
                      height: isActive ? 44 : 36,
                      decoration: BoxDecoration(
                        color:  _hexToColor(hex),
                        shape:  BoxShape.circle,
                        border: Border.all(
                          color:  isActive ? scheme.primary : Colors.black12,
                          width:  isActive ? 3 : 1,
                        ),
                        boxShadow: isActive
                            ? [BoxShadow(
                                color: scheme.primary.withOpacity(0.35),
                                blurRadius: 8, spreadRadius: 1)]
                            : [],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // ── Title field ───────────────────────────────
            TextFormField(
              controller:  _titleCtrl,
              maxLength:   80,
              style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                hintText:    'Title',
                border:      InputBorder.none,
                counterText: '',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title required' : null,
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // ── Content field ─────────────────────────────
            TextFormField(
              controller:  _contentCtrl,
              maxLines:    null,
              minLines:    10,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(fontSize: 16, height: 1.6),
              decoration: const InputDecoration(
                hintText: 'Start writing your note…',
                border:   InputBorder.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
