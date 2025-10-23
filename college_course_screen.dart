import 'package:flutter/material.dart';

class CollegeCourseScreen extends StatelessWidget {
  const CollegeCourseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Course Type")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _courseOption(context, "Undergraduate (UG)", "/btechBranches"),
          _courseOption(context, "Postgraduate (PG)", "/pgCourses"),
          _courseOption(context, "Diploma", "/diplomaCourses"),
          _courseOption(context, "PhD / Research", "/phdCourses"),
        ],
      ),
    );
  }

  Widget _courseOption(BuildContext context, String title, String route) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(18),
          backgroundColor: Colors.blueAccent,
        ),
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}
