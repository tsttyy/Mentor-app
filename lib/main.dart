import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/education_level_screen.dart';
import 'screens/course_selection_screen.dart';
import 'screens/school_subject_screen.dart';
import 'screens/school_class_screen.dart';
import 'screens/branch_selection_screen.dart';
import 'screens/subject_roadmap_screen.dart';
import 'screens/weekly_report_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization (safe for Web + Windows)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init error (ignored): $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mentor App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/educationLevel': (context) => const EducationLevelScreen(),

        '/courseSelection': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;

          return CourseSelectionScreen(
            level: args?['level'] as String? ?? 'College',
          );
        },

        '/schoolSubjects': (context) => const SchoolSubjectScreen(),

        '/schoolClass': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;

          return SchoolClassScreen(board: args?['board'] as String? ?? 'CBSE');
        },

        '/branch': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;

          return BranchSelectionScreen(
            level: args?['level'] as String? ?? 'College',
            course: args?['course'] as String? ?? 'B.Tech',
          );
        },

        '/subjectRoadmap': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;

          return SubjectRoadmapScreen(
            course: args?['course'] as String? ?? 'B.Tech',
            branch: args?['branch'] as String? ?? 'Computer Science',
          );
        },

        '/weeklyReport': (context) => const WeeklyReportScreen(),
        '/stats': (context) => const StatsScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Page not found')),
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
      },
    );
  }
}
