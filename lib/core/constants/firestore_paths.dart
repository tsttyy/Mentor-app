/// Firestore collection and document paths
class FirestorePaths {
  FirestorePaths._();

  // Collections
  static const String users = 'users';
  static const String articles = 'articles';
  static const String problems = 'problems';
  static const String submissions = 'submissions';
  static const String mentors = 'mentors';
  static const String mentorSessions = 'mentorSessions';
  static const String achievements = 'achievements';
  static const String leaderboard = 'leaderboard';
  static const String categories = 'categories';
  static const String admin = 'admin';

  // Subcollections
  static const String articleLikes = 'articleLikes';
  static const String articleBookmarks = 'articleBookmarks';
  static const String articleComments = 'articleComments';
  static const String testCases = 'testCases';

  // Admin subcollections
  static const String moderationQueue = 'moderationQueue';
  static const String analytics = 'analytics';

  // Helper methods
  static String user(String userId) => '$users/$userId';
  static String article(String articleId) => '$articles/$articleId';
  static String problem(String problemId) => '$problems/$problemId';
  static String submission(String submissionId) => '$submissions/$submissionId';
  static String mentor(String mentorId) => '$mentors/$mentorId';
  static String mentorSession(String sessionId) => '$mentorSessions/$sessionId';
  static String achievement(String achievementId) => '$achievements/$achievementId';
  static String leaderboardEntry(String userId) => '$leaderboard/$userId';
  static String category(String categoryId) => '$categories/$categoryId';

  // Subcollection paths
  static String articleLike(String articleId, String userId) =>
      '$articles/$articleId/$articleLikes/$userId';
  static String articleBookmark(String articleId, String userId) =>
      '$articles/$articleId/$articleBookmarks/$userId';
  static String articleComment(String articleId, String commentId) =>
      '$articles/$articleId/$articleComments/$commentId';
  static String testCase(String problemId, String testCaseId) =>
      '$problems/$problemId/$testCases/$testCaseId';

  // Admin paths
  static String moderationItem(String itemId) =>
      '$admin/$moderationQueue/$itemId';
  static String analyticsSnapshot(String date) =>
      '$admin/$analytics/$date';
}
