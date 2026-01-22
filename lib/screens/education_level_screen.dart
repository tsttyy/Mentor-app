import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EducationLevelScreen extends StatelessWidget {
  const EducationLevelScreen({super.key});

  // Top-level education categories
  final List<Map<String, dynamic>> _levels = const [
    {'label': 'School', 'icon': '🏫'},
    {'label': 'College', 'icon': '🎓'},
    {'label': 'Professional', 'icon': '💼'},
    {'label': 'Competitive Exams', 'icon': '📚'},
    {'label': 'Computer & IT', 'icon': '💻'},
    {'label': 'Language Learning', 'icon': '🗣️'},
    {'label': 'Skill Development', 'icon': '🧠'},
    {'label': 'Abroad Studies', 'icon': '✈️'},
  ];

  Future<void> _saveLevelToFirestore(String level) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(
            'demoUser',
          ) // TODO: replace with FirebaseAuth.currentUser!.uid later
          .set({
            'selectedLevel': level,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving level: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Select Education Category",
          style: TextStyle(fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A5AE0), Color(0xFFB06BF0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SizedBox(
              width: 360,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _levels.length,
                itemBuilder: (context, index) {
                  final item = _levels[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      height: 62, // smaller compact card
                      child: Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            final level = item['label'] as String;

                            // Save selection to Firestore
                            await _saveLevelToFirestore(level);

                            // School → board/schoolSubjects; others → courseSelection
                            if (level == 'School') {
                              Navigator.pushNamed(
                                context,
                                '/schoolSubjects',
                                arguments: {'level': level},
                              );
                            } else {
                              Navigator.pushNamed(
                                context,
                                '/courseSelection',
                                arguments: {'level': level},
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                Text(
                                  item['icon'] as String,
                                  style: const TextStyle(fontSize: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item['label'] as String,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 20,
                                  color: Colors.black54,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
