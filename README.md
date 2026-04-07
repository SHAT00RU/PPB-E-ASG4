# 📝 Flutter Notes App — CRUD + MVC + SQLite

A clean Flutter Notes application with full **CRUD** operations backed by a local **SQLite** database,
structured using an **MVC-like architecture**.

---

## 📁 Project Structure

```
lib/
├── main.dart                         # Entry point — wires Provider + theme
│
├── models/
│   └── note_model.dart               # MODEL: Note entity, toMap(), fromMap()
│
├── db/
│   └── database_helper.dart          # DATA LAYER: SQLite singleton, raw CRUD SQL
│
├── controllers/
│   └── note_controller.dart          # CONTROLLER: business logic, state, ChangeNotifier
│
└── views/
    ├── note_list_screen.dart          # VIEW: Home — note grid + search
    ├── note_form_screen.dart          # VIEW: Create / Edit form
    ├── note_detail_screen.dart        # VIEW: Full note read view
    └── widgets/
        ├── note_card.dart             # WIDGET: Card in the grid
        ├── search_bar_widget.dart     # WIDGET: Search input
        └── empty_state.dart           # WIDGET: Empty / no-results state
```

---

## 🏛️ Architecture Layers

| Layer          | File(s)                          | Responsibility                                              |
|----------------|----------------------------------|-------------------------------------------------------------|
| **Model**      | `note_model.dart`                | Data structure, serialization / deserialization             |
| **Data / DB**  | `database_helper.dart`           | Raw SQLite operations — no business logic                   |
| **Controller** | `note_controller.dart`           | Business logic, validation, state management (ChangeNotifier) |
| **View**       | `*_screen.dart`, `widgets/`      | UI only — reads from controller, calls controller methods   |

---

## ✅ CRUD Operations

| Operation | Controller method         | DB method          |
|-----------|---------------------------|--------------------|
| **Create** | `addNote(...)`            | `db.insert()`      |
| **Read**   | `loadNotes()` / `search()` | `db.fetchAll()` / `db.search()` |
| **Update** | `updateNote(...)`         | `db.update()`      |
| **Delete** | `deleteNote(id)`          | `db.delete()`      |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Android Studio / VS Code with Flutter plugin

### Run

```bash
flutter pub get
flutter run
```

### Run on a physical device or emulator
```bash
flutter devices          # list available devices
flutter run -d <device>  # run on specific device
```

---

## 📦 Dependencies

| Package                       | Purpose                              |
|-------------------------------|--------------------------------------|
| `sqflite`                     | SQLite local database                |
| `path`                        | Resolve database file path           |
| `provider`                    | State management (ChangeNotifier)    |
| `intl`                        | Date formatting                      |
| `flutter_staggered_animations`| Animated grid entry transitions      |

---

## 🔑 Key Design Decisions

- **`DatabaseHelper`** is a **singleton** — only one DB connection exists throughout the app lifecycle.
- **`NoteController`** extends `ChangeNotifier` — views rebuild automatically when state changes via `notifyListeners()`.
- **Views never touch the DB directly** — they only call controller methods.
- **Color theming per note** — each note stores a hex color, applied to its card and form background.
- **Search** is handled in SQL (`LIKE` query), keeping the controller stateless about filter logic.

---

## 📸 Screens

| Screen            | Description                                     |
|-------------------|-------------------------------------------------|
| `NoteListScreen`  | Staggered 2-column grid, search bar, FAB to add |
| `NoteFormScreen`  | Title + content fields, color picker, save/update |
| `NoteDetailScreen`| Read-only full view with edit & delete actions  |
