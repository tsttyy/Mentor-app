// lib/screens/school_class_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SchoolClassScreen extends StatefulWidget {
  // Expects 'board' in arguments or via constructor
  final String board;
  const SchoolClassScreen({Key? key, required this.board}) : super(key: key);

  // If you prefer to create via route where args are passed via ModalRoute,
  // main.dart already handles that if route '/schoolClass' returns this widget.
  @override
  State<SchoolClassScreen> createState() => _SchoolClassScreenState();
}

class _SchoolClassScreenState extends State<SchoolClassScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // List of classes/grades to show (you can change / localize as needed)
  final List<String> _classes = [
    'Pre-Primary (LKG)',
    'Pre-Primary (UKG)',
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
    'Class 11 (Science / Commerce / Arts)',
    'Class 12 (Science / Commerce / Arts)',
  ];

  String? _selected;

  Future<void> _saveSelectionToFirestore({
    required String board,
    required String schoolClass,
  }) async {
    // NOTE: replace 'demoUser' with actual uid when using FirebaseAuth
    try {
      await _firestore.collection('users').doc('demoUser').set({
        'board': board,
        'schoolClass': schoolClass,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to save board/class: $e');
    }
  }

  void _onSelectClass(String schoolClass) async {
    setState(() => _selected = schoolClass);

    // persist selection (fire-and-forget)
    await _saveSelectionToFirestore(
      board: widget.board,
      schoolClass: schoolClass,
    );

    // Navigate to the next screen (school subjects / roadmap)
    // We pass both board and class for downstream screens to generate correct roadmap
    Navigator.pushNamed(
      context,
      '/schoolSubjects',
      arguments: {'board': widget.board, 'class': schoolClass},
    );
  }

  @override
  Widget build(BuildContext context) {
    final board = widget.board;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Class'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9FA8DA), Color(0xFFD1C4E9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 18.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Board: $board',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Choose your class/grade so we can show a tailored roadmap and resources.',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),

              // grid of class cards (small cards)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GridView.builder(
                    itemCount: _classes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // small cards: 2 per row
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 2.4,
                        ),
                    itemBuilder: (context, index) {
                      final cls = _classes[index];
                      final selected = cls == _selected;
                      return GestureDetector(
                        onTap: () => _onSelectClass(cls),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          decoration: BoxDecoration(
                            color: selected ? Colors.deepPurple : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Center(
                            child: Text(
                              cls,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black87,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // optional footer note
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'If your class is not listed, choose the closest match — you can update anytime from Profile → Settings.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
