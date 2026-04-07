// ============================================================
//  WIDGET — lib/views/widgets/note_card.dart
//  Card displayed in the grid on the home screen.
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/note_model.dart';

class NoteCard extends StatelessWidget {
  final Note     note;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final bgColor  = _hexToColor(note.color);
    final dateStr  = DateFormat('MMM d').format(note.updatedAt);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:        bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black.withOpacity(0.07)),
          boxShadow: [
            BoxShadow(
              color:       Colors.black.withOpacity(0.06),
              blurRadius:  10,
              offset:      const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // ── Content ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 44),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    maxLines:  2,
                    overflow:  TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      height:     1.3,
                    ),
                  ),
                  if (note.content.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      note.content,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5, height: 1.5, color: Colors.black54,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Footer bar ────────────────────────────────
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.04),
                  borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(18)),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 11, color: Colors.black45,
                      ),
                    ),
                    const Spacer(),
                    // Edit button
                    _ActionIcon(
                      icon:    Icons.edit_outlined,
                      tooltip: 'Edit',
                      onTap:   onEdit,
                    ),
                    // Delete button
                    _ActionIcon(
                      icon:    Icons.delete_outline_rounded,
                      tooltip: 'Delete',
                      color:   Colors.red.shade400,
                      onTap:   onDelete,
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData  icon;
  final String    tooltip;
  final Color?    color;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap:        onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Icon(icon, size: 17, color: color ?? Colors.black54),
        ),
      ),
    );
  }
}
