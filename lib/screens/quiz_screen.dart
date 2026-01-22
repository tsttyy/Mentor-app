// lib/screens/quiz_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  final String roadmapId; // e.g. B.Tech_CS
  final String subjectName;

  const QuizScreen({
    Key? key,
    required this.roadmapId,
    required this.subjectName,
  }) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _firestore = FirebaseFirestore.instance;
  bool _loading = true;
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _loading = true);
    try {
      final snap = await _firestore
          .collection('roadmaps')
          .doc(widget.roadmapId)
          .collection('subjects')
          .doc(_slug(widget.subjectName))
          .collection('quizzes')
          .get();

      if (snap.docs.isNotEmpty) {
        _questions = snap.docs.map((d) {
          final data = d.data();
          return {
            'question': data['question'] ?? '',
            'options': List<String>.from(data['options'] ?? []),
            'answerIndex': data['answerIndex'] ?? 0,
          };
        }).toList();
      } else {
        // fallback local sample
        _questions = _localSampleQuestions();
      }
    } catch (e) {
      debugPrint('Error loading quiz: $e');
      _questions = _localSampleQuestions();
    }
    setState(() => _loading = false);
  }

  List<Map<String, dynamic>> _localSampleQuestions() {
    return [
      {
        'question': 'Which data structure works in FIFO order?',
        'options': ['Stack', 'Queue', 'Tree', 'Graph'],
        'answerIndex': 1,
      },
      {
        'question': 'Which sorting has average O(n log n) time?',
        'options': ['Bubble Sort', 'Selection Sort', 'Merge Sort', 'Insertion'],
        'answerIndex': 2,
      },
    ];
  }

  String _slug(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), '_');

  void _next() {
    if (_selectedIndex == null) return;

    final correctIndex = _questions[_currentIndex]['answerIndex'] as int;
    if (_selectedIndex == correctIndex) _score++;

    if (_currentIndex == _questions.length - 1) {
      setState(() {
        _finished = true;
      });
    } else {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_finished) {
      final percent = (_score / _questions.length * 100).round();
      return Scaffold(
        appBar: AppBar(title: Text('${widget.subjectName} Quiz Result')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Score: $_score / ${_questions.length}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text('You scored $percent%.'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, percent),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      );
    }

    final q = _questions[_currentIndex];
    final options = List<String>.from(q['options'] ?? []);

    return Scaffold(
      appBar: AppBar(title: Text('${widget.subjectName} Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(q['question'] ?? '', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            ...List.generate(options.length, (index) {
              final text = options[index];
              final selected = _selectedIndex == index;
              return Card(
                color: selected ? Colors.deepPurple.shade100 : null,
                child: ListTile(
                  title: Text(text),
                  onTap: () {
                    setState(() => _selectedIndex = index);
                  },
                ),
              );
            }),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedIndex == null ? null : _next,
                child: Text(
                  _currentIndex == _questions.length - 1 ? 'Finish' : 'Next',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
