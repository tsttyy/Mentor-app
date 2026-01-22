// lib/screens/career_guidance_screen.dart
import 'package:flutter/material.dart';
import '../services/ai_service.dart';

class CareerGuidanceScreen extends StatefulWidget {
  final String level;
  final String course;
  final String branch;

  const CareerGuidanceScreen({
    Key? key,
    required this.level,
    required this.course,
    required this.branch,
  }) : super(key: key);

  @override
  State<CareerGuidanceScreen> createState() => _CareerGuidanceScreenState();
}

class _CareerGuidanceScreenState extends State<CareerGuidanceScreen> {
  bool _loading = false;
  String? _answer;

  Future<void> _getGuidance() async {
    setState(() {
      _loading = true;
      _answer = null;
    });

    final prompt =
        '''
I am a student at level: ${widget.level}.
Course: ${widget.course}
Branch / specialization: ${widget.branch}

Give me:
1) 3–5 possible career paths.
2) Skills I must learn in next 6–12 months.
3) Online resources or project ideas (no links needed, just names).
Explain simply in bullet points.
''';

    final reply = await AIService.instance.ask(
      prompt: prompt,
      systemPrompt:
          'You are a career counselor helping Indian students choose skills and roles.',
    );

    setState(() {
      _answer = reply;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _getGuidance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Career Guidance')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: _answer == null
                    ? const Text('Unable to load guidance.')
                    : Text(_answer!, style: const TextStyle(fontSize: 16)),
              ),
      ),
    );
  }
}
