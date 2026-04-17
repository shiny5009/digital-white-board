import 'package:flutter/material.dart';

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
    _redoStack.clear();
  }

  void undo() {
    if (_strokes.isNotEmpty) _redoStack.add(_strokes.removeLast());
  }

  void redo() {
    if (_redoStack.isNotEmpty) _strokes.add(_redoStack.removeLast());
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
