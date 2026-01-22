// lib/screens/education_level_screen.dart
import 'package:flutter/material.dart';

class EducationLevelScreen extends StatelessWidget {
  const EducationLevelScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final levels = [
      {'title': '🏫 School', 'value': 'School'},
      {'title': '🎓 College', 'value': 'College'},
      {'title': '💼 Professional', 'value': 'Professional'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Select Education Level')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.purpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                title: Text(
                  level['title']!,
                  style: const TextStyle(fontSize: 20),
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/course',
                    arguments: {'level': level['value']},
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
