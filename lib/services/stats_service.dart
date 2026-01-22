// lib/services/stats_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class StatsService {
  StatsService._();
  static final StatsService instance = StatsService._();

  final _firestore = FirebaseFirestore.instance;

  /// Call this whenever a subject reaches 100% progress
  Future<void> recordStudyActivity({
    required String userId,
    required String course,
    required String branch,
    required String subject,
  }) async {
    final userRef = _firestore.collection('users').doc(userId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      int streak = 1;
      int completedSubjects = 1;
      DateTime? lastDay;

      if (snap.exists) {
        final data = snap.data()!;
        completedSubjects = (data['completedSubjects'] as int?) ?? 0;
        completedSubjects += 1;

        final ts = data['lastStudyDay'] as Timestamp?;
        if (ts != null) lastDay = ts.toDate();
        streak = (data['streak'] as int?) ?? 0;

        if (lastDay != null) {
          final d = DateTime(lastDay.year, lastDay.month, lastDay.day);
          final diffDays = today.difference(d).inDays;
          if (diffDays == 1) {
            streak += 1;
          } else if (diffDays > 1) {
            streak = 1;
          }
        } else {
          streak = 1;
        }
      }

      tx.set(userRef, {
        'streak': streak,
        'lastStudyDay': Timestamp.fromDate(today),
        'completedSubjects': completedSubjects,
        'course': course,
        'branch': branch,
      }, SetOptions(merge: true));
    });
  }

  /// Fetch basic stats for dashboard
  Future<Map<String, dynamic>> fetchDashboardStats(String userId) async {
    final userSnap = await _firestore.collection('users').doc(userId).get();
    final data = userSnap.data() ?? {};
    final streak = data['streak'] ?? 0;
    final completedSubjects = data['completedSubjects'] ?? 0;
    return {
      'streak': streak,
      'completedSubjects': completedSubjects,
      'course': data['course'],
      'branch': data['branch'],
    };
  }

  /// Leaderboard: top users sorted by streak & completed subjects
  Future<List<Map<String, dynamic>>> fetchLeaderboard() async {
    final snap = await _firestore
        .collection('users')
        .orderBy('streak', descending: true)
        .limit(20)
        .get();

    return snap.docs.map((d) {
      final data = d.data();
      return {
        'id': d.id,
        'name': data['displayName'] ?? d.id,
        'streak': data['streak'] ?? 0,
        'completedSubjects': data['completedSubjects'] ?? 0,
        'course': data['course'] ?? '',
        'branch': data['branch'] ?? '',
      };
    }).toList();
  }

  /// Simple badge rules based on streak & completedSubjects
  Future<List<Map<String, dynamic>>> getBadgesForUser(String userId) async {
    final stats = await fetchDashboardStats(userId);
    final streak = stats['streak'] ?? 0;
    final completed = stats['completedSubjects'] ?? 0;

    final List<Map<String, dynamic>> badges = [];

    // Streak badges
    if (streak >= 1) {
      badges.add({
        'title': 'First Step',
        'desc': 'You started your learning streak.',
        'unlocked': true,
      });
    }
    if (streak >= 3) {
      badges.add({
        'title': '3-Day Streak 🔥',
        'desc': 'Consistent for 3 days.',
        'unlocked': true,
      });
    }
    if (streak >= 7) {
      badges.add({
        'title': '7-Day Warrior 💪',
        'desc': 'Studied for a full week.',
        'unlocked': true,
      });
    }
    if (streak >= 30) {
      badges.add({
        'title': '30-Day Legend 🏆',
        'desc': 'One month non-stop learning.',
        'unlocked': true,
      });
    }

    // Completed subjects badges
    if (completed >= 1) {
      badges.add({
        'title': 'Subject Finisher',
        'desc': 'Completed your first subject.',
        'unlocked': true,
      });
    }
    if (completed >= 5) {
      badges.add({
        'title': 'Multi-Tasker',
        'desc': 'Completed 5+ subjects.',
        'unlocked': true,
      });
    }
    if (completed >= 10) {
      badges.add({
        'title': 'Subject Master',
        'desc': 'Completed 10+ subjects.',
        'unlocked': true,
      });
    }

    // Example of a locked badge (always shown but greyed)
    badges.add({
      'title': '100-Day Beast',
      'desc': 'Maintain streak for 100 days.',
      'unlocked': streak >= 100,
    });

    return badges;
  }
}
