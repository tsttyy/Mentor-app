import 'package:flutter/material.dart';

class SubjectRoadmapScreen extends StatelessWidget {
  final String branch;
  const SubjectRoadmapScreen({Key? key, required this.branch})
    : super(key: key);

  Map<String, List<Map<String, String>>> getSubjects() {
    return {
      'Computer Science': [
        {
          'name': 'Programming Fundamentals',
          'desc': 'Learn C, Python, and object-oriented programming concepts.',
        },
        {
          'name': 'Data Structures',
          'desc': 'Master arrays, linked lists, stacks, queues, and trees.',
        },
        {
          'name': 'Algorithms',
          'desc':
              'Study searching, sorting, dynamic programming, and graph algorithms.',
        },
        {
          'name': 'Database Management Systems',
          'desc': 'Understand SQL, ER diagrams, and normalization.',
        },
        {
          'name': 'Operating Systems',
          'desc': 'Learn process management, memory, and file systems.',
        },
        {
          'name': 'Computer Networks',
          'desc': 'Understand TCP/IP, routing, and network layers.',
        },
        {
          'name': 'Software Engineering',
          'desc': 'Software development lifecycle, Agile, and UML.',
        },
        {
          'name': 'Web Technologies',
          'desc': 'HTML, CSS, JavaScript, and backend basics.',
        },
        {
          'name': 'Machine Learning',
          'desc': 'Regression, classification, and neural networks.',
        },
        {
          'name': 'Artificial Intelligence',
          'desc': 'Search algorithms, expert systems, and reasoning.',
        },
        {
          'name': 'Cybersecurity',
          'desc': 'Encryption, ethical hacking, and network security.',
        },
        {
          'name': 'Cloud Computing',
          'desc': 'AWS, Azure, virtualization, and cloud architectures.',
        },
        {
          'name': 'Mobile App Development',
          'desc': 'Flutter and Android app development principles.',
        },
        {
          'name': 'Compiler Design',
          'desc': 'Lexical analysis, syntax parsing, and code generation.',
        },
        {
          'name': 'Blockchain Fundamentals',
          'desc': 'Understand decentralized systems and smart contracts.',
        },
      ],
      'Electronics': [
        {
          'name': 'Digital Electronics',
          'desc': 'Logic gates, flip-flops, and combinational circuits.',
        },
        {
          'name': 'Analog Circuits',
          'desc': 'Operational amplifiers, diodes, and transistors.',
        },
        {
          'name': 'Microprocessors',
          'desc': 'Architecture and assembly language programming.',
        },
        {
          'name': 'Signal Processing',
          'desc': 'Fourier transform, filters, and modulation.',
        },
        {
          'name': 'Embedded Systems',
          'desc': 'Microcontrollers and real-time systems.',
        },
        {
          'name': 'Control Systems',
          'desc': 'Feedback, PID controllers, and system modeling.',
        },
        {
          'name': 'VLSI Design',
          'desc': 'MOSFETs, fabrication, and circuit layout.',
        },
        {
          'name': 'Communication Systems',
          'desc': 'AM, FM, digital modulation, and antennas.',
        },
        {
          'name': 'IoT',
          'desc': 'Smart devices, sensors, and connectivity protocols.',
        },
      ],
      'Mechanical': [
        {
          'name': 'Engineering Mechanics',
          'desc': 'Forces, moments, and equilibrium principles.',
        },
        {
          'name': 'Thermodynamics',
          'desc': 'Energy systems, heat transfer, and efficiency.',
        },
        {
          'name': 'Fluid Mechanics',
          'desc': 'Fluid flow, pressure, and Bernoulli’s theorem.',
        },
        {
          'name': 'Machine Design',
          'desc': 'Designing gears, shafts, and bearings.',
        },
        {
          'name': 'Manufacturing Processes',
          'desc': 'Casting, welding, machining, and 3D printing.',
        },
        {
          'name': 'Heat Transfer',
          'desc': 'Conduction, convection, and radiation concepts.',
        },
        {
          'name': 'Robotics',
          'desc': 'Automation, kinematics, and industrial robots.',
        },
        {
          'name': 'CAD/CAM',
          'desc': 'Computer-aided design and manufacturing systems.',
        },
        {
          'name': 'Automobile Engineering',
          'desc': 'Vehicle dynamics, engines, and braking systems.',
        },
      ],
      'Civil': [
        {
          'name': 'Surveying',
          'desc': 'Measurement of land, levels, and topography.',
        },
        {
          'name': 'Structural Analysis',
          'desc': 'Study of beams, frames, and trusses.',
        },
        {
          'name': 'Concrete Technology',
          'desc': 'Cement properties, mix design, and strength tests.',
        },
        {
          'name': 'Transportation Engineering',
          'desc': 'Road, railway, and airport design.',
        },
        {
          'name': 'Water Resources',
          'desc': 'Hydrology, dams, and irrigation systems.',
        },
        {
          'name': 'Soil Mechanics',
          'desc': 'Soil properties, foundations, and earth pressure.',
        },
        {
          'name': 'Environmental Engineering',
          'desc': 'Wastewater treatment and pollution control.',
        },
        {
          'name': 'Construction Management',
          'desc': 'Project planning and scheduling.',
        },
        {
          'name': 'Geotechnical Engineering',
          'desc': 'Subsurface analysis and slope stability.',
        },
      ],
      'AI & ML': [
        {
          'name': 'Linear Algebra',
          'desc': 'Matrices, vectors, and eigenvalues for ML algorithms.',
        },
        {
          'name': 'Statistics',
          'desc': 'Probability, hypothesis testing, and regression.',
        },
        {
          'name': 'Machine Learning',
          'desc': 'Supervised and unsupervised algorithms.',
        },
        {
          'name': 'Deep Learning',
          'desc': 'Neural networks, CNNs, RNNs, and transformers.',
        },
        {
          'name': 'NLP',
          'desc': 'Text preprocessing, embeddings, and transformers.',
        },
        {
          'name': 'Computer Vision',
          'desc': 'Image recognition and object detection.',
        },
        {
          'name': 'Reinforcement Learning',
          'desc': 'Reward-based systems and Q-learning.',
        },
        {
          'name': 'Data Science',
          'desc': 'Data cleaning, visualization, and model deployment.',
        },
        {
          'name': 'AI Ethics',
          'desc': 'Responsible AI, bias, and privacy concerns.',
        },
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final subjectList =
        getSubjects()[branch] ??
        [
          {
            'name': 'General Studies',
            'desc': 'Introduction to the fundamentals of this field.',
          },
        ];

    return Scaffold(
      appBar: AppBar(title: Text('$branch Subjects')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purpleAccent, Colors.deepPurple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: subjectList.length,
          itemBuilder: (context, index) {
            final subject = subjectList[index];
            final colors = [
              Colors.blue,
              Colors.green,
              Colors.orange,
              Colors.pink,
              Colors.teal,
              Colors.cyan,
              Colors.red,
              Colors.indigo,
            ];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors[index % colors.length].withOpacity(0.9),
                    colors[(index + 1) % colors.length].withOpacity(0.6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                title: Text(
                  subject['name']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  subject['desc']!,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
