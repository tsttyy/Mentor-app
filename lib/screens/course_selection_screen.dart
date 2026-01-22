import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CourseSelectionScreen extends StatelessWidget {
  final String level;
  const CourseSelectionScreen({Key? key, required this.level})
    : super(key: key);

  // Save the chosen level+course to Firestore
  Future<void> _saveCourseSelection(String level, String course) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc('demoUser') // TODO: replace with FirebaseAuth.currentUser!.uid
          .set({
            'selectedLevel': level,
            'selectedCourse': course,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving course selection: $e');
    }
  }

  List<String> getCourses() {
    // 1) SCHOOL
    if (level == 'School') {
      return [
        'Pre-Primary (LKG / UKG)',
        'Primary (Class 1 – 5)',
        'Middle School (Class 6 – 8)',
        'High School (Class 9 – 10: SSC / CBSE)',
        'Senior Secondary (Class 11 – 12)',
        'Olympiad / NTSE / RMO Prep',
        'JEE / NEET Foundation (8th – 10th)',
        'Spoken English & Communication (School Level)',
        'Computer Basics & Coding for Kids',
      ];
    }

    // 2) COLLEGE (UG / PG / Diploma)
    if (level == 'College') {
      return [
        'Intermediate (MPC / BiPC / CEC / MEC / HEC / Vocational)',

        // Engineering
        'B.Tech / B.E (Engineering UG)',
        'M.Tech / M.E (Engineering PG)',

        // Science
        'B.Sc (Pure Science)',
        'B.Sc (Life Sciences / Biology)',
        'M.Sc (Science)',

        // Commerce & Management
        'B.Com (General / Computers)',
        'BBA (Business Administration)',
        'MBA (Management)',
        'CA / CMA / CS Foundation',

        // Arts & Humanities
        'BA (Arts & Humanities)',
        'MA (Arts & Humanities)',

        // Computer & IT
        'BCA (Computer Applications)',
        'MCA (Computer Applications)',
        'B.Sc (Computer Science)',
        'PG Diploma in Data Science / AI / ML',

        // Medical & Paramedical
        'MBBS (Medicine)',
        'BDS (Dental)',
        'BAMS / BHMS / AYUSH',
        'B.Pharm / D.Pharm (Pharmacy)',
        'B.Sc Nursing / GNM',
        'Physiotherapy / Paramedical Courses',

        // Law
        'LLB (Law)',
        'BA LLB / BBA LLB (Integrated Law)',

        // Diplomas & Skill
        'Diploma / Polytechnic (Engg / Non-Engg)',
        'ITI / Technical Skill Courses',

        // Specialised UG
        'B.Arch (Architecture)',
        'BHM (Hotel Management / Tourism)',
        'BFA (Fine Arts)',
        'Fashion Designing (B.Des / Diploma)',
        'Film, Media & Journalism',
        'B.Sc (Agriculture / Forestry / Horticulture)',
        'Aviation / Aeronautics / Pilot Training',
        'Teacher Training (B.Ed / D.Ed)',

        // Open & Distance
        'Open / Distance Education (IGNOU / Online UG)',
      ];
    }

    // 3) PROFESSIONAL (Career paths)
    if (level == 'Professional') {
      return [
        'Software Development (Java / .NET / Python)',
        'Full-Stack Web Development',
        'Mobile App Development (Android / Flutter / iOS)',
        'DevOps & Cloud (AWS / Azure / GCP)',
        'Database & Backend Engineering',
        'Artificial Intelligence & Machine Learning',
        'Data Science & Data Analytics',
        'Cybersecurity & Ethical Hacking',
        'Blockchain & Web3',
        'Internet of Things (IoT)',
        'AR / VR & Game Development',
        'Digital Marketing (SEO / SMM / Ads)',
        'Business & Entrepreneurship',
        'Stock Market / Trading / Investment',
        'Product Management / Business Analysis',
        'HR / Operations / Sales Careers',
        'Graphic Design & UI/UX Design',
        'Animation / VFX / Video Editing',
        'Content Creation / YouTube / Social Media',
        'Spoken English & Public Speaking',
        'Personality Development & Interview Skills',
      ];
    }

    // 4) COMPETITIVE EXAMS
    if (level == 'Competitive Exams') {
      return [
        'UPSC Civil Services',
        'State Public Service (Groups)',
        'SSC (CGL / CHSL / CPO etc.)',
        'Railway Exams (RRB NTPC / Group D)',
        'Bank Exams (IBPS / SBI / RBI)',
        'Defence Exams (NDA / CDS / AFCAT)',
        'Police / SI / Constable Exams',
        'Insurance Exams (LIC / NIACL)',
      ];
    }

    // 5) COMPUTER & IT
    if (level == 'Computer & IT') {
      return [
        'Basic Computer Course (MS Office, Internet)',
        'Programming Basics (C / C++ / Java / Python)',
        'Web Development (HTML / CSS / JS)',
        'Full-Stack Development (MERN / MEAN etc.)',
        'Mobile App Development (Flutter / Android / iOS)',
        'Database & SQL',
        'Cloud Computing (AWS / Azure / GCP)',
        'DevOps Fundamentals',
        'Cybersecurity Basics',
        'Data Science & Machine Learning Intro',
      ];
    }

    // 6) LANGUAGE LEARNING
    if (level == 'Language Learning') {
      return [
        'Spoken English (Beginner to Advanced)',
        'IELTS / TOEFL Preparation',
        'GRE / GMAT Verbal',
        'Hindi Communication Skills',
        'Foreign Languages (French / German / Spanish)',
        'Business English & Email Writing',
        'Accent Training & Fluency',
      ];
    }

    // 7) SKILL DEVELOPMENT
    if (level == 'Skill Development') {
      return [
        'Public Speaking & Presentation Skills',
        'Personality Development',
        'Time Management & Productivity',
        'Leadership & Teamwork',
        'Critical Thinking & Problem Solving',
        'Career Planning & Goal Setting',
        'Entrepreneurship Mindset',
      ];
    }

    // 8) ABROAD STUDIES
    if (level == 'Abroad Studies') {
      return [
        'Profile Building for Foreign Universities',
        'GRE Preparation',
        'IELTS / TOEFL Preparation',
        'SOP & LOR Writing Guidance',
        'Country-wise Guidance (USA / Canada / UK / Europe / Australia)',
        'Scholarship & Funding Guidance',
        'Visa & Application Process Overview',
      ];
    }

    // Default fallback (if some other level)
    return [
      'General Foundation Course',
      'Career Guidance Session',
      'Skill Discovery Program',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final courses = getCourses();

    return Scaffold(
      appBar: AppBar(title: Text('$level Paths')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.tealAccent, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            return SizedBox(
              height: 64,
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                margin: const EdgeInsets.symmetric(vertical: 6),
                color: Colors.white.withOpacity(0.92),
                child: ListTile(
                  dense: true,
                  title: Text(
                    course,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () async {
                    // Save selection -> Firestore
                    await _saveCourseSelection(level, course);

                    // Go to BranchSelectionScreen
                    Navigator.pushNamed(
                      context,
                      '/branch',
                      arguments: {'level': level, 'course': course},
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
