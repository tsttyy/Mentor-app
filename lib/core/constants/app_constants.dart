/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Mentor App';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  // Code Execution
  static const int maxCodeLength = 50000; // 50KB
  static const int maxExecutionTime = 5000; // 5 seconds (ms)
  static const int maxMemoryLimit = 256; // 256MB

  // Rate Limiting
  static const int maxSubmissionsPerMinute = 10;
  static const int maxSubmissionsPerHour = 100;

  // File Upload
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB

  // Text Limits
  static const int maxArticleTitleLength = 200;
  static const int maxArticleContentLength = 100000; // 100KB
  static const int maxCommentLength = 1000;
  static const int maxBioLength = 500;

  // Streaks
  static const int streakResetHours = 24;

  // XP & Levels
  static const int xpPerArticleRead = 10;
  static const int xpPerProblemSolved = 50;
  static const int xpPerDayStreak = 5;
  static const int xpPerLevel = 1000; // XP needed per level

  // Supported Languages
  static const List<String> supportedLanguages = ['cpp', 'java', 'python'];
  
  // Article Categories
  static const List<String> articleCategories = [
    'DSA',
    'Algorithms',
    'Programming Languages',
    'System Design',
  ];

  // Problem Difficulties
  static const List<String> problemDifficulties = ['easy', 'medium', 'hard'];
  
  // Article Difficulties
  static const List<String> articleDifficulties = [
    'beginner',
    'intermediate',
    'advanced',
  ];

  // User Roles
  static const String roleStudent = 'student';
  static const String roleMentor = 'mentor';
  static const String roleAdmin = 'admin';

  // Article Status
  static const String statusDraft = 'draft';
  static const String statusPublished = 'published';
  static const String statusArchived = 'archived';

  // Submission Verdicts
  static const String verdictAccepted = 'AC';
  static const String verdictWrongAnswer = 'WA';
  static const String verdictTimeLimitExceeded = 'TLE';
  static const String verdictRuntimeError = 'RE';
  static const String verdictCompilationError = 'CE';
  static const String verdictMemoryLimitExceeded = 'MLE';
  static const String verdictPending = 'pending';

  // Session Status
  static const String sessionPending = 'pending';
  static const String sessionConfirmed = 'confirmed';
  static const String sessionCompleted = 'completed';
  static const String sessionCancelled = 'cancelled';
}
