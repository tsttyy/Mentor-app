# Firestore Database Schema

## Overview

This document defines the complete Firestore database schema for the GeeksforGeeks-like learning platform. All collections are designed for scalability, query performance, and security.

---

## Collection Structure

```
firestore/
├── users/                    # User profiles
├── articles/                 # Learning articles
├── articleLikes/            # Article likes (subcollection)
├── articleBookmarks/        # Article bookmarks (subcollection)
├── articleComments/         # Article comments (subcollection)
├── problems/                 # Coding problems
├── testCases/               # Test cases (subcollection of problems)
├── submissions/             # Code submissions
├── mentors/                 # Mentor profiles
├── mentorSessions/          # Booking sessions
├── achievements/            # User achievements
├── leaderboard/             # Global leaderboard
├── categories/              # Article/problem categories
└── admin/                   # Admin-only data
    ├── moderationQueue/     # Content pending approval
    └── analytics/           # Analytics snapshots
```

---

## 1. Users Collection

**Path**: `users/{userId}`

**Description**: User profiles with role-based data

```dart
{
  "userId": "string",              // Same as document ID
  "email": "string",               // User email
  "displayName": "string",         // Display name
  "photoUrl": "string?",           // Profile photo URL
  "role": "string",                // "student" | "mentor" | "admin"
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  
  // Profile data
  "bio": "string?",
  "location": "string?",
  "website": "string?",
  "github": "string?",
  "linkedin": "string?",
  
  // Gamification
  "xp": "number",                  // Total XP points
  "level": "number",               // User level (calculated from XP)
  "currentStreak": "number",       // Daily streak count
  "longestStreak": "number",       // Best streak
  "lastActiveDate": "timestamp",   // For streak calculation
  "problemsSolved": "number",      // Total solved problems
  "articlesRead": "number",        // Total articles read
  
  // Preferences
  "preferredLanguage": "string",   // "cpp" | "java" | "python"
  "theme": "string",               // "light" | "dark" | "system"
  "notificationsEnabled": "boolean",
  
  // Mentor-specific (if role == "mentor")
  "mentorProfile": {
    "verified": "boolean",
    "specializations": ["string"],  // ["DSA", "System Design", ...]
    "rating": "number",             // Average rating (0-5)
    "totalSessions": "number",
    "bio": "string",
    "hourlyRate": "number?",
    "availability": {
      "timezone": "string",
      "slots": [
        {
          "day": "string",          // "monday", "tuesday", ...
          "startTime": "string",    // "09:00"
          "endTime": "string"      // "17:00"
        }
      ]
    }
  },
  
  // Indexes
  "indexes": {
    "xp": "number",                 // For leaderboard queries
    "problemsSolved": "number",     // For ranking
    "role": "string"                // For role-based queries
  }
}
```

**Indexes Required**:
- `xp` (descending) - for leaderboard
- `role` + `xp` (composite) - for role-specific leaderboards
- `problemsSolved` (descending) - for problem-solving rankings

---

## 2. Articles Collection

**Path**: `articles/{articleId}`

**Description**: Learning articles with markdown content

```dart
{
  "articleId": "string",           // Same as document ID
  "title": "string",
  "slug": "string",                // URL-friendly identifier
  "content": "string",             // Markdown content
  "excerpt": "string",             // Short description
  "coverImageUrl": "string?",
  
  // Metadata
  "authorId": "string",            // Reference to users/{userId}
  "authorName": "string",          // Denormalized for performance
  "category": "string",             // "DSA" | "Algorithms" | "Languages" | "System Design"
  "tags": ["string"],              // ["arrays", "sorting", ...]
  "difficulty": "string",          // "beginner" | "intermediate" | "advanced"
  
  // Engagement
  "likesCount": "number",          // Denormalized count
  "bookmarksCount": "number",      // Denormalized count
  "commentsCount": "number",        // Denormalized count
  "viewsCount": "number",
  "readingTime": "number",         // Estimated minutes
  
  // Status
  "status": "string",              // "draft" | "published" | "archived"
  "publishedAt": "timestamp?",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  
  // Moderation
  "approvedBy": "string?",         // Admin userId
  "approvedAt": "timestamp?",
  "rejectionReason": "string?"
}
```

