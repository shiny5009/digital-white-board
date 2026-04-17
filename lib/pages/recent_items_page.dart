import 'package:flutter/material.dart';

class RecentItemsPage extends StatelessWidget {
  const RecentItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recent Items')),
      body: const Center(
        child: Text('Recent Items page coming soon', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
