import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

import '../controllers/drawing_controller.dart';
import '../controllers/notes_controller.dart';


class WhiteboardPage extends StatefulWidget {
  const WhiteboardPage({super.key});

  @override
  State<WhiteboardPage> createState() => _WhiteboardPageState();
}

class _WhiteboardPageState extends State<WhiteboardPage> {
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

  void pickColor() async {
    final Color? pickedColor = await showDialog<Color>(
      context: context,
      builder: (context) {
        Color tempColor = selectedColor;
        return AlertDialog(
          title: const Text('Pick a color'),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Colors.black, Colors.red, Colors.green, Colors.blue, Colors.yellow,
            ].map((c) => GestureDetector(
              onTap: () => tempColor = c,
              child: Container(
                width: 36,
                height: 36,
                color: c,
              ),
            )).toList(),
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

  Future<void> saveCanvas() async {
    try {
      RenderRepaintBoundary boundary = _canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 1.0);
      ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/whiteboard_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);

      if (data != null) {
        await file.writeAsBytes(data.buffer.asUint8List());
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved to $filePath')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Unable to capture image')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving canvas: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Whiteboard'),
        actions: [
          IconButton(icon: const Icon(Icons.color_lens), onPressed: pickColor),
          IconButton(icon: const Icon(Icons.undo), onPressed: () { setState(() => drawingController.undo()); }),
          IconButton(icon: const Icon(Icons.redo), onPressed: () { setState(() => drawingController.redo()); }),
          IconButton(icon: Icon(isEraser ? Icons.create : Icons.cleaning_services),
              onPressed: () { setState(() => isEraser = !isEraser); }),
          IconButton(icon: const Icon(Icons.save), onPressed: saveCanvas),
        ],
      ),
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
