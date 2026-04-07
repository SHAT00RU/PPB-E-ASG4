// ============================================================
//  ENTRY POINT — lib/main.dart
//  Wires up the Provider (controller) and launches the app.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/note_controller.dart';
import 'views/note_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NoteController(),
      child: MaterialApp(
        title:        'Notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3:    true,
          colorSchemeSeed: const Color(0xFF6C63FF),
          fontFamily:      'Roboto',
          appBarTheme: const AppBarTheme(centerTitle: false),
        ),
        home: const NoteListScreen(),
      ),
    );
  }
}
