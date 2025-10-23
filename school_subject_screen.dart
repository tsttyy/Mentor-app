import 'package:flutter/material.dart';

class SchoolSubjectScreen extends StatefulWidget {
  const SchoolSubjectScreen({super.key});

  @override
  State<SchoolSubjectScreen> createState() => _SchoolSubjectScreenState();
}

class _SchoolSubjectScreenState extends State<SchoolSubjectScreen> {
  String? selectedBoard;

  /// Class-wise subjects with units
  Map<String, Map<String, List<Map<String, dynamic>>>> getBoardData() {
    return {
      'CBSE': {
        'Class 10': [
          {
            'name': 'Mathematics',
            'desc':
                'Advanced problem solving with algebra, geometry, and stats.',
            'units': [
              'Unit 1: Real Numbers & Polynomials',
              'Unit 2: Pair of Linear Equations',
              'Unit 3: Quadratic Equations',
              'Unit 4: Statistics & Probability',
              'Unit 5: Trigonometry & Applications',
            ],
          },
          {
            'name': 'Science',
            'desc': 'Physics, Chemistry, and Biology with experiments.',
            'units': [
              'Unit 1: Chemical Reactions & Equations',
              'Unit 2: Light – Reflection & Refraction',
              'Unit 3: Control & Coordination in Plants & Humans',
              'Unit 4: Life Processes',
              'Unit 5: Carbon & Its Compounds',
            ],
          },
          {
            'name': 'English',
            'desc': 'Literature, Grammar, and Writing Skills.',
            'units': [
              'Unit 1: Prose & Poetry (First Flight)',
              'Unit 2: Supplementary Reader (Footprints Without Feet)',
              'Unit 3: Grammar – Clauses, Tenses, Modals',
              'Unit 4: Writing – Letter & Report Writing',
            ],
          },
          {
            'name': 'Social Studies',
            'desc': 'History, Civics, Geography, and Economics.',
            'units': [
              'Unit 1: The Rise of Nationalism in Europe',
              'Unit 2: Forest, Soil & Water Resources',
              'Unit 3: Democratic Politics – Power Sharing',
              'Unit 4: Understanding Economic Development',
            ],
          },
        ],
      },
      'SSC': {
        'Class 10': [
          {
            'name': 'Mathematics',
            'desc': 'Geometry, algebra, and real-life math applications.',
            'units': [
              'Unit 1: Real Numbers',
              'Unit 2: Polynomials',
              'Unit 3: Linear Equations & Graphs',
              'Unit 4: Probability & Statistics',
            ],
          },
          {
            'name': 'Science',
            'desc': 'Conceptual and experimental science learning.',
            'units': [
              'Unit 1: Reflection & Refraction of Light',
              'Unit 2: Chemical Reactions & Equations',
              'Unit 3: Life Processes',
              'Unit 4: Human Eye & Vision',
            ],
          },
          {
            'name': 'English',
            'desc': 'Literature, grammar, and creative expression.',
            'units': [
              'Unit 1: Prose & Poetry',
              'Unit 2: Reading Comprehension',
              'Unit 3: Writing Skills',
              'Unit 4: Grammar Practice',
            ],
          },
          {
            'name': 'Social Studies',
            'desc': 'Indian history, political structure, and geography.',
            'units': [
              'Unit 1: History of Modern India',
              'Unit 2: Indian Geography',
              'Unit 3: Political Science',
              'Unit 4: Economics – Development & Globalization',
            ],
          },
        ],
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final className = args?['branch'] ?? 'Class 10';
    final data = getBoardData();

    return Scaffold(
      appBar: AppBar(
        title: const Text('School Subjects'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: selectedBoard == null
            ? _buildBoardSelector()
            : _buildSubjectList(
                data[selectedBoard]?[className] ?? [],
                className,
              ),
      ),
    );
  }

  /// Step 1: Ask for CBSE / SSC board
  Widget _buildBoardSelector() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Select Your Education Board',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          _boardButton('CBSE', Colors.blue),
          const SizedBox(height: 20),
          _boardButton('SSC', Colors.orange),
        ],
      ),
    );
  }

  Widget _boardButton(String board, Color color) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.school, color: Colors.white),
      label: Text(
        board,
        style: const TextStyle(fontSize: 20, color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(200, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        shadowColor: Colors.black54,
      ),
      onPressed: () => setState(() => selectedBoard = board),
    );
  }

  /// Step 2: Show subjects + units
  Widget _buildSubjectList(List subjects, String className) {
    return ListView.builder(
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        final gradient = [
          Colors.purpleAccent,
          Colors.tealAccent,
          Colors.orangeAccent,
          Colors.blueAccent,
          Colors.greenAccent,
        ][index % 5];

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [gradient.withOpacity(0.9), gradient.withOpacity(0.5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ExpansionTile(
              collapsedIconColor: Colors.white,
              iconColor: Colors.white,
              title: Text(
                subject['name'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                subject['desc'],
                style: const TextStyle(color: Colors.white70),
              ),
              children: [
                const Divider(color: Colors.white70),
                ...subject['units'].map<Widget>(
                  (unit) => ListTile(
                    leading: const Icon(Icons.book, color: Colors.white),
                    title: Text(
                      unit,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
