import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SubjectRoadmapScreen extends StatefulWidget {
  final String course;
  final String branch;

  const SubjectRoadmapScreen({
    Key? key,
    required this.course,
    required this.branch,
  }) : super(key: key);

  @override
  State<SubjectRoadmapScreen> createState() => _SubjectRoadmapScreenState();
}

class _SubjectRoadmapScreenState extends State<SubjectRoadmapScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<Map<String, dynamic>> _subjectList; // merged list
  List<Map<String, dynamic>> _filtered = [];
  Set<String> _favorites = {};
  Map<String, int> _progress = {}; // subjectName -> 0..100
  bool _loading = true;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // palette for tiles
  final List<Color> _palette = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.pink,
    Colors.teal,
    Colors.cyan,
    Colors.red,
    Colors.indigo,
  ];

  String get _roadmapDocId =>
      '${widget.course}_${widget.branch}'.replaceAll(' ', '_');

  @override
  void initState() {
    super.initState();
    _subjectList =
        _getLocalSubjects()[widget.branch] ??
        [
          {
            'name': 'General Studies',
            'desc': 'Introduction to the fundamentals of this field.',
            'resources': [],
          },
        ];
    _filtered = List<Map<String, dynamic>>.from(_subjectList);
    _searchController.addListener(_onSearchChanged);
    _initData();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    setState(() => _loading = true);
    await _loadLocalPrefs();
    await _mergeFirestoreData();
    setState(() => _loading = false);
  }

  Future<void> _loadLocalPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList(_prefsKeyFavorites()) ?? [];
    final progressMap = prefs.getStringList(_prefsKeyProgress()) ?? [];
    // progressMap saved as ["subjectName::progress"]
    setState(() {
      _favorites = Set<String>.from(favList);
      _progress = {
        for (var entry in progressMap)
          if (entry.contains('::'))
            entry.split('::')[0]: int.tryParse(entry.split('::')[1]) ?? 0,
      };
    });
  }

  Future<void> _saveLocalPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKeyFavorites(), _favorites.toList());
    final progressList = _progress.entries
        .map((e) => '${e.key}::${e.value}')
        .toList();
    await prefs.setStringList(_prefsKeyProgress(), progressList);
  }

  String _prefsKeyFavorites() => 'fav_${_roadmapDocId}';
  String _prefsKeyProgress() => 'prog_${_roadmapDocId}';

  Future<void> _mergeFirestoreData() async {
    try {
      final collectionRef = _firestore
          .collection('roadmaps')
          .doc(_roadmapDocId)
          .collection('subjects');

      final snapshot = await collectionRef.get();

      if (snapshot.docs.isEmpty) {
        _applyLocalToSubjects();
        return;
      }

      // Build a map from subject name -> data from remote
      final Map<String, Map<String, dynamic>> remoteMap = {};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final name = (data['name'] as String?) ?? doc.id;
        remoteMap[name] = {
          'name': name,
          'desc': (data['desc'] as String?) ?? '',
          'resources':
              (data['resources'] as List<dynamic>?)
                  ?.cast<Map<String, dynamic>>() ??
              [],
          'progress': (data['progress'] is num)
              ? (data['progress'] as num).toInt()
              : null,
          'isFav': (data['isFav'] is bool) ? data['isFav'] as bool : null,
          'updatedAt': data['updatedAt'],
        };
      }

      // Merge remote data into local _subjectList (prefer remote fields)
      final List<Map<String, dynamic>> merged = [];
      for (var local in _subjectList) {
        final name = local['name'] as String;
        if (remoteMap.containsKey(name)) {
          final remote = remoteMap[name]!;
          merged.add({
            'name': name,
            'desc': remote['desc'] ?? local['desc'] ?? '',
            'resources': remote['resources'] ?? local['resources'] ?? [],
            'progress': remote['progress'] ?? _progress[name] ?? 0,
            'isFav': remote['isFav'] ?? _favorites.contains(name),
          });
          remoteMap.remove(name);
        } else {
          merged.add({
            'name': name,
            'desc': local['desc'] ?? '',
            'resources': local['resources'] ?? [],
            'progress': _progress[name] ?? 0,
            'isFav': _favorites.contains(name),
          });
        }
      }

      // Any remaining remote-only subjects
      for (var remote in remoteMap.values) {
        merged.add({
          'name': remote['name'],
          'desc': remote['desc'] ?? '',
          'resources': remote['resources'] ?? [],
          'progress': remote['progress'] ?? 0,
          'isFav': remote['isFav'] ?? false,
        });
      }

      // Update favorites & progress maps
      for (var s in merged) {
        final name = s['name'] as String;
        if (s['isFav'] == true) _favorites.add(name);
        if (s['progress'] != null) {
          _progress[name] = (s['progress'] as int?) ?? (_progress[name] ?? 0);
        }
      }

      setState(() {
        _subjectList = merged;
        _filtered = List<Map<String, dynamic>>.from(_subjectList);
      });

      await _saveLocalPrefs();
    } catch (e) {
      debugPrint('Error merging Firestore data: $e');
      _applyLocalToSubjects();
    }
  }

  void _applyLocalToSubjects() {
    final merged = _subjectList.map((local) {
      final name = local['name'] as String;
      return {
        'name': name,
        'desc': local['desc'] ?? '',
        'resources': local['resources'] ?? [],
        'progress': _progress[name] ?? 0,
        'isFav': _favorites.contains(name),
      };
    }).toList();

    setState(() {
      _subjectList = merged;
      _filtered = List<Map<String, dynamic>>.from(_subjectList);
    });
  }

  void _onSearchChanged() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = List.from(_subjectList);
      } else {
        _filtered = _subjectList
            .where(
              (s) =>
                  (s['name'] as String).toLowerCase().contains(q) ||
                  (s['desc'] as String).toLowerCase().contains(q),
            )
            .toList();
      }
    });
  }

  Future<void> _toggleFavorite(String name) async {
    setState(() {
      if (_favorites.contains(name)) {
        _favorites.remove(name);
      } else {
        _favorites.add(name);
      }
    });

    setState(() {
      final idx = _subjectList.indexWhere((s) => s['name'] == name);
      if (idx != -1) _subjectList[idx]['isFav'] = _favorites.contains(name);
      _filtered = List.from(_subjectList);
    });

    await _saveLocalPrefs();

    try {
      final docRef = _firestore
          .collection('roadmaps')
          .doc(_roadmapDocId)
          .collection('subjects')
          .doc(_slug(name));
      await docRef.set({
        'name': name,
        'isFav': _favorites.contains(name),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to sync favorite to Firestore: $e');
    }
  }

  Future<void> _updateProgress(String name, int value) async {
    setState(() {
      _progress[name] = value;
      final idx = _subjectList.indexWhere((s) => s['name'] == name);
      if (idx != -1) _subjectList[idx]['progress'] = value;
      _filtered = List.from(_subjectList);
    });

    await _saveLocalPrefs();

    try {
      final docRef = _firestore
          .collection('roadmaps')
          .doc(_roadmapDocId)
          .collection('subjects')
          .doc(_slug(name));
      await docRef.set({
        'name': name,
        'progress': value,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to sync progress to Firestore: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _fetchResources(
    String name,
    List localResources,
  ) async {
    try {
      final docRef = _firestore
          .collection('roadmaps')
          .doc(_roadmapDocId)
          .collection('subjects')
          .doc(_slug(name));
      final doc = await docRef.get();
      if (doc.exists) {
        final data = doc.data();
        final resources =
            (data?['resources'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            [];
        return resources;
      }
    } catch (e) {
      debugPrint('Failed to fetch resources from Firestore: $e');
    }
    return localResources.cast<Map<String, dynamic>>();
  }

  String _slug(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), '_');

  // ==========================================================
  //  LOCAL SUBJECTS PER BRANCH (MAIN ROADMAP CONTENT)
  // ==========================================================
  Map<String, List<Map<String, dynamic>>> _getLocalSubjects() {
    return {
      // ---------- B.Tech / B.E – Computer Science ----------
      'Computer Science': [
        {
          'name': 'Programming Fundamentals',
          'desc':
              'Learn C, Python, and object-oriented programming concepts like variables, loops, functions, and classes.',
          'resources': [
            {
              'type': 'link',
              'title': 'Intro to Python (Official Docs)',
              'url': 'https://docs.python.org/3/tutorial/',
            },
          ],
        },
        {
          'name': 'Data Structures',
          'desc':
              'Master arrays, linked lists, stacks, queues, hash tables, trees, heaps, and graphs.',
          'resources': [
            {
              'type': 'link',
              'title': 'GeeksforGeeks – Data Structures',
              'url': 'https://www.geeksforgeeks.org/data-structures/',
            },
          ],
        },
        {
          'name': 'Algorithms',
          'desc':
              'Study searching, sorting, recursion, greedy, divide & conquer, dynamic programming, and graph algorithms.',
          'resources': [],
        },
        {
          'name': 'Database Management Systems',
          'desc':
              'Understand SQL, ER diagrams, normalization, indexing, transactions, and ACID properties.',
          'resources': [],
        },
        {
          'name': 'Operating Systems',
          'desc':
              'Processes, threads, scheduling, synchronization, memory management, file systems, and deadlocks.',
          'resources': [],
        },
        {
          'name': 'Computer Networks',
          'desc':
              'Network layers, TCP/IP, routing, switching, HTTP/HTTPS, DNS, and basic network security.',
          'resources': [],
        },
        {
          'name': 'Software Engineering',
          'desc':
              'Software development life cycle, Agile methods, requirements, design patterns, and testing.',
          'resources': [],
        },
        {
          'name': 'Web Technologies',
          'desc':
              'HTML, CSS, JavaScript, frontend frameworks and basic backend (REST APIs, JSON, HTTP).',
          'resources': [],
        },
        {
          'name': 'Object-Oriented Design',
          'desc':
              'Classes, objects, inheritance, polymorphism, SOLID principles, and UML diagrams.',
          'resources': [],
        },
        {
          'name': 'Mobile App Development',
          'desc':
              'Flutter / Android basics: widgets, navigation, state management, APIs, and deployment.',
          'resources': [],
        },
        {
          'name': 'Machine Learning',
          'desc':
              'Supervised / unsupervised learning, regression, classification, model evaluation.',
          'resources': [],
        },
        {
          'name': 'Artificial Intelligence',
          'desc':
              'Search algorithms, knowledge representation, reasoning, and basic planning techniques.',
          'resources': [],
        },
        {
          'name': 'Cloud Computing',
          'desc':
              'Virtualization, IaaS / PaaS / SaaS, basics of AWS / Azure / GCP, containers & microservices.',
          'resources': [],
        },
        {
          'name': 'Cybersecurity Basics',
          'desc':
              'Cryptography, authentication, common attacks, secure coding best practices.',
          'resources': [],
        },
        {
          'name': 'Project / Internship',
          'desc':
              'Build 1–2 real projects (web / mobile / ML) and host code on GitHub for your portfolio.',
          'resources': [],
        },
      ],

      // ---------- Information Technology ----------
      'Information Technology': [
        {
          'name': 'Programming Fundamentals',
          'desc': 'C / Python basics and OOP needed for IT applications.',
          'resources': [],
        },
        {
          'name': 'Web Technologies',
          'desc':
              'Frontend + backend basics, databases and simple full-stack apps.',
          'resources': [],
        },
        {
          'name': 'Database Management Systems',
          'desc': 'SQL, queries, joins, normalization and transactions.',
          'resources': [],
        },
        {
          'name': 'Computer Networks',
          'desc': 'LAN/WAN, TCP/IP, routing, HTTP, DNS, firewalls.',
          'resources': [],
        },
        {
          'name': 'Operating Systems Basics',
          'desc':
              'Processes, scheduling and memory management at overview level.',
          'resources': [],
        },
        {
          'name': 'Software Engineering & DevOps',
          'desc':
              'Version control, CI/CD, requirement analysis, testing and deployment.',
          'resources': [],
        },
        {
          'name': 'Cloud & Virtualization',
          'desc':
              'Using cloud services for apps, storage, compute and networking.',
          'resources': [],
        },
        {
          'name': 'IT Service Management & Security',
          'desc':
              'ITIL basics, helpdesk, backup, access control and monitoring.',
          'resources': [],
        },
      ],

      // ---------- AI & ML ----------
      'AI & ML': [
        {
          'name': 'Mathematics for ML',
          'desc':
              'Linear algebra, calculus and probability required for machine learning.',
          'resources': [],
        },
        {
          'name': 'Python for Data Science',
          'desc': 'NumPy, Pandas, Matplotlib / Seaborn, data cleaning and EDA.',
          'resources': [],
        },
        {
          'name': 'Machine Learning Foundations',
          'desc':
              'Regression, classification, SVM, decision trees, ensemble methods.',
          'resources': [],
        },
        {
          'name': 'Deep Learning',
          'desc':
              'Neural networks, CNNs, RNNs, optimization and regularization.',
          'resources': [],
        },
        {
          'name': 'Natural Language Processing',
          'desc':
              'Text preprocessing, embeddings, RNNs, transformers and basic chatbots.',
          'resources': [],
        },
        {
          'name': 'Computer Vision',
          'desc':
              'Image classification, object detection and basic OpenCV operations.',
          'resources': [],
        },
        {
          'name': 'MLOps & Deployment',
          'desc': 'Saving models, APIs, Docker, deploying ML models to cloud.',
          'resources': [],
        },
        {
          'name': 'AI Ethics & Responsible AI',
          'desc':
              'Fairness, bias, privacy, transparency and safety of AI systems.',
          'resources': [],
        },
      ],

      // ---------- Data Science ----------
      'Data Science': [
        {
          'name': 'Statistics & Probability',
          'desc':
              'Descriptive stats, hypothesis testing, distributions and confidence intervals.',
          'resources': [],
        },
        {
          'name': 'Data Wrangling with Python',
          'desc': 'Cleaning, handling missing data, feature engineering.',
          'resources': [],
        },
        {
          'name': 'Exploratory Data Analysis',
          'desc':
              'Visualizations, trends, correlations and feature importance.',
          'resources': [],
        },
        {
          'name': 'Machine Learning for DS',
          'desc':
              'Regression, classification, clustering and model evaluation.',
          'resources': [],
        },
        {
          'name': 'SQL & Data Warehousing',
          'desc': 'Queries, joins, OLAP, star/snowflake schemas.',
          'resources': [],
        },
        {
          'name': 'Big Data Basics',
          'desc': 'Concepts of Hadoop, Spark, distributed processing.',
          'resources': [],
        },
        {
          'name': 'Dashboards & BI Tools',
          'desc': 'Power BI / Tableau basics and storytelling with data.',
          'resources': [],
        },
        {
          'name': 'End-to-end DS Project',
          'desc':
              'Take a real dataset, build a model and present business insights.',
          'resources': [],
        },
      ],

      // ---------- Electronics / ECE ----------
      'Electronics': [
        {
          'name': 'Basic Electronics',
          'desc':
              'Diodes, transistors, rectifiers and basic amplifier circuits.',
          'resources': [],
        },
        {
          'name': 'Digital Electronics',
          'desc':
              'Number systems, logic gates, flip-flops, counters and registers.',
          'resources': [],
        },
        {
          'name': 'Signals & Systems',
          'desc':
              'Time/frequency domain analysis, LTI systems and convolution.',
          'resources': [],
        },
        {
          'name': 'Analog Circuit Design',
          'desc': 'Op-amps, filters, oscillators and power amplifiers.',
          'resources': [],
        },
        {
          'name': 'Microprocessors & Microcontrollers',
          'desc':
              '8086 / ARM basics, instruction set, interfacing and embedded C.',
          'resources': [],
        },
        {
          'name': 'Communication Systems',
          'desc':
              'AM/FM, digital modulation, noise and basic wireless communication.',
          'resources': [],
        },
        {
          'name': 'VLSI Design Basics',
          'desc': 'MOSFETs, CMOS logic, layout & fabrication overview.',
          'resources': [],
        },
        {
          'name': 'Embedded Systems Project',
          'desc':
              'Implement small real-time system using microcontroller + sensors.',
          'resources': [],
        },
      ],

      // ---------- Mechanical ----------
      'Mechanical': [
        {
          'name': 'Engineering Mechanics',
          'desc': 'Statics, dynamics, forces, moments and equilibrium.',
          'resources': [],
        },
        {
          'name': 'Strength of Materials',
          'desc': 'Stress, strain, bending, torsion and failure theories.',
          'resources': [],
        },
        {
          'name': 'Thermodynamics',
          'desc': 'Laws of thermodynamics, cycles and energy systems.',
          'resources': [],
        },
        {
          'name': 'Fluid Mechanics',
          'desc': 'Fluid properties, Bernoulli equation and pipe flow.',
          'resources': [],
        },
        {
          'name': 'Machine Design',
          'desc': 'Design of shafts, gears, bearings and joints.',
          'resources': [],
        },
        {
          'name': 'Manufacturing Processes',
          'desc': 'Casting, welding, machining, 3D printing basics.',
          'resources': [],
        },
        {
          'name': 'Heat Transfer',
          'desc': 'Conduction, convection, radiation and heat exchangers.',
          'resources': [],
        },
        {
          'name': 'CAD/CAM & Robotics',
          'desc': 'Solid modelling, CNC basics, introduction to robotics.',
          'resources': [],
        },
      ],

      // ---------- Civil ----------
      'Civil': [
        {
          'name': 'Engineering Drawing & Surveying',
          'desc': 'Basics of drawing, levelling, chain & compass surveying.',
          'resources': [],
        },
        {
          'name': 'Strength of Materials (Civil)',
          'desc': 'Beams, columns, slabs and fundamental structural behaviour.',
          'resources': [],
        },
        {
          'name': 'Concrete Technology',
          'desc': 'Cement, aggregates, mix design and testing of concrete.',
          'resources': [],
        },
        {
          'name': 'Structural Analysis',
          'desc': 'Analysis of beams, frames and trusses.',
          'resources': [],
        },
        {
          'name': 'Geotechnical Engineering',
          'desc': 'Soil properties, foundations and slope stability.',
          'resources': [],
        },
        {
          'name': 'Transportation Engineering',
          'desc': 'Highway planning, pavement design, traffic engineering.',
          'resources': [],
        },
        {
          'name': 'Water Resources & Environmental',
          'desc':
              'Hydrology, irrigation, wastewater treatment and water supply.',
          'resources': [],
        },
        {
          'name': 'Construction Planning & Management',
          'desc': 'Estimation, scheduling and project management basics.',
          'resources': [],
        },
      ],

      // ---------- Fallback ----------
      'General': [
        {
          'name': 'Core Fundamentals',
          'desc':
              'Basics of the field – concepts you must know before advanced topics.',
          'resources': [],
        },
        {
          'name': 'Tools & Software',
          'desc': 'Important tools, IDEs or software used in this area.',
          'resources': [],
        },
        {
          'name': 'Mini Project',
          'desc': 'A small hands-on project to apply what you learned.',
          'resources': [],
        },
      ],
    };
  }

  List<Map<String, dynamic>> _suggestedNext() {
    final list = List<Map<String, dynamic>>.from(_subjectList);
    list.sort((a, b) {
      final fa = (_favorites.contains(a['name'])) ? 0 : 1;
      final fb = (_favorites.contains(b['name'])) ? 0 : 1;
      return fa - fb;
    });
    return list.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final suggested = _suggestedNext();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.course,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.branch,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSearchCard(),
                    const SizedBox(height: 12),
                    _buildSuggestedCard(suggested),
                    const SizedBox(height: 12),
                    const Text(
                      'Subjects',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final subject = _filtered[index];
                final base = _palette[index % _palette.length];
                final next = _palette[(index + 1) % _palette.length];
                final name = subject['name'] as String;
                final progressVal = (subject['progress'] is int)
                    ? subject['progress'] as int
                    : (_progress[name] ?? 0);
                final isFav = _favorites.contains(name);

                final double progressFraction =
                    ((progressVal).clamp(0, 100) as num).toDouble() / 100.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        final resources = await _fetchResources(
                          name,
                          subject['resources'] ?? [],
                        );
                        _showSubjectDetail(subject, resources);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              base.withOpacity(0.95),
                              next.withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 6),
                          ],
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.book, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    subject['desc'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: LinearProgressIndicator(
                                          value: progressFraction,
                                          backgroundColor: Colors.white24,
                                          color: Colors.white,
                                          minHeight: 6,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '$progressVal%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isFav ? Icons.bookmark : Icons.bookmark_border,
                                color: isFav
                                    ? Colors.yellowAccent
                                    : Colors.white,
                              ),
                              onPressed: () => _toggleFavorite(name),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: _filtered.length),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 160,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Roadmap', style: TextStyle(fontSize: 16)),
            IconButton(
              icon: const Icon(Icons.help_outline, color: Colors.white),
              onPressed: _showHelpDialog,
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.lightBlue.shade300, Colors.indigo.shade700],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.only(left: 16.0, top: 40.0, right: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subject Roadmap',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'A curated learning path for your selected course & branch.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Icon(Icons.search, color: Colors.black54),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search subjects, keywords...',
                  border: InputBorder.none,
                ),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.black54),
                onPressed: () {
                  _searchController.clear();
                  FocusScope.of(context).unfocus();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestedCard(List<Map<String, dynamic>> suggested) {
    if (suggested.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Suggested next (based on roadmap & favorites)',
          style: TextStyle(fontSize: 14, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: suggested.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final s = suggested[index];
              final color = _palette[Random().nextInt(_palette.length)];
              return GestureDetector(
                onTap: () async {
                  final resources = await _fetchResources(
                    s['name'],
                    s['resources'] ?? [],
                  );
                  _showSubjectDetail(s, resources);
                },
                child: Container(
                  width: 260,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.95), color.withOpacity(0.6)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 6),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s['name'] ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            s['desc'] ?? '',
                            style: const TextStyle(color: Colors.white70),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showSubjectDetail(
    Map<String, dynamic> subject,
    List<Map<String, dynamic>> resources,
  ) async {
    final name = subject['name'] as String;
    final desc = subject['desc'] as String;
    final currentProgress =
        _progress[name] ??
        (subject['progress'] is int ? subject['progress'] as int : 0);
    final isFav = _favorites.contains(name);

    int tempProgress = currentProgress;
    bool tempFav = isFav;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Wrap(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            tempFav ? Icons.bookmark : Icons.bookmark_border,
                            color: tempFav
                                ? Colors.yellowAccent
                                : Colors.black54,
                          ),
                          onPressed: () {
                            setModalState(() {
                              tempFav = !tempFav;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      desc,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Resources',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (resources.isEmpty)
                      const Text(
                        'No external resources found for this subject.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ...resources.map((r) {
                      final title = r['title'] ?? (r['url'] ?? 'Open link');
                      final url = r['url'] ?? '';
                      final type = r['type'] ?? 'link';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          type == 'video' ? Icons.ondemand_video : Icons.link,
                        ),
                        title: Text(title),
                        subtitle: Text(
                          url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: url.isNotEmpty
                            ? () async {
                                final uri = Uri.tryParse(url);
                                if (uri != null && await canLaunchUrl(uri)) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Unable to open link'),
                                    ),
                                  );
                                }
                              }
                            : null,
                      );
                    }).toList(),
                    const SizedBox(height: 8),
                    const Text(
                      'Progress',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: tempProgress.toDouble(),
                            min: 0,
                            max: 100,
                            divisions: 100,
                            label: '$tempProgress%',
                            onChanged: (v) =>
                                setModalState(() => tempProgress = v.toInt()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('$tempProgress%'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text('Save'),
                          onPressed: () async {
                            Navigator.pop(context);
                            if (tempFav != isFav) {
                              await _toggleFavorite(name);
                            }
                            if (tempProgress != currentProgress) {
                              await _updateProgress(name, tempProgress);
                            }
                          },
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.close),
                          label: const Text('Cancel'),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Roadmap Help'),
        content: const Text(
          'Tap a subject to open details, save progress and mark favorites. '
          'Your data is saved locally and synced with Firestore when possible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
