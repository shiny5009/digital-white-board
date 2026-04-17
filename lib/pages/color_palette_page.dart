import 'package:flutter/material.dart';

class ColorPalettePage extends StatelessWidget {
  const ColorPalettePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Color Palette')),
      body: const Center(
        child: Text('Color Palette page coming soon', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
