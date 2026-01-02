// lib/screens/branch_selection_screen.dart
import 'package:flutter/material.dart';

class BranchSelectionScreen extends StatelessWidget {
  final String level;
  final String course;
  const BranchSelectionScreen({
    Key? key,
    required this.level,
    required this.course,
  }) : super(key: key);

  List<String> getBranches() {
    if (course == 'B.Tech') {
      return [
        'Computer Science',
        'Information Technology',
        'Electronics',
        'Electrical',
        'Mechanical',
        'Civil',
        'AI & ML',
        'Data Science',
        'Biotechnology',
        'Aerospace',
        'Chemical',
        'Mechatronics',
        'Robotics',
        'Automobile',
        'Mining',
        'Petroleum',
        'Environmental',
        'Industrial',
        'Marine',
        'Instrumentation',
        'Metallurgical',
      ];
    } else if (course == 'B.Sc') {
      return [
        'Physics',
        'Chemistry',
        'Maths',
        'Biology',
        'Computer Science',
        'Statistics',
        'Zoology',
      ];
    } else {
      return ['General', 'Advanced', 'Applied', 'Research Focused'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final branches = getBranches();
    return Scaffold(
      appBar: AppBar(title: Text('$course Branches')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orangeAccent, Colors.pinkAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: branches.length,
          itemBuilder: (context, index) {
            final branch = branches[index];
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/subjectRoadmap',
                  arguments: {'branch': branch},
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    branch,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

