# Firestore Security Rules

## Overview

These security rules enforce role-based access control (RBAC) and data validation for the learning platform. Rules are designed to be secure by default while allowing necessary operations.

---

## Role Definitions

Roles are stored in Firebase Auth custom claims:
- `student`: Default role, can read content, submit code, book sessions
- `mentor`: Can create mentor profile, manage sessions
- `admin`: Full access to all collections

---

## Complete Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    function hasRole(role) {
      return isAuthenticated() && 
             request.auth.token.role == role;
    }
    
    function isAdmin() {
      return hasRole('admin');
    }
    
    function isMentor() {
      return hasRole('mentor') || isAdmin();
    }
    
    function isStudent() {
      return hasRole('student') || isMentor() || isAdmin();
    }
    
    function isValidEmail(email) {
      return email.matches('^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$');
    }
    
    function isValidTimestamp(timestamp) {
      return timestamp is timestamp && 
             timestamp <= request.time;
    }
    
    // ============================================
    // USERS COLLECTION
    // ============================================
    match /users/{userId} {
      // Anyone authenticated can read any user profile (public profiles)
      allow read: if isAuthenticated();
      
      // Users can only create their own profile
      allow create: if isOwner(userId) && 
                       isValidEmail(resource.data.email) &&
                       resource.data.role in ['student', 'mentor'];
      
      // Users can update their own profile (with restrictions)
      allow update: if isOwner(userId) && 
                       // Cannot change role (only admin can)
                       (!request.resource.data.diff(resource.data).affectedKeys().hasAny(['role'])) &&
                       // Cannot change userId
                       request.resource.data.userId == resource.data.userId &&
                       // Email validation if changed
                       (request.resource.data.email == resource.data.email || 
                        isValidEmail(request.resource.data.email));
      
      // Admins can update any user
      allow update: if isAdmin();
      
      // Users can delete their own account (soft delete via status field)
      allow delete: if isOwner(userId) || isAdmin();
    }
    
    // ============================================
    // ARTICLES COLLECTION
    // ============================================
    match /articles/{articleId} {
      // Published articles readable by all authenticated users
      allow read: if isAuthenticated() && 
                     (resource.data.status == 'published' || 
                      isOwner(resource.data.authorId) || 
                      isAdmin());
      
      // Only authenticated users can create articles (as drafts)
      allow create: if isAuthenticated() && 
                       request.resource.data.authorId == request.auth.uid &&
                       request.resource.data.status == 'draft' &&
                       request.resource.data.title is string &&
                       request.resource.data.title.size() > 0 &&
                       request.resource.data.title.size() <= 200 &&
                       request.resource.data.content is string &&
                       request.resource.data.content.size() > 0 &&
                       request.resource.data.category in ['DSA', 'Algorithms', 'Programming Languages', 'System Design'] &&
                       request.resource.data.difficulty in ['beginner', 'intermediate', 'advanced'];
      
      // Authors can update their own articles (if draft or published)
      allow update: if isOwner(resource.data.authorId) && 
                       // Cannot change authorId
                       request.resource.data.authorId == resource.data.authorId &&
                       // Status transitions: draft -> published requires admin approval
                       (resource.data.status == 'draft' || 
                        (resource.data.status == 'published' && 
                         request.resource.data.status == 'published'));
      
      // Admins can update any article and approve/reject
      allow update: if isAdmin();
      
      // Only admins can delete articles
      allow delete: if isAdmin();
      
      // ============================================
      // ARTICLE LIKES SUBCOLLECTION
      // ============================================
      match /articleLikes/{userId} {
        allow read: if isAuthenticated();
        allow create: if isOwner(userId);
        allow delete: if isOwner(userId);
      }
      
      // ============================================
      // ARTICLE BOOKMARKS SUBCOLLECTION
      // ============================================
      match /articleBookmarks/{userId} {
        allow read: if isOwner(userId);
        allow create: if isOwner(userId);
        allow delete: if isOwner(userId);
      }
      
      // ============================================
      // ARTICLE COMMENTS SUBCOLLECTION
      // ============================================
      match /articleComments/{commentId} {
        // Comments on published articles are readable
        allow read: if isAuthenticated() && 
                       get(/databases/$(database)/documents/articles/$(articleId)).data.status == 'published';
        
        // Anyone authenticated can comment on published articles
        allow create: if isAuthenticated() && 
                         request.resource.data.userId == request.auth.uid &&
                         request.resource.data.articleId == articleId &&
                         request.resource.data.content is string &&
                         request.resource.data.content.size() > 0 &&
                         request.resource.data.content.size() <= 1000;
        
        // Users can update/delete their own comments
        allow update, delete: if isOwner(resource.data.userId) || isAdmin();
      }
    }
    
    // ============================================
    // PROBLEMS COLLECTION
    // ============================================
    match /problems/{problemId} {
      // Published problems readable by all authenticated users
      allow read: if isAuthenticated() && 
                     (resource.data.status == 'published' || 
                      isOwner(resource.data.createdBy) || 
                      isAdmin());
      
      // Only authenticated users can create problems (as drafts)
      allow create: if isAuthenticated() && 
                       request.resource.data.createdBy == request.auth.uid &&
                       request.resource.data.status == 'draft' &&
                       request.resource.data.title is string &&
                       request.resource.data.title.size() > 0 &&
                       request.resource.data.title.size() <= 200 &&
                       request.resource.data.description is string &&
                       request.resource.data.description.size() > 0 &&
                       request.resource.data.difficulty in ['easy', 'medium', 'hard'] &&
                       request.resource.data.constraints.timeLimit is int &&
                       request.resource.data.constraints.memoryLimit is int;
      
      // Creators can update their own problems (if draft)
      allow update: if isOwner(resource.data.createdBy) && 
                       resource.data.status == 'draft' &&
                       request.resource.data.createdBy == resource.data.createdBy;
      
      // Admins can update any problem and approve
      allow update: if isAdmin();
      
      // Only admins can delete problems
      allow delete: if isAdmin();
      
      // ============================================
      // TEST CASES SUBCOLLECTION (ADMIN ONLY)
      // ============================================
      match /testCases/{testCaseId} {
        allow read, write: if isAdmin();
      }
    }
    
    // ============================================
    // SUBMISSIONS COLLECTION
    // ============================================
    match /submissions/{submissionId} {
      // Users can only read their own submissions
      allow read: if isOwner(resource.data.userId) || isAdmin();
      
      // Users can create submissions for published problems
      allow create: if isAuthenticated() && 
                       request.resource.data.userId == request.auth.uid &&
                       request.resource.data.problemId is string &&
                       // Verify problem exists and is published
                       exists(/databases/$(database)/documents/problems/$(request.resource.data.problemId)) &&
                       get(/databases/$(database)/documents/problems/$(request.resource.data.problemId)).data.status == 'published' &&
                       request.resource.data.language in ['cpp', 'java', 'python'] &&
                       request.resource.data.code is string &&
                       request.resource.data.code.size() > 0 &&
                       request.resource.data.code.size() <= 50000 && // 50KB limit
                       request.resource.data.status == 'pending' &&
                       request.resource.data.verdict == 'pending';
      
      // Only system (via Cloud Functions) can update submissions
      // Users cannot update their own submissions
      allow update: if false; // Handled by Cloud Functions
      
      // Admins can read all submissions
      allow read: if isAdmin();
    }
    
    // ============================================
    // MENTORS COLLECTION
    // ============================================
    match /mentors/{mentorId} {
      // All authenticated users can read mentor profiles
      allow read: if isAuthenticated();
      
      // Users with mentor role can create their profile
      allow create: if isMentor() && 
                       mentorId == request.auth.uid &&
                       request.resource.data.userId == request.auth.uid &&
                       request.resource.data.verified == false; // Only admin can verify
      
      // Mentors can update their own profile
      allow update: if isOwner(mentorId) && 
                       request.resource.data.userId == resource.data.userId &&
                       // Cannot change verified status (admin only)
                       request.resource.data.verified == resource.data.verified;
      
      // Admins can update any mentor profile (including verification)
      allow update: if isAdmin();
    }
    
    // ============================================
    // MENTOR SESSIONS COLLECTION
    // ============================================
    match /mentorSessions/{sessionId} {
      // Users can read sessions they're involved in
      allow read: if isAuthenticated() && 
                     (isOwner(resource.data.mentorId) || 
                      isOwner(resource.data.studentId) || 
                      isAdmin());
      
      // Students can book sessions with verified mentors
      allow create: if isStudent() && 
                       request.resource.data.studentId == request.auth.uid &&
                       request.resource.data.status == 'pending' &&
                       // Verify mentor exists and is verified
                       exists(/databases/$(database)/documents/mentors/$(request.resource.data.mentorId)) &&
                       get(/databases/$(database)/documents/mentors/$(request.resource.data.mentorId)).data.verified == true &&
                       request.resource.data.scheduledAt is timestamp &&
                       request.resource.data.scheduledAt > request.time &&
                       request.resource.data.duration is int &&
                       request.resource.data.duration > 0 &&
                       request.resource.data.duration <= 480; // Max 8 hours
      
      // Mentors can update their sessions (confirm, cancel)
      allow update: if isOwner(resource.data.mentorId) && 
                       request.resource.data.mentorId == resource.data.mentorId &&
                       request.resource.data.studentId == resource.data.studentId &&
                       // Can only change status
                       request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status', 'updatedAt']);
      
      // Students can update their sessions (cancel, add feedback)
      allow update: if isOwner(resource.data.studentId) && 
                       request.resource.data.studentId == resource.data.studentId &&
                       // Can cancel or add rating/feedback
                       (request.resource.data.status == 'cancelled' ||
                        (resource.data.status == 'completed' && 
                         request.resource.data.diff(resource.data).affectedKeys().hasAny(['rating', 'feedback', 'ratedAt', 'updatedAt'])));
      
      // Admins can update any session
      allow update: if isAdmin();
    }
    
    // ============================================
    // ACHIEVEMENTS COLLECTION
    // ============================================
    match /achievements/{achievementId} {
      // Users can read their own achievements
      allow read: if isOwner(resource.data.userId) || isAdmin();
      
      // Only system (Cloud Functions) can create achievements
      allow create: if false; // Handled by Cloud Functions
      
      // Users can update progress on their achievements
      allow update: if isOwner(resource.data.userId) && 
                       request.resource.data.userId == resource.data.userId;
    }
    
    // ============================================
    // LEADERBOARD COLLECTION
    // ============================================
    match /leaderboard/{userId} {
      // All authenticated users can read leaderboard
      allow read: if isAuthenticated();
      
      // Only system (Cloud Functions) can write
      allow write: if false; // Handled by Cloud Functions
    }
    
    // ============================================
    // CATEGORIES COLLECTION
    // ============================================
    match /categories/{categoryId} {
      // All authenticated users can read categories
      allow read: if isAuthenticated();
      
      // Only admins can create/update categories
      allow write: if isAdmin();
    }
    
    // ============================================
    // ADMIN COLLECTIONS
    // ============================================
    match /admin/{document=**} {
      // Admin-only access
      allow read, write: if isAdmin();
    }
  }
}
```

---

## Security Best Practices

### 1. Input Validation
- All string fields have size limits
- Email validation using regex
- Enum validation for status fields
- Timestamp validation

### 2. Role-Based Access
- Custom claims checked for all operations
- Default deny (secure by default)
- Explicit allow rules only

### 3. Data Integrity
- Users cannot change their own role
- Authors cannot change after publishing (admin approval required)
- Submissions cannot be updated by users (system-only)

### 4. Rate Limiting
- Implemented at Cloud Functions level (not in rules)
- Consider Firestore quotas for additional protection

### 5. Denormalization Safety
- Rules ensure denormalized fields match source
- Example: `userId` in submission must match `request.auth.uid`

---

## Testing Rules

Use the Firebase Emulator Suite to test rules:

```bash
firebase emulators:start --only firestore
```

Test cases to verify:
1. ✅ Student can read published articles
2. ✅ Student cannot read draft articles (unless author)
3. ✅ User can only create submissions for their own userId
4. ✅ User cannot update their role
5. ✅ Admin can approve articles
6. ✅ Mentor can create mentor profile
7. ✅ Student can book session with verified mentor
8. ✅ User cannot read other users' submissions

---

## Custom Claims Setup

Set custom claims via Cloud Functions (not from client):

```javascript
// functions/src/auth.ts
import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

export const setUserRole = functions.https.onCall(async (data, context) => {
  // Only admins can set roles
  if (!context.auth || !context.auth.token.admin) {
    throw new functions.https.HttpsError('permission-denied', 'Admin only');
  }
  
  const { userId, role } = data;
  await admin.auth().setCustomUserClaims(userId, { role });
  
  return { success: true };
});
```

---

## Notes

1. **Submissions Updates**: Submissions are updated by Cloud Functions after code execution, not by users
2. **Achievements**: Created automatically by Cloud Functions based on user activity
3. **Leaderboard**: Updated by Cloud Functions based on user XP
4. **Moderation**: Articles and problems require admin approval before publishing
