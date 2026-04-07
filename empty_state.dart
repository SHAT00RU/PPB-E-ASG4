// ============================================================
//  WIDGET — lib/views/widgets/empty_state.dart
// ============================================================

import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final bool         isSearch;
  final VoidCallback onAdd;

  const EmptyState({super.key, this.isSearch = false, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearch
                  ? Icons.search_off_rounded
                  : Icons.note_alt_outlined,
              size:  72,
              color: scheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              isSearch ? 'No notes found' : 'No notes yet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.black54,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isSearch
                  ? 'Try a different search term.'
                  : 'Tap the button below to create your first note!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black38, fontSize: 14),
            ),
            if (!isSearch) ...[
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: onAdd,
                icon:  const Icon(Icons.add_rounded),
                label: const Text('Create note'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
