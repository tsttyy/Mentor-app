// lib/screens/course_selection_screen.dart
import 'package:flutter/material.dart';

class CourseSelectionScreen extends StatelessWidget {
  final String level;
  const CourseSelectionScreen({Key? key, required this.level})
    : super(key: key);

  List<String> getCourses() {
    if (level == 'School') {
      return ['Class 1–5', 'Class 6–8', 'Class 9–10', 'Class 11–12'];
    } else if (level == 'College') {
      return [
        'B.Tech',
        'B.Sc',
        'B.Com',
        'BA',
        'BBA',
        'BCA',
        'MBBS',
        'LLB',
        'Diploma',
      ];
    } else {
      return [
        'Civil Services',
        'Digital Marketing',
        'AI/ML',
        'Data Science',
        'Cybersecurity',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final courses = getCourses();
    return Scaffold(
      appBar: AppBar(title: Text('$level Courses')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.tealAccent, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.white.withOpacity(0.9),
              child: ListTile(
                title: Text(
                  course,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/branch',
                    arguments: {'level': level, 'course': course},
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
