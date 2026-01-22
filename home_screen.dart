import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'branch_selection_screen.dart';
import 'subject_roadmap_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? branch;
  String? course;
  String? level; // ✅ include level info

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final doc = await _firestore.collection("users").doc("demoUser").get();
      if (doc.exists) {
        setState(() {
          branch = doc["branch"];
          course = doc["course"];
          level = doc["level"];
        });
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student Mentor Dashboard")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: branch == null ? _noSelectionUI(context) : _dashboardUI(context),
      ),
    );
  }

  /// When student hasn’t selected branch/course yet
  Widget _noSelectionUI(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "No Branch/Course Selected Yet",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 9),
          ElevatedButton(
            child: const Text("Select Branch"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BranchSelectionScreen(
                    level: "College", // ✅ pass default level
                    course: "Computer Science", // ✅ avoid missing arg
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// When student has selected branch & course
  Widget _dashboardUI(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "📚 Branch: $branch",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "🎓 Course: $course",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Text(
          "🏫 Level: $level",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 20),

        ElevatedButton.icon(
          icon: const Icon(Icons.menu_book),
          label: const Text("View Course Roadmap "),
          onPressed: () {
            if (course != null && branch != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SubjectRoadmapScreen(
                    Course: course!, // use expected named parameter
                    branch: branch!, // ✅ added required param
                  ),
                ),
              );
            }
          },
        ),
        const SizedBox(height: 20),

        ElevatedButton.icon(
          icon: const Icon(Icons.change_circle),
          label: const Text("Change Branch"),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BranchSelectionScreen(
                  level: level ?? "College",
                  course: course ?? "Computer Science", // ✅ added
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
