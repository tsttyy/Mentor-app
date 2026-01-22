# Production Architecture: GeeksforGeeks-like Learning Platform

## Executive Summary

This document outlines the production-grade architecture for transforming the mentor_app into a scalable learning platform supporting 100K+ users, featuring articles, coding practice, mentorship, rankings, and AI assistance.

---

## 1. System Architecture Overview

### 1.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Client (Dart)                    │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │   Web    │  │ Android  │  │   iOS    │  │  Desktop │  │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ SDK
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    Firebase Backend                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Firebase Auth│  │ Cloud        │  │ Firebase     │     │
│  │ (Custom      │  │ Firestore    │  │ Functions    │     │
│  │  Claims)     │  │ (NoSQL)      │  │ (Orchestr.)  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Firebase     │  │ Firebase     │  │ External     │     │
│  │ Storage      │  │ Hosting      │  │ Code Exec    │     │
│  │ (Assets)     │  │ (Web)        │  │ Service      │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ HTTP/WebSocket
                            ▼
┌─────────────────────────────────────────────────────────────┐
│              External Services                               │
│  ┌──────────────┐  ┌──────────────┐                        │
│  │ AI Service   │  │ Code Exec    │                        │
│  │ (OpenAI/     │  │ Sandbox      │                        │
│  │  Gemini)     │  │ (Judge0/     │                        │
│  │              │  │  Custom)     │                        │
│  └──────────────┘  └──────────────┘                        │
└─────────────────────────────────────────────────────────────┘
```

### 1.2 Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Features/                                           │   │
│  │    ├── auth/                                        │   │
│  │    │   ├── presentation/ (UI, State)                │   │
│  │    │   └── widgets/                                │   │
│  │    ├── articles/                                    │   │
│  │    ├── coding/                                      │   │
│  │    ├── mentor/                                      │   │
│  │    ├── profile/                                     │   │
│  │    └── admin/                                       │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                            │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Features/                                           │   │
│  │    ├── auth/                                         │   │
│  │    │   ├── domain/                                   │   │
│  │    │   │   ├── entities/ (User, Role)               │   │
│  │    │   │   └── use_cases/ (Login, Register)         │   │
│  │    ├── articles/                                     │   │
│  │    ├── coding/                                       │   │
│  │    └── ...                                           │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                       DATA LAYER                             │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Features/                                           │   │
│  │    ├── auth/                                         │   │
│  │    │   └── data/                                     │   │
│  │    │       ├── repositories/                         │   │
│  │    │       ├── data_sources/                         │   │
│  │    │       │   ├── firebase_auth_ds.dart            │   │
│  │    │       │   └── firestore_ds.dart                │   │
│  │    │       └── models/ (DTOs)                        │   │
│  │    └── ...                                           │   │
│  │                                                       │   │
│  │  Core/                                                │   │
│  │    ├── network/ (Firebase clients)                   │   │
│  │    ├── cache/ (Local storage)                        │   │
│  │    └── error/ (Exception handling)                  │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. State Management Decision: Riverpod

### 2.1 Why Riverpod?

**Selected: Riverpod 2.x**

**Justification:**
1. **Compile-time Safety**: Unlike Provider, Riverpod catches errors at compile time
2. **Dependency Injection**: Built-in DI without boilerplate
3. **Testing**: Easy to mock and test
4. **Performance**: Automatic caching and smart rebuilds
5. **Firebase Integration**: Excellent with Firestore streams
6. **Type Safety**: Strong null-safety support
7. **Future-proof**: Active development, modern Dart patterns

**Alternatives Considered:**
- **Bloc**: Too verbose for this scale, overkill for simple state
- **Provider**: Runtime errors, less type-safe
- **GetX**: Opinionated, less flexible

### 2.2 Riverpod Architecture Pattern

```dart
// Feature-level providers
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    authDataSource: ref.watch(firebaseAuthProvider),
    firestoreDataSource: ref.watch(firestoreProvider),
  );
});

// Use case providers
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

