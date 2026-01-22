// lib/screens/branch_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BranchSelectionScreen extends StatelessWidget {
  final String level;
  final String course;

  const BranchSelectionScreen({
    Key? key,
    required this.level,
    required this.course,
  }) : super(key: key);

  /// Branches / sections based on level + course
  List<String> getBranches() {
    final c = course.toLowerCase();

    // ---------- SCHOOL ----------
    if (level == 'School') {
      // Example: High school level – you can add more mappings
      if (c.contains('class 9') || c.contains('class 10')) {
        return [
          'Class 9–10: Mathematics',
          'Class 9–10: Science (Physics/Chemistry/Biology)',
          'Class 9–10: Social Studies',
          'Class 9–10: English',
          'Class 9–10: Second Language',
        ];
      }

      if (c.contains('class 11') || c.contains('class 12')) {
        return [
          'Class 11–12: PCM (Maths + Physics + Chemistry)',
          'Class 11–12: BiPC (Biology + Physics + Chemistry)',
          'Class 11–12: Commerce',
          'Class 11–12: Arts/Humanities',
        ];
      }

      // Fallback generic school subjects
      return [
        'Mathematics',
        'Science',
        'Social Studies',
        'English & Language Skills',
      ];
    }

    // ---------- COLLEGE: Engineering B.Tech / B.E ----------
    if (c.contains('b.tech') || c.contains('b.e')) {
      return [
        'Computer Science',
        'Information Technology',
        'Electronics & Communication',
        'Electrical Engineering',
        'Mechanical Engineering',
        'Civil Engineering',
        'AI & ML',
        'Data Science',
      ];
    }

    // ---------- COMPETITIVE EXAMS ----------
    // Railway exams
    if (c.contains('railway exams') || c.contains('rrb')) {
      return [
        'Railway: Quantitative Aptitude',
        'Railway: Reasoning & General Intelligence',
        'Railway: General Awareness',
        'Railway: General Science',
        'Railway: Current Affairs',
      ];
    }

    // Bank exams
    if (c.contains('bank exams') || c.contains('ibps') || c.contains('sbi')) {
      return [
        'Bank: Quantitative Aptitude',
        'Bank: Reasoning Ability',
        'Bank: English Language',
        'Bank: General Awareness (Banking)',
        'Bank: Computer Knowledge',
      ];
    }

    // UPSC / Civil Services
    if (c.contains('upsc') || c.contains('civil services')) {
      return [
        'UPSC: NCERT Foundation (6–12)',
        'UPSC: Polity & Constitution',
        'UPSC: History & Culture',
        'UPSC: Geography',
        'UPSC: Economy',
        'UPSC: Environment & Ecology',
        'UPSC: Current Affairs & IR',
        'UPSC: CSAT (Aptitude)',
      ];
    }

    // State Public Service / Groups
    if (c.contains('state public service') || c.contains('groups')) {
      return [
        'State PSC: History & Polity',
        'State PSC: Geography & Economy',
        'State PSC: General Science',
        'State PSC: State-specific Culture & Schemes',
        'State PSC: Aptitude & Reasoning',
      ];
    }

    // ---------- PROFESSIONAL IT / AI / TECH ----------
    // More precise AI/ML matching so "railway" doesn't trigger it
    if (c.contains('ai & ml') ||
        c.contains('artificial intelligence') ||
        c.contains('ai/ml')) {
      return ['AI & ML', 'Deep Learning', 'NLP', 'Computer Vision'];
    }

    if (c.contains('data science')) {
      return [
        'Data Analysis with Python',
        'Statistics & Probability',
        'Machine Learning',
        'Data Visualization & BI Tools',
      ];
    }

    if (c.contains('full-stack') || c.contains('web development')) {
      return [
        'Frontend (HTML/CSS/JS)',
        'React / Angular / Vue',
        'Backend (Node/Express, Django, etc.)',
        'Databases & SQL/NoSQL',
        'DevOps Basics',
      ];
    }

    // ---------- DEFAULT ----------
    return [
      '$course – Fundamentals',
      '$course – Advanced Concepts',
      '$course – Practice & Projects',
    ];
  }

  Future<void> _saveSelectionToFirestore({
    required String level,
    required String course,
    required String branch,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc('demoUser') // TODO: replace with auth uid
          .set({
            'level': level,
            'course': course,
            'branch': branch,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving selection to Firestore: $e');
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
            colors: [Color(0xFF4F8BFF), Color(0xFFFF5BA3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 4 / 3, // smaller cards
          ),
          itemCount: branches.length,
          itemBuilder: (context, index) {
            final branch = branches[index];
            return GestureDetector(
              onTap: () async {
                await _saveSelectionToFirestore(
                  level: level,
                  course: course,
                  branch: branch,
                );

                Navigator.pushNamed(
                  context,
                  '/subjectRoadmap',
                  arguments: {'course': course, 'branch': branch},
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      branch,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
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

// sample default local subjects data
Map<String, List<Map<String, dynamic>>> _getLocalSubjects() {
  return {
    // ================== COLLEGE: B.TECH CSE EXAMPLE ==================
    'Computer Science': [
      {
        'name': 'Programming Fundamentals',
        'desc': 'C / Python basics, variables, loops, functions, OOP.',
        'resources': [
          {
            'type': 'link',
            'title': 'CS50 Programming Basics (YouTube)',
            'url': 'https://www.youtube.com/watch?v=8mAITcNt710',
          },
          {
            'type': 'link',
            'title': 'W3Schools C Tutorial',
            'url': 'https://www.w3schools.com/c/',
          },
        ],
      },
      {
        'name': 'Data Structures',
        'desc':
            'Arrays, linked lists, stacks, queues, trees, graphs – with coding practice.',
        'resources': [
          {
            'type': 'link',
            'title': 'GeeksforGeeks – Data Structures',
            'url': 'https://www.geeksforgeeks.org/data-structures/',
          },
          {
            'type': 'video',
            'title': 'Love Babbar DSA Playlist (Hindi)',
            'url':
                'https://www.youtube.com/playlist?list=PLDzeHZWIZsTryvtXdMr6rPh4IDexB5NIA',
          },
        ],
      },
      {
        'name': 'Algorithms',
        'desc': 'Sorting, searching, recursion, DP, greedy, graph algorithms.',
        'resources': [
          {
            'type': 'link',
            'title': 'CP Algorithms',
            'url': 'https://cp-algorithms.com/',
          },
        ],
      },
    ],

    // ================== RAILWAY EXAMS ==================
    'Railway: Quantitative Aptitude': [
      {
        'name': 'Number System & Simplification',
        'desc': 'Integers, LCM/HCF, BODMAS, fractions, surds, approximation.',
        'resources': [
          {
            'type': 'video',
            'title': 'RRB Maths Number System',
            'url':
                'https://www.youtube.com/results?search_query=rrb+ntpc+number+system',
          },
          {
            'type': 'link',
            'title': 'RRB NTPC Maths Syllabus – Gradeup',
            'url':
                'https://gradeup.co/rrb-ntpc-maths-preparation-study-material',
          },
        ],
      },
      {
        'name': 'Percentages, Profit & Loss, SI/CI',
        'desc':
            'Core arithmetic for scoring in exams – lots of previous year questions.',
        'resources': [
          {
            'type': 'link',
            'title': 'Percentages Basics – Byju’s',
            'url': 'https://byjus.com/quantitative-aptitude/percentage/',
          },
        ],
      },
      {
        'name': 'Time & Work, Time & Distance',
        'desc':
            'Pipes & cisterns, boats & streams, trains – typical RRB questions.',
        'resources': [
          {
            'type': 'video',
            'title': 'RRB Time & Work Playlist',
            'url':
                'https://www.youtube.com/results?search_query=rrb+time+and+work',
          },
        ],
      },
    ],

    'Railway: Reasoning & General Intelligence': [
      {
        'name': 'Seating Arrangement & Puzzles',
        'desc':
            'Linear and circular arrangement, ordering and scheduling puzzles.',
        'resources': [
          {
            'type': 'link',
            'title': 'Reasoning Seating Arrangements',
            'url':
                'https://www.indiabix.com/verbal-reasoning/seating-arrangement/',
          },
        ],
      },
      {
        'name': 'Coding-Decoding, Series, Analogy',
        'desc': 'Letter/number series, analogy, classification questions.',
        'resources': [
          {
            'type': 'video',
            'title': 'RRB Reasoning Coding-Decoding',
            'url':
                'https://www.youtube.com/results?search_query=rrb+coding+decoding',
          },
        ],
      },
    ],

    'Railway: General Awareness': [
      {
        'name': 'Indian Polity & Constitution',
        'desc': 'Important articles, schedules, president, parliament, etc.',
        'resources': [
          {
            'type': 'link',
            'title': 'Laxmikanth Summary (Polity)',
            'url': 'https://www.insightsonindia.com/indian-polity/',
          },
        ],
      },
      {
        'name': 'History & Geography of India',
        'desc':
            'Freedom movement, ancient-medieval-modern history, physical geography.',
        'resources': [
          {
            'type': 'link',
            'title': 'NCERT History PDFs',
            'url': 'https://ncert.nic.in/textbook.php?iess1=0-16',
          },
        ],
      },
    ],

    'Railway: General Science': [
      {
        'name': 'Physics (Class 9–10 level)',
        'desc':
            'Motion, work & energy, light, electricity – NCERT based questions.',
        'resources': [
          {
            'type': 'link',
            'title': 'NCERT Physics 9–10',
            'url': 'https://ncert.nic.in/textbook.php',
          },
        ],
      },
      {
        'name': 'Chemistry & Biology Basics',
        'desc':
            'Acids/bases, metal/non-metal, cell, human body, diseases, nutrition.',
        'resources': [
          {
            'type': 'video',
            'title': 'General Science for RRB',
            'url':
                'https://www.youtube.com/results?search_query=general+science+for+rrb+ntpc',
          },
        ],
      },
    ],

    // ================== SCHOOL EXAMPLE ==================
    'Class 9–10: Mathematics': [
      {
        'name': 'Number Systems & Polynomials',
        'desc': 'Rational/irrational numbers, polynomials, factorisation.',
        'resources': [
          {
            'type': 'link',
            'title': 'NCERT Class 9 Maths',
            'url': 'https://ncert.nic.in/textbook.php?iemh1=0-15',
          },
        ],
      },
      {
        'name': 'Linear Equations, Coordinate Geometry',
        'desc': 'Solving equations, plotting graphs – strong CBSE topic.',
        'resources': [
          {
            'type': 'video',
            'title': 'Maths Class 9/10 Playlist',
            'url':
                'https://www.youtube.com/results?search_query=class+10+maths+chapter+1',
          },
        ],
      },
    ],

    // ---- fallback, used when branch not found above ----
    'General Studies': [
      {
        'name': 'Overview',
        'desc':
            'Basic reading list and starter material for this stream or exam.',
        'resources': [
          {
            'type': 'link',
            'title': 'Wikipedia – Overview of discipline',
            'url': 'https://en.wikipedia.org/',
          },
        ],
      },
    ],
  };
}
