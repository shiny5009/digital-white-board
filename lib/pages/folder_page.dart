import 'package:flutter/material.dart';

class FolderPage extends StatelessWidget {
  const FolderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      body: const Center(
        child: Text('Folders page coming soon', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