**Indexes Required**:
- `category` + `status` + `publishedAt` (composite, descending)
- `authorId` + `createdAt` (composite, descending)
- `status` + `publishedAt` (composite, descending)
- `difficulty` + `category` (composite)

**Subcollections**:
- `articleLikes/{userId}` - Like records
- `articleBookmarks/{userId}` - Bookmark records
- `articleComments/{commentId}` - Comments

---

## 3. Article Likes Subcollection

**Path**: `articles/{articleId}/articleLikes/{userId}`

**Description**: Tracks which users liked an article

```dart
{
  "userId": "string",              // Same as document ID
  "articleId": "string",           // Parent article ID
  "createdAt": "timestamp"
}
```

---

## 4. Article Bookmarks Subcollection

**Path**: `articles/{articleId}/articleBookmarks/{userId}`

**Description**: Tracks which users bookmarked an article

```dart
{
  "userId": "string",              // Same as document ID
  "articleId": "string",           // Parent article ID
  "createdAt": "timestamp"
}
```

---

## 5. Article Comments Subcollection

**Path**: `articles/{articleId}/articleComments/{commentId}`

**Description**: Comments on articles

```dart
{
  "commentId": "string",          // Same as document ID
  "articleId": "string",           // Parent article ID
  "userId": "string",              // Comment author
  "userName": "string",            // Denormalized
  "userPhotoUrl": "string?",       // Denormalized
  "content": "string",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "likesCount": "number",
  "parentCommentId": "string?",    // For nested replies
  "repliesCount": "number"
}
```

---

## 6. Problems Collection

**Path**: `problems/{problemId}`

**Description**: Coding practice problems

```dart
{
  "problemId": "string",           // Same as document ID
  "title": "string",
  "slug": "string",                // URL-friendly identifier
  "description": "string",         // Markdown description
  "difficulty": "string",          // "easy" | "medium" | "hard"
  "category": "string",            // "DSA" | "Algorithms" | "Math" | ...
  "tags": ["string"],              // ["array", "two-pointers", ...]
  
  // Problem constraints
  "constraints": {
    "timeLimit": "number",         // Seconds
    "memoryLimit": "number",       // MB
    "inputFormat": "string",       // Description
    "outputFormat": "string"       // Description
  },
  
  // Examples
  "examples": [
    {
      "input": "string",
      "output": "string",
      "explanation": "string?"
    }
  ],
  
  // Statistics
  "totalSubmissions": "number",
  "acceptedSubmissions": "number",
  "acceptanceRate": "number",      // Calculated: accepted / total
  "averageTime": "number?",        // Average execution time (ms)
  
  // Status
  "status": "string",              // "draft" | "published" | "archived"
  "createdBy": "string",           // Creator userId
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "approvedBy": "string?",         // Admin userId
  "approvedAt": "timestamp?"
}
```

**Indexes Required**:
- `category` + `difficulty` + `status` (composite)
- `status` + `createdAt` (composite, descending)
- `acceptanceRate` (descending) - for popular problems

**Subcollections**:
- `testCases/{testCaseId}` - Test cases (hidden from users)

---

## 7. Test Cases Subcollection

**Path**: `problems/{problemId}/testCases/{testCaseId}`

**Description**: Test cases for problem validation (admin-only)

```dart
{
  "testCaseId": "string",          // Same as document ID
  "problemId": "string",           // Parent problem ID
  "input": "string",               // Test input
  "expectedOutput": "string",      // Expected output
  "isPublic": "boolean",           // Show in examples
  "weight": "number",              // Points weight (default: 1)
  "createdAt": "timestamp"
}
```

---

## 8. Submissions Collection

**Path**: `submissions/{submissionId}`

**Description**: Code submissions and results

