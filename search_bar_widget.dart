// ============================================================
//  WIDGET — lib/views/widgets/search_bar_widget.dart
// ============================================================

import 'package:flutter/material.dart';

class SearchBarWidget extends StatefulWidget {
  final String   query;
  final ValueChanged<String> onChanged;
  final VoidCallback         onClear;

  const SearchBarWidget({
    super.key,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.text = widget.query;
  }

  @override
  void didUpdateWidget(SearchBarWidget old) {
    super.didUpdateWidget(old);
    if (widget.query != old.query && widget.query.isEmpty) {
      _ctrl.clear();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller:  _ctrl,
      onChanged:   widget.onChanged,
      style:       const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText:    'Search notes…',
        prefixIcon:  const Icon(Icons.search_rounded, size: 20),
        suffixIcon: _ctrl.text.isNotEmpty
            ? IconButton(
                icon:    const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  _ctrl.clear();
                  widget.onClear();
                },
              )
            : null,
        filled:      true,
        fillColor:   scheme.surfaceContainerHighest.withOpacity(0.5),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:   BorderSide.none,
        ),
      ),
    );
  }
}