// State providers
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
```

---

## 3. Feature-First Folder Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── firestore_paths.dart
│   │   └── storage_paths.dart
│   ├── error/
│   │   ├── exceptions.dart
│   │   ├── failures.dart
│   │   └── error_handler.dart
│   ├── network/
│   │   ├── firebase_client.dart
│   │   └── api_client.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   └── extensions.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── app_colors.dart
│   └── widgets/
│       ├── loading_widget.dart
│       ├── error_widget.dart
│       └── empty_state_widget.dart
│
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── user.dart
│   │   │   │   └── role.dart
│   │   │   └── use_cases/
│   │   │       ├── login_use_case.dart
│   │   │       ├── register_use_case.dart
│   │   │       ├── logout_use_case.dart
│   │   │       └── google_sign_in_use_case.dart
│   │   ├── data/
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository_impl.dart
│   │   │   ├── data_sources/
│   │   │   │   ├── firebase_auth_data_source.dart
│   │   │   │   └── firestore_auth_data_source.dart
│   │   │   └── models/
│   │   │       └── user_model.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── auth_providers.dart
│   │       ├── screens/
│   │       │   ├── login_screen.dart
│   │       │   ├── register_screen.dart
│   │       │   └── forgot_password_screen.dart
│   │       └── widgets/
│   │           └── auth_form_widget.dart
│   │
│   ├── articles/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── article.dart
│   │   │   │   └── article_category.dart
│   │   │   └── use_cases/
│   │   │       ├── get_articles_use_case.dart
│   │   │       ├── get_article_by_id_use_case.dart
│   │   │       ├── like_article_use_case.dart
│   │   │       └── bookmark_article_use_case.dart
│   │   ├── data/
│   │   │   ├── repositories/
│   │   │   │   └── article_repository_impl.dart
│   │   │   ├── data_sources/
│   │   │   │   └── firestore_article_data_source.dart
│   │   │   └── models/
│   │   │       └── article_model.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── article_providers.dart
│   │       ├── screens/
│   │       │   ├── articles_list_screen.dart
│   │       │   ├── article_detail_screen.dart
│   │       │   └── article_editor_screen.dart
│   │       └── widgets/
│   │           ├── article_card.dart
│   │           └── markdown_viewer.dart
│   │
│   ├── coding/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── problem.dart
│   │   │   │   ├── submission.dart
│   │   │   │   └── test_case.dart
│   │   │   └── use_cases/
│   │   │       ├── get_problems_use_case.dart
│   │   │       ├── submit_code_use_case.dart
│   │   │       └── get_submission_history_use_case.dart
│   │   ├── data/
│   │   │   ├── repositories/
│   │   │   │   └── coding_repository_impl.dart
│   │   │   ├── data_sources/
│   │   │   │   ├── firestore_coding_data_source.dart
│   │   │   │   └── code_execution_data_source.dart
│   │   │   └── models/
│   │   │       ├── problem_model.dart
│   │   │       └── submission_model.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── coding_providers.dart
│   │       ├── screens/
│   │       │   ├── problems_list_screen.dart
│   │       │   ├── problem_detail_screen.dart
│   │       │   ├── code_editor_screen.dart
│   │       │   └── submissions_screen.dart
│   │       └── widgets/
│   │           ├── problem_card.dart
│   │           ├── code_editor_widget.dart
│   │           └── verdict_badge.dart
│   │
│   ├── mentor/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── mentor.dart
│   │   │   │   ├── session.dart
│   │   │   │   └── booking.dart
│   │   │   └── use_cases/
│   │   │       ├── get_mentors_use_case.dart
│   │   │       ├── book_session_use_case.dart
│   │   │       └── rate_mentor_use_case.dart
│   │   ├── data/
│   │   │   └── ...
│   │   └── presentation/
│   │       └── ...
│   │
│   ├── profile/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── user_profile.dart
│   │   │   │   ├── achievement.dart
│   │   │   │   └── leaderboard_entry.dart
│   │   │   └── use_cases/
│   │   │       ├── get_user_profile_use_case.dart
│   │   │       ├── update_profile_use_case.dart
│   │   │       └── get_leaderboard_use_case.dart
│   │   ├── data/
│   │   │   └── ...
│   │   └── presentation/
│   │       └── ...
│   │
│   ├── admin/
│   │   ├── domain/
│   │   │   └── use_cases/
│   │   │       ├── moderate_article_use_case.dart
│   │   │       ├── approve_problem_use_case.dart
│   │   │       └── manage_users_use_case.dart
│   │   ├── data/
│   │   │   └── ...
│   │   └── presentation/
│   │       └── ...
│   │
│   └── ai_chat/
│       ├── domain/
│       │   ├── entities/
│       │   │   └── chat_message.dart
│       │   └── use_cases/
│       │       └── send_message_use_case.dart
│       ├── data/
│       │   ├── repositories/
│       │   │   └── ai_chat_repository_impl.dart
│       │   ├── data_sources/
│       │   │   └── ai_service_data_source.dart
│       │   └── models/
│       │       └── chat_message_model.dart
│       └── presentation/
│           ├── providers/
│           │   └── ai_chat_providers.dart
│           ├── screens/
│           │   └── ai_chat_screen.dart
│           └── widgets/
│               └── chat_bubble.dart
│
└── main.dart
```

---

## 4. Key Design Decisions

### 4.1 Repository Pattern
- **Why**: Abstracts data sources, enables testing, supports multiple backends
- **Implementation**: Each feature has a repository interface in domain, implementation in data