```dart
{
  "submissionId": "string",        // Same as document ID
  "problemId": "string",           // Reference to problems/{problemId}
  "problemTitle": "string",        // Denormalized
  "userId": "string",              // Reference to users/{userId}
  "userName": "string",            // Denormalized
  
  // Code
  "language": "string",            // "cpp" | "java" | "python"
  "code": "string",                // Submitted code
  "codeLength": "number",          // Character count
  
  // Verdict
  "verdict": "string",             // "AC" | "WA" | "TLE" | "RE" | "CE" | "MLE"
  "status": "string",              // "pending" | "running" | "completed"
  "score": "number",               // 0-100 (percentage of test cases passed)
  
  // Execution details
  "executionTime": "number?",      // Milliseconds
  "memoryUsed": "number?",         // KB
  "testCasesPassed": "number",
  "totalTestCases": "number",
  "errorMessage": "string?",       // If RE or CE
  
  // Timestamps
  "submittedAt": "timestamp",
  "completedAt": "timestamp?",
  
  // Indexes for queries
  "indexes": {
    "userId": "string",
    "problemId": "string",
    "verdict": "string",
    "submittedAt": "timestamp"
  }
}
```

**Indexes Required**:
- `userId` + `submittedAt` (composite, descending) - user submissions
- `problemId` + `submittedAt` (composite, descending) - problem submissions
- `userId` + `problemId` + `verdict` (composite) - user's problem status
- `verdict` + `submittedAt` (composite, descending) - failed submissions

---

## 9. Mentors Collection

**Path**: `mentors/{mentorId}`

**Description**: Mentor profiles (userId is mentorId)

