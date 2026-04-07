// ============================================================
//  VIEW — lib/views/note_detail_screen.dart
//  Full-screen read view for a single note.
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/note_controller.dart';
import '../models/note_model.dart';
import 'note_form_screen.dart';

class NoteDetailScreen extends StatefulWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late Note _note;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
  }

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete note?'),
        content: const Text('This note will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade400),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<NoteController>().deleteNote(_note.id!);
      if (context.mounted) Navigator.pop(context);
    }
  }

  void _openEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteFormScreen(existingNote: _note),
      ),
    ).then((_) {
      // Refresh the note from controller if updated
      final updated = context
          .read<NoteController>()
          .notes
          .where((n) => n.id == _note.id)
          .toList();
      if (updated.isNotEmpty) setState(() => _note = updated.first);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _hexToColor(_note.color);
    final fmt     = DateFormat('MMM d, yyyy  h:mm a');

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation:  0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon:    const Icon(Icons.edit_rounded),
            tooltip: 'Edit',
            onPressed: () => _openEdit(context),
          ),
          IconButton(
            icon:    const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              _note.title,
              style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w800,
                letterSpacing: -0.5, height: 1.2,
              ),
            ),
            const SizedBox(height: 10),

            // Timestamps
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 14,
                    color: Colors.black45),
                const SizedBox(width: 4),
                Text(
                  'Updated ${fmt.format(_note.updatedAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14,
                    color: Colors.black45),
                const SizedBox(width: 4),
                Text(
                  'Created ${fmt.format(_note.createdAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(),
            ),

            // Content
            SelectableText(
              _note.content.isEmpty ? '(No content)' : _note.content,
              style: TextStyle(
                fontSize: 16, height: 1.7,
                color: _note.content.isEmpty ? Colors.black38 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