### 4.2 Use Cases (Interactors)
- **Why**: Single Responsibility Principle, business logic isolation
- **Implementation**: One use case per business operation

### 4.3 Dependency Injection
- **Why**: Testability, flexibility, loose coupling
- **Implementation**: Riverpod providers as DI container

### 4.4 Error Handling
- **Why**: Consistent error management across app
- **Implementation**: Custom exceptions → Failures → UI error states

### 4.5 Offline-First Strategy
- **Why**: Better UX, reduced server load
- **Implementation**: Firestore offline persistence + local cache for critical data

---

## 5. Data Flow

```
User Action (UI)
    ↓
Widget calls Use Case via Provider
    ↓
Use Case calls Repository
    ↓
Repository calls Data Source
    ↓
Data Source queries Firebase
    ↓
Response flows back through layers
    ↓
State updated via Riverpod
    ↓
UI rebuilds automatically
```

---

## 6. Security Architecture

### 6.1 Authentication Flow
1. User signs in via Firebase Auth
2. Backend Function sets custom claims (role)
3. Client reads claims, stores in secure storage
4. All Firestore queries include role checks

### 6.2 Authorization
- **Client-side**: UI conditional rendering based on role
- **Server-side**: Firestore Security Rules enforce access
- **Backend Functions**: Additional validation for sensitive operations

### 6.3 Code Execution Security
- **Sandbox**: Isolated execution environment
- **Rate Limiting**: Per-user submission limits
- **Input Validation**: Code size, execution time limits
- **No File System Access**: Restricted permissions

---

## 7. Performance Optimizations

### 7.1 Firestore
- **Indexes**: Composite indexes for complex queries
- **Pagination**: Cursor-based pagination everywhere
- **Caching**: Offline persistence enabled
- **Query Optimization**: Limit fields, use where clauses efficiently

### 7.2 Flutter
- **Code Splitting**: Feature-based lazy loading
- **Image Optimization**: Cached network images
- **Build Optimization**: Const constructors, immutable widgets
- **State Management**: Minimal rebuilds via Riverpod

### 7.3 Backend
- **Cloud Functions**: Warm instances, connection pooling
- **CDN**: Firebase Hosting for static assets
- **Database**: Denormalization for read-heavy operations

---

## 8. Scalability Considerations

### 8.1 Database Design
- **Denormalization**: Duplicate data for read performance
- **Sharding**: User-based sharding if needed
- **Indexes**: Strategic composite indexes

### 8.2 Caching Strategy
- **Client**: Local cache for user data, recent articles
- **Server**: Cloud Functions caching for expensive operations
- **CDN**: Static assets via Firebase Hosting

### 8.3 Monitoring
- **Firebase Analytics**: User behavior tracking
- **Crashlytics**: Error monitoring
- **Performance Monitoring**: App performance metrics
- **Custom Logging**: Business metrics via Firestore

---

## 9. Migration Strategy from Current Code

### 9.1 What to Keep
- ✅ Firebase configuration (`firebase_options.dart`)
- ✅ Basic UI components (if well-structured)
- ✅ Existing authentication flow (refactor to clean architecture)
- ✅ AI service integration (refactor to repository pattern)

### 9.2 What to Refactor
- ❌ Screen-based structure → Feature-based structure
- ❌ Direct Firestore calls in UI → Repository pattern
- ❌ StatefulWidget state → Riverpod providers
- ❌ Hardcoded routes → Named routes with type safety

### 9.3 Migration Steps
1. Set up new folder structure
2. Create core infrastructure (error handling, network)
3. Migrate auth feature first (highest priority)
4. Migrate other features incrementally
5. Deprecate old screens gradually

---

## 10. Testing Strategy

### 10.1 Unit Tests
- Use cases (business logic)
- Repositories (data transformation)
- Validators, formatters

### 10.2 Widget Tests
- UI components
- Screen interactions
- State management

### 10.3 Integration Tests
- Feature flows
- Firebase integration (test mode)
- End-to-end user journeys

---

## 11. Technology Stack Summary

| Layer | Technology | Version |
|-------|-----------|---------|
| Frontend Framework | Flutter | Latest stable |
| Language | Dart | 3.8.1+ (null-safety) |
| State Management | Riverpod | ^2.5.0 |
| Backend | Firebase | Latest |
| Authentication | Firebase Auth | Latest |
| Database | Cloud Firestore | Latest |
| Functions | Cloud Functions | Node.js 20 |
| Storage | Firebase Storage | Latest |
| Markdown | flutter_markdown | Latest |
| Code Editor | code_editor | Latest |
| HTTP Client | http | ^1.1.0 |
| Local Storage | shared_preferences | Latest |

---

## Next Steps

1. Review and approve architecture
2. Set up folder structure
3. Implement core infrastructure
4. Migrate authentication feature
5. Build remaining features incrementally