```dart
{
  "mentorId": "string",            // Same as users/{userId}
  "userId": "string",              // Reference to users/{userId}
  "verified": "boolean",
  "specializations": ["string"],   // ["DSA", "System Design", ...]
  "rating": "number",              // Average rating (0-5)
  "totalRatings": "number",
  "totalSessions": "number",
  "bio": "string",
  "hourlyRate": "number?",
  
  // Availability
  "availability": {
    "timezone": "string",
    "slots": [
      {
        "day": "string",            // "monday", "tuesday", ...
        "startTime": "string",      // "09:00"
        "endTime": "string"         // "17:00"
      }
    ]
  },
  
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

**Indexes Required**:
- `verified` + `rating` (composite, descending) - top mentors
- `specializations` (array-contains) - search by specialization

---

## 10. Mentor Sessions Collection

**Path**: `mentorSessions/{sessionId}`

**Description**: Booked mentor sessions

```dart
{
  "sessionId": "string",           // Same as document ID
  "mentorId": "string",            // Reference to mentors/{mentorId}
  "studentId": "string",           // Reference to users/{userId}
  "status": "string",               // "pending" | "confirmed" | "completed" | "cancelled"
  "scheduledAt": "timestamp",
  "duration": "number",            // Minutes
  "topic": "string?",
  "notes": "string?",
  
  // Feedback
  "rating": "number?",             // 1-5
  "feedback": "string?",
  "ratedAt": "timestamp?",
  
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

**Indexes Required**:
- `mentorId` + `scheduledAt` (composite) - mentor's schedule
- `studentId` + `scheduledAt` (composite, descending) - student's sessions
- `status` + `scheduledAt` (composite) - upcoming sessions

---

## 11. Achievements Collection

**Path**: `achievements/{achievementId}`

**Description**: User achievements and badges

```dart
{
  "achievementId": "string",       // Same as document ID
  "userId": "string",              // Reference to users/{userId}
  "type": "string",                // "streak" | "problems" | "articles" | "special"
  "title": "string",
  "description": "string",
  "iconUrl": "string?",
  "unlockedAt": "timestamp",
  "progress": "number",            // 0-100
  "target": "number?"              // Target value for progress
}
```

**Indexes Required**:
- `userId` + `unlockedAt` (composite, descending) - user achievements

---

## 12. Leaderboard Collection

**Path**: `leaderboard/{userId}`

**Description**: Global leaderboard entries (denormalized from users)

```dart
{
  "userId": "string",              // Same as document ID
  "rank": "number",                // Global rank
  "xp": "number",
  "problemsSolved": "number",
  "level": "number",
  "updatedAt": "timestamp"
}
```

**Note**: This collection is maintained by Cloud Functions that update ranks based on user XP. Consider using Firestore's built-in ordering instead if possible.

**Indexes Required**:
- `xp` (descending) - for ranking
- `problemsSolved` (descending) - alternative ranking

---

## 13. Categories Collection

**Path**: `categories/{categoryId}`

**Description**: Article and problem categories

```dart
{
  "categoryId": "string",          // Same as document ID
  "name": "string",                // "DSA", "Algorithms", ...
  "slug": "string",
  "description": "string",
  "iconUrl": "string?",
  "articleCount": "number",        // Denormalized
  "problemCount": "number",        // Denormalized
  "createdAt": "timestamp"
}
```

---

## 14. Admin Moderation Queue

**Path**: `admin/moderationQueue/{itemId}`

**Description**: Content pending admin approval

```dart
{
  "itemId": "string",              // Same as document ID
  "type": "string",                // "article" | "problem" | "mentor"
  "itemRef": "string",             // Reference path (e.g., "articles/abc123")
  "submittedBy": "string",         // User ID
  "submittedAt": "timestamp",
  "status": "string",              // "pending" | "approved" | "rejected"
  "reviewedBy": "string?",         // Admin user ID
  "reviewedAt": "timestamp?",
  "rejectionReason": "string?"
}
```

**Indexes Required**:
- `status` + `submittedAt` (composite) - pending items

---

## 15. Analytics Snapshots

**Path**: `admin/analytics/{date}`

**Description**: Daily analytics snapshots (generated by Cloud Functions)

```dart
{
  "date": "string",                // "2024-01-15" (YYYY-MM-DD)
  "dau": "number",                 // Daily Active Users
  "mau": "number",                 // Monthly Active Users
  "totalSubmissions": "number",
  "totalArticlesRead": "number",
  "newUsers": "number",
  "newArticles": "number",
  "newProblems": "number",
  "createdAt": "timestamp"
}
```

---

## Data Relationships Summary

```
users
  ├── articles (authorId)
  ├── submissions (userId)
  ├── mentorSessions (mentorId, studentId)
  └── achievements (userId)

articles
  ├── articleLikes (subcollection)
  ├── articleBookmarks (subcollection)
  └── articleComments (subcollection)

problems
  ├── testCases (subcollection)
  └── submissions (problemId)

mentors
  └── mentorSessions (mentorId)
```

---

## Denormalization Strategy

**Why Denormalize?**
- Firestore read costs are per document
- Joins are expensive (multiple reads)
- Real-time updates require denormalization

**What We Denormalize:**
1. **User names/photos** in articles, comments, submissions
2. **Counts** (likes, bookmarks, comments) in parent documents
3. **Problem titles** in submissions
4. **Author info** in articles
5. **Leaderboard** as separate collection

**How to Keep in Sync:**
- Cloud Functions update denormalized fields on writes
- Batch writes for atomic updates
- Event-driven updates via Firestore triggers

---

## Query Patterns

### Get published articles by category
```dart
Firestore.instance
  .collection('articles')
  .where('category', isEqualTo: 'DSA')
  .where('status', isEqualTo: 'published')
  .orderBy('publishedAt', descending: true)
  .limit(20)
```

### Get user's solved problems
```dart
Firestore.instance
  .collection('submissions')
  .where('userId', isEqualTo: userId)
  .where('verdict', isEqualTo: 'AC')
  .orderBy('submittedAt', descending: true)
```

### Get top users by XP
```dart
Firestore.instance
  .collection('users')
  .orderBy('xp', descending: true)
  .limit(100)
```

---

## Security Considerations

1. **User data**: Users can only read/write their own profile
2. **Articles**: Published articles readable by all, write requires author or admin
3. **Submissions**: Users can only read their own submissions
4. **Test cases**: Admin-only access
5. **Admin collections**: Admin-only access

See `docs/FIRESTORE_RULES.md` for detailed security rules.
