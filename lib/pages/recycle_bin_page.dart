import 'package:flutter/material.dart';

class RecycleBinPage extends StatelessWidget {
  const RecycleBinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recycle Bin')),
      body: const Center(
        child: Text('Recycle Bin page coming soon', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
