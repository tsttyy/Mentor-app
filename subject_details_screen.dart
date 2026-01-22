import 'package:flutter/material.dart';

class SubjectDetailScreen extends StatelessWidget {
  const SubjectDetailScreen({super.key});

  /// Define syllabus units for each subject & class
  Map<String, Map<String, List<String>>> getSyllabus() {
    return {
      'Class 10': {
        'Mathematics': [
          '1. Real Numbers',
          '2. Polynomials',
          '3. Pair of Linear Equations',
          '4. Quadratic Equations',
          '5. Arithmetic Progressions',
          '6. Triangles',
          '7. Coordinate Geometry',
          '8. Trigonometry',
          '9. Statistics and Probability',
          '10. Applications of Trigonometry',
        ],
        'Science': [
          '1. Chemical Reactions and Equations',
          '2. Acids, Bases and Salts',
          '3. Life Processes',
          '4. Control and Coordination',
          '5. Sources of Energy',
          '6. Heredity and Evolution',
          '7. Our Environment',
        ],
        'English': [
          '1. Prose: The Letter / Two Gentlemen of Verona',
          '2. Poetry: The Road Not Taken / Dust of Snow',
          '3. Grammar & Writing Skills',
          '4. Reading Comprehension',
          '5. Novel Analysis',
        ],
        'Social Studies': [
          '1. Nationalism in India',
          '2. The Rise of Globalization',
          '3. Resources and Development',
          '4. Democratic Politics',
          '5. Economic Development',
        ],
        'IT': [
          '1. Python Basics',
          '2. Control Statements',
          '3. Functions and Lists',
          '4. Database Management (SQL)',
          '5. Internet Safety and Cyber Security',
        ],
      },
      'Class 9': {
        'Mathematics': [
          '1. Number Systems',
          '2. Polynomials',
          '3. Coordinate Geometry',
          '4. Linear Equations in Two Variables',
          '5. Triangles',
          '6. Quadrilaterals',
          '7. Statistics',
        ],
        'Science': [
          '1. Matter in Our Surroundings',
          '2. Atoms and Molecules',
          '3. Motion and Force',
          '4. Sound',
          '5. Improvement in Food Resources',
        ],
      },
      'Class 8': {
        'Science': [
          '1. Crop Production and Management',
          '2. Microorganisms: Friend and Foe',
          '3. Metals and Non-Metals',
          '4. Force and Pressure',
          '5. Friction',
          '6. Sound',
        ],
        'Mathematics': [
          '1. Rational Numbers',
          '2. Linear Equations in One Variable',
          '3. Understanding Quadrilaterals',
          '4. Practical Geometry',
          '5. Mensuration',
        ],
      },
      'Class 1': {
        'English': [
          '1. Alphabets and Sounds',
          '2. Small Words and Sentences',
          '3. Picture Reading',
          '4. Rhymes and Stories',
        ],
        'Mathematics': [
          '1. Numbers 1–100',
          '2. Shapes and Patterns',
          '3. Addition and Subtraction',
          '4. Time and Days',
        ],
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final subjectName = args?['subject'] ?? 'Subject';
    final className = args?['class'] ?? 'Class 10';
    final syllabus =
        getSyllabus()[className]?[subjectName] ?? ['Syllabus not available'];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                subjectName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurpleAccent, Colors.indigo],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$className – Detailed Syllabus',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...syllabus.map(
                    (unit) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.book,
                          color: Colors.deepPurple,
                        ),
                        title: Text(unit),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
