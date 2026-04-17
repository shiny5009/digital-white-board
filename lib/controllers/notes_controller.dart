import 'package:shared_preferences/shared_preferences.dart';

class NotesPanelController {
  final List<String> notes = [];
  final List<String> todos = [];
  static const _notesKey = 'simple_notes';
  static const _todosKey = 'simple_todos';
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    notes.clear();
    todos.clear();
    notes.addAll(_prefs!.getStringList(_notesKey) ?? []);
    todos.addAll(_prefs!.getStringList(_todosKey) ?? []);
  }

  Future<void> save() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList(_notesKey, notes);
    await _prefs!.setStringList(_todosKey, todos);
  }

  void addNote(String n) {
    notes.add(n);
    save();
  }

  void addTodo(String t) {
    todos.add(t);
    save();
  }
}
