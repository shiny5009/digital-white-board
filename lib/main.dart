// digital_workspace_main.dart
// Full Digital Whiteboard Workspace App with Pencil, Eraser, Color Palette, Undo/Redo, Save
// Dependencies in pubspec.yaml:
//   flutter:
//     sdk: flutter
//   path_provider: ^2.0.0
//   shared_preferences: ^2.0.0

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

// ---------------------- Global Settings ----------------------
class GlobalSettingsController {
  static final GlobalSettingsController _instance =
      GlobalSettingsController._internal();
  factory GlobalSettingsController() => _instance;
  GlobalSettingsController._internal();

  Color pencilColor = Colors.black;
  String fontFamily = 'Roboto';
  double fontSize = 18.0;
  double strokeWidth = 3.0;
}

// ---------------------- Main ----------------------
void main() {
  runApp(const DigitalWorkspaceApp());
}

class DigitalWorkspaceApp extends StatelessWidget {
  const DigitalWorkspaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Whiteboard Workspace',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const DashboardScreen(),
    );
  }
}

// ---------------------- Dashboard ----------------------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspace Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SearchPage())),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(12),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _buildTile(context, Icons.brush, 'Whiteboard', const WhiteboardScreen()),
          _buildTile(context, Icons.content_paste, 'Clipboard', const ClipboardPage()),
          _buildTile(context, Icons.palette, 'Color Palette', const ColorPalettePage()),
          _buildTile(context, Icons.font_download, 'Font Library', const FontLibraryPage()),
          _buildTile(context, Icons.delete, 'Recycle Bin', const RecycleBinPage()),
          _buildTile(context, Icons.backup, 'Backup & Restore', const BackupRestorePage()),
          _buildTile(context, Icons.history, 'Recent Items', const RecentItemsPage()),
          _buildTile(context, Icons.folder, 'Folders', const FolderPage()),
          _buildTile(context, Icons.calendar_today, 'Calendar', const CalendarPage()),
          _buildTile(context, Icons.music_note, 'Nature Sound', const NatureSoundPage()),
        ],
      ),
    );
  }

  Widget _buildTile(BuildContext context, IconData icon, String title, Widget page) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.blueAccent),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------- Search Page ----------------------
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String query = '';
  final NotesPanelController controller = NotesPanelController();
  final FolderStore folderStore = FolderStore();
  final CalendarStore calendarStore = CalendarStore();

  @override
  void initState() {
    super.initState();
    controller.load();
    folderStore.load();
    calendarStore.load();
  }

  @override
  Widget build(BuildContext context) {
    final resultsNotes = controller.notes
        .where((n) => n.toLowerCase().contains(query.toLowerCase()))
        .toList();
    final resultsTodos = controller.todos
        .where((t) => t.toLowerCase().contains(query.toLowerCase()))
        .toList();

    final folderMatches = folderStore.folders
        .expand((f) => f.notes.map((n) => {'folder': f.name, 'note': n}))
        .where((m) => (m['note']!).toLowerCase().contains(query.toLowerCase()))
        .toList();

    final calendarMatches = calendarStore.mapEntries.entries
        .expand((e) => (e.value).map((n) => {'date': e.key, 'note': n}))
        .where((m) => (m['note']!).toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Notes & ToDo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search notes, todos, folder notes, calendar notes...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (resultsNotes.isNotEmpty) ...[
                  const ListTile(title: Text('Notes', style: TextStyle(fontWeight: FontWeight.bold))),
                  ...resultsNotes.map((n) => ListTile(title: Text(n))),
                ],
                if (resultsTodos.isNotEmpty) ...[
                  const ListTile(title: Text('ToDos', style: TextStyle(fontWeight: FontWeight.bold))),
                  ...resultsTodos.map((t) => ListTile(title: Text(t))),
                ],
                if (folderMatches.isNotEmpty) ...[
                  const ListTile(title: Text('Folder Notes', style: TextStyle(fontWeight: FontWeight.bold))),
                  ...folderMatches.map((m) => ListTile(title: Text('${m['folder']}: ${m['note']}'))),
                ],
                if (calendarMatches.isNotEmpty) ...[
                  const ListTile(title: Text('Calendar Notes', style: TextStyle(fontWeight: FontWeight.bold))),
                  ...calendarMatches.map((m) => ListTile(title: Text('${m['date']}: ${m['note']}'))),
                ],
                if (resultsNotes.isEmpty && resultsTodos.isEmpty && folderMatches.isEmpty && calendarMatches.isEmpty) 
                  const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text('No matches', textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------- Placeholder Pages ----------------------
class ClipboardPage extends StatelessWidget { const ClipboardPage({super.key}); @override Widget build(BuildContext context) => _placeholderPage('Clipboard'); }
class ColorPalettePage extends StatelessWidget { const ColorPalettePage({super.key}); @override Widget build(BuildContext context) => _placeholderPage('Color Palette'); }
// ---------------------- Font Library Page ----------------------
class FontLibraryPage extends StatefulWidget {
  const FontLibraryPage({super.key});

  @override
  State<FontLibraryPage> createState() => _FontLibraryPageState();
}

class _FontLibraryPageState extends State<FontLibraryPage> {
  final settings = GlobalSettingsController();

  final fonts = ["Roboto", "Courier", "Times New Roman", "Arial", "Georgia", "Verdana"];
  final fontSizes = [14.0, 16.0, 18.0, 20.0, 24.0, 28.0];

  String selectedFont = "Roboto";
  double selectedSize = 18.0;

  @override
  void initState() {
    super.initState();
    selectedFont = settings.fontFamily;
    selectedSize = settings.fontSize;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Font Library")),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text("Choose Font Style", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView(
              children: fonts.map((f) {
                return ListTile(
                  title: Text("Sample Text", style: TextStyle(fontFamily: f, fontSize: 20)),
                  trailing: selectedFont == f ? const Icon(Icons.check, color: Colors.blue) : null,
                  onTap: () {
                    setState(() {
                      selectedFont = f;
                      settings.fontFamily = f;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Font set to $f")),
                    );
                  },
                );
              }).toList(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text("Choose Font Size", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Wrap(
            spacing: 10,
            children: fontSizes.map((s) {
              return ChoiceChip(
                label: Text(s.toInt().toString()),
                selected: selectedSize == s,
                onSelected: (_) {
                  setState(() {
                    selectedSize = s;
                    settings.fontSize = s;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Font size set to ${s.toInt()}")),
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class RecycleBinPage extends StatelessWidget { const RecycleBinPage({super.key}); @override Widget build(BuildContext context) => _placeholderPage('Recycle Bin'); }
class BackupRestorePage extends StatelessWidget { const BackupRestorePage({super.key}); @override Widget build(BuildContext context) => _placeholderPage('Backup & Restore'); }
class RecentItemsPage extends StatelessWidget { const RecentItemsPage({super.key}); @override Widget build(BuildContext context) => _placeholderPage('Recent Items'); }
// ---------------------- Folder Page ----------------------
class FolderPage extends StatelessWidget { 
  const FolderPage({super.key}); 
  @override 
  Widget build(BuildContext context) => _placeholderPage('Folders'); 
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final CalendarStore calendarStore = CalendarStore();
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _todoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    calendarStore.load().then((_) => setState(() {}));
  }

  List<String> get _dayNotes {
    final key = _selectedDay.toIso8601String().split('T')[0];
    return calendarStore.mapEntries[key] ?? [];
  }

  void _addEntry(String text) async {
    final key = _selectedDay.toIso8601String().split('T')[0];
    calendarStore.mapEntries.putIfAbsent(key, () => []);
    calendarStore.mapEntries[key]!.add(text);
    await calendarStore.save();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calendar Notes")),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarFormat: CalendarFormat.month,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("Notes & ToDos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                ..._dayNotes.map((n) => ListTile(title: Text(n))),
                if (_dayNotes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text("No notes/todos for this day", textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(controller: _noteController, decoration: const InputDecoration(hintText: "New note")),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () {
                        if (_noteController.text.trim().isEmpty) return;
                        _addEntry("Note: ${_noteController.text.trim()}");
                        _noteController.clear();
                      },
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(controller: _todoController, decoration: const InputDecoration(hintText: "New todo")),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () {
                        if (_todoController.text.trim().isEmpty) return;
                        _addEntry("Todo: ${_todoController.text.trim()}");
                        _todoController.clear();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NatureSoundPage extends StatelessWidget { const NatureSoundPage({super.key}); @override Widget build(BuildContext context) => _placeholderPage('Nature Sound'); }
Widget _placeholderPage(String title) => Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: Text('$title page coming soon', style: const TextStyle(fontSize: 18))));

// ---------------------- Notes Panel Controller ----------------------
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

  String getAllText() {
    final sb = StringBuffer();
    sb.writeln('--- Notes ---');
    for (var n in notes) {
      sb.writeln('- $n');
    }
    sb.writeln('\n--- ToDos ---');
    for (var t in todos) {
      sb.writeln('- $t');
    }
    return sb.toString();
  }
}

// ---------------------- Notes Panel Widget ----------------------
class NotesPanel extends StatefulWidget {
  final NotesPanelController controller;
  const NotesPanel({required this.controller, super.key});

  @override
  State<NotesPanel> createState() => _NotesPanelState();
}

class _NotesPanelState extends State<NotesPanel> {
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _todoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Notes Panel', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text('Notes', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  ...widget.controller.notes.map((n) => ListTile(
  title: Text(
    n,
    style: TextStyle(
      fontFamily: GlobalSettingsController().fontFamily,
      fontSize: GlobalSettingsController().fontSize,
    ),
  ),
)),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text('ToDos', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  ...widget.controller.todos.map((t) => ListTile(
  title: Text(
    t,
    style: TextStyle(
      fontFamily: GlobalSettingsController().fontFamily,
      fontSize: GlobalSettingsController().fontSize,
    ),
  ),
)),

                  const SizedBox(height: 24),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(controller: _noteController, decoration: const InputDecoration(hintText: 'New note')),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          final text = _noteController.text.trim();
                          if (text.isEmpty) return;
                          widget.controller.addNote(text);
                          _noteController.clear();
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(controller: _todoController, decoration: const InputDecoration(hintText: 'New todo')),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          final text = _todoController.text.trim();
                          if (text.isEmpty) return;
                          widget.controller.addTodo(text);
                          _todoController.clear();
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------- Whiteboard Screen ----------------------
class WhiteboardScreen extends StatefulWidget {
  const WhiteboardScreen({super.key});

  @override
  State<WhiteboardScreen> createState() => _WhiteboardScreenState();
}

class _WhiteboardScreenState extends State<WhiteboardScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  final NotesPanelController notesController = NotesPanelController();
  final DrawingController drawingController = DrawingController();

  Color selectedColor = Colors.black;
  double strokeWidth = 3.0;
  bool isEraser = false;

  @override
  void initState() {
    super.initState();
    notesController.load();
  }

  // ------------------- Pick Color -------------------
  void pickColor() async {
    final Color? pickedColor = await showDialog<Color>(
      context: context,
      builder: (context) {
        Color tempColor = selectedColor;
        return AlertDialog(
          title: const Text('Pick a color'),
          content: SingleChildScrollView(
            child: BlockPicker(
              pickerColor: selectedColor,
              onColorChanged: (c) => tempColor = c,
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, tempColor), child: const Text('OK')),
            TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Cancel')),
          ],
        );
      },
    );
    if (pickedColor != null) {
      setState(() {
        selectedColor = pickedColor;
        isEraser = false;
      });
    }
  }

  // ------------------- Save Canvas -------------------
Future<void> saveCanvas() async {
  try {
    RenderRepaintBoundary boundary =
        _canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

    // Use a lower pixel ratio to avoid OOM
    ui.Image image = await boundary.toImage(pixelRatio: 1.0);

    // Get bytes safely
    ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);

    // Get file and write
    final dir = await getApplicationDocumentsDirectory();
    final filePath =
        '${dir.path}/whiteboard_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(filePath);
    await file.writeAsBytes(data!.buffer.asUint8List());


    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved to $filePath')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error saving canvas: $e')),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Whiteboard'),
        actions: [
          IconButton(icon: const Icon(Icons.color_lens), onPressed: pickColor),
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: () {
              setState(() => drawingController.undo());
            },
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: () {
              setState(() => drawingController.redo());
            },
          ),
          IconButton(
            icon: Icon(isEraser ? Icons.create : Icons.cleaning_services),
            onPressed: () {
              setState(() => isEraser = !isEraser);
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: saveCanvas,
          ),
        ],
      ),
      drawer: NotesPanel(controller: notesController),
      body: GestureDetector(
        onPanStart: (details) {
          drawingController.start(details.localPosition, isEraser ? Colors.white : selectedColor, strokeWidth);
          setState(() {});
        },
        onPanUpdate: (details) {
          drawingController.update(details.localPosition, isEraser ? Colors.white : selectedColor, strokeWidth);
          setState(() {});
        },
        onPanEnd: (details) {
          drawingController.end();
          setState(() {});
        },
        child: RepaintBoundary(
          key: _canvasKey,
          child: CustomPaint(
            size: MediaQuery.of(context).size,
            painter: DrawingPainter(drawingController),
          ),
        ),
      ),
    );
  }
}

// ---------------------- Drawing Controller ----------------------
class Stroke {
  List<Offset> points;
  Color color;
  double strokeWidth;
  Stroke(this.points, this.color, this.strokeWidth);
}

class DrawingController {
  final List<Stroke> _strokes = [];
  final List<Stroke> _redoStack = [];

  Stroke? _current;

  void start(Offset p, Color color, double strokeWidth) {
    _current = Stroke([p], color, strokeWidth);
    _strokes.add(_current!);
  }

  void update(Offset p, Color color, double strokeWidth) {
    _current?.points.add(p);
  }

  void end() {
    _current = null;
    _redoStack.clear(); // clear redo stack after new stroke
  }

  void undo() {
    if (_strokes.isNotEmpty) {
      _redoStack.add(_strokes.removeLast());
    }
  }

  void redo() {
    if (_redoStack.isNotEmpty) {
      _strokes.add(_redoStack.removeLast());
    }
  }

  List<Stroke> get strokes => _strokes;
}

class DrawingPainter extends CustomPainter {
  final DrawingController controller;
  DrawingPainter(this.controller);

  @override
  void paint(Canvas canvas, Size size) {
    for (var stroke in controller.strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < stroke.points.length - 1; i++) {
        canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
            }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ---------------------- Folder / Calendar Store ----------------------
class FolderModel {
  String name;
  List<String> notes;
  FolderModel(this.name, [this.notes = const []]);
  Map<String, dynamic> toJson() => {'name': name, 'notes': notes};
  factory FolderModel.fromJson(Map<String, dynamic> json) =>
      FolderModel(json['name'], List<String>.from(json['notes'] ?? []));
}

class FolderStore {
  List<FolderModel> folders = [];
  static const _key = 'folders_store';
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final str = _prefs!.getString(_key);
    if (str != null) {
      final data = jsonDecode(str) as List;
      folders = data.map((e) => FolderModel.fromJson(e)).toList();
    }
  }

  Future<void> save() async {
    _prefs ??= await SharedPreferences.getInstance();
    final str = jsonEncode(folders.map((e) => e.toJson()).toList());
    await _prefs!.setString(_key, str);
  }
}

class CalendarStore {
  Map<String, List<String>> mapEntries = {};
  static const _key = 'calendar_store';
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final str = _prefs!.getString(_key);
    if (str != null) {
      final data = jsonDecode(str) as Map<String, dynamic>;
      mapEntries = data.map((k, v) => MapEntry(k, List<String>.from(v)));
    }
  }

  Future<void> save() async {
    _prefs ??= await SharedPreferences.getInstance();
    final str = jsonEncode(mapEntries);
    await _prefs!.setString(_key, str);
  }
}

// ---------------------- Flutter Color Picker ----------------------
class BlockPicker extends StatefulWidget {
  final Color pickerColor;
  final ValueChanged<Color> onColorChanged;
  const BlockPicker({required this.pickerColor, required this.onColorChanged, super.key});

  @override
  State<BlockPicker> createState() => _BlockPickerState();
}

class _BlockPickerState extends State<BlockPicker> {
  Color selected = Colors.black;
  final colors = [
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.brown,
    Colors.grey,
    Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();
    selected = widget.pickerColor;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: colors.map((c) => GestureDetector(
        onTap: () {
          setState(() { selected = c; });
          widget.onColorChanged(c);
        },
        child: Container(
          margin: const EdgeInsets.all(4),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: c,
            border: Border.all(width: selected==c ? 3 : 1, color: Colors.black),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      )).toList(),
    );
  }
}