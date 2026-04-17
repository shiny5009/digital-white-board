import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../controllers/calendar_store.dart';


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
