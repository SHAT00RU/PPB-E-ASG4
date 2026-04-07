// ============================================================
//  VIEW — lib/views/note_list_screen.dart
//  Home screen: search bar + note grid + FAB to add.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../controllers/note_controller.dart';
import '../models/note_model.dart';
import 'note_form_screen.dart';
import 'note_detail_screen.dart';
import 'widgets/note_card.dart';
import 'widgets/empty_state.dart';
import 'widgets/search_bar_widget.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  @override
  void initState() {
    super.initState();
    // Load notes after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoteController>().loadNotes();
    });
  }

  void _openForm(BuildContext context, {Note? note}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(existingNote: note)),
    ).then((_) => context.read<NoteController>().loadNotes());
  }

  void _openDetail(BuildContext context, Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
    ).then((_) => context.read<NoteController>().loadNotes());
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete all notes?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade400),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<NoteController>().deleteAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl   = context.watch<NoteController>();
    final notes  = ctrl.notes;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: scheme.surface,
        title: Text(
          'My Notes',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
        ),
        actions: [
          if (notes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Delete all',
              onPressed: () => _confirmDeleteAll(context),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SearchBarWidget(
              query: ctrl.searchQuery,
              onChanged: (q) => context.read<NoteController>().search(q),
              onClear:   ()  => context.read<NoteController>().clearSearch(),
            ),
          ),

          // ── Error banner ────────────────────────────────
          if (ctrl.errorMessage != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: scheme.error, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ctrl.errorMessage!,
                      style: TextStyle(color: scheme.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          // ── Note grid ───────────────────────────────────
          Expanded(
            child: ctrl.isLoading
                ? const Center(child: CircularProgressIndicator())
                : notes.isEmpty
                    ? EmptyState(
                        isSearch: ctrl.searchQuery.isNotEmpty,
                        onAdd: () => _openForm(context),
                      )
                    : AnimationLimiter(
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:    2,
                            crossAxisSpacing:  12,
                            mainAxisSpacing:   12,
                            childAspectRatio:  0.85,
                          ),
                          itemCount: notes.length,
                          itemBuilder: (ctx, i) {
                            return AnimationConfiguration.staggeredGrid(
                              position:    i,
                              columnCount: 2,
                              duration:    const Duration(milliseconds: 375),
                              child: ScaleAnimation(
                                child: FadeInAnimation(
                                  child: NoteCard(
                                    note:     notes[i],
                                    onTap:    () => _openDetail(context, notes[i]),
                                    onEdit:   () => _openForm(context, note: notes[i]),
                                    onDelete: () async {
                                      await context
                                          .read<NoteController>()
                                          .deleteNote(notes[i].id!);
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:  () => _openForm(context),
        icon:       const Icon(Icons.add_rounded),
        label:      const Text('New note'),
        elevation:  4,
      ),
    );
  }
}
