import 'package:flutter/material.dart';

import '../controllers/global_settings.dart';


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
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Font set to $f")));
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
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Font size set to ${s.toInt()}")));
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
