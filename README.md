<<<<<<< HEAD
# Mentor App - GeeksforGeeks-like Learning Platform

A production-grade Flutter application for a comprehensive learning platform featuring articles, coding practice, mentorship, rankings, and AI assistance. Built with clean architecture, Firebase backend, and designed to scale to 100K+ users.

## 🚀 Features

### Core Features
- **📚 Articles System**: Markdown-based articles with syntax highlighting, categories, and engagement features
- **💻 Coding Practice**: Multi-language code editor with execution and verdict system
- **🤝 Mentorship**: Mentor profiles, session booking, and ratings
- **🏆 Gamification**: XP system, leaderboards, achievements, and daily streaks
- **🤖 AI Chat Bot**: Context-aware AI assistant for learning support
- **👥 User Profiles**: Public profiles with solved problems and achievements
- **🛡️ Admin Dashboard**: Content moderation, user management, and analytics

### Technical Features
- **Clean Architecture**: Feature-first structure with domain/data/presentation layers
- **State Management**: Riverpod for type-safe, reactive state management
- **Firebase Backend**: Auth, Firestore, Functions, Storage, and more
- **Role-Based Access**: Student, Mentor, and Admin roles with custom claims
- **Offline Support**: Firestore offline persistence
- **Responsive UI**: Material 3 design, works on Web and Mobile

## 📋 Tech Stack

### Frontend
- **Flutter** (Latest stable)
- **Dart** (3.8.1+, null-safety)
- **Riverpod** (State management)
- **Material 3** (UI design)

### Backend
- **Firebase Auth** (Authentication)
- **Cloud Firestore** (Database)
- **Cloud Functions** (Business logic)
- **Firebase Storage** (File storage)
- **Firebase Hosting** (Web deployment)

### External Services
- **AI Service** (OpenAI/Gemini for chat)
- **Code Execution** (Judge0 or custom sandbox)

## 📁 Project Structure

```
lib/
├── core/                    # Core utilities and infrastructure
│   ├── constants/          # App constants and Firestore paths
│   ├── error/              # Error handling (exceptions, failures)
│   ├── network/            # Firebase clients
│   ├── theme/              # App theme and colors
│   └── utils/              # Validators, extensions
│
├── features/               # Feature modules (clean architecture)
│   ├── auth/              # Authentication
│   ├── articles/           # Article system
│   ├── coding/            # Coding practice platform
│   ├── mentor/            # Mentorship module
│   ├── profile/           # User profiles
│   ├── admin/             # Admin dashboard
│   └── ai_chat/           # AI chat bot
│
└── main.dart              # App entry point

docs/                      # Documentation
├── ARCHITECTURE.md        # System architecture
├── DATABASE_SCHEMA.md     # Firestore schema
├── FIRESTORE_RULES.md     # Security rules
├── ROADMAP.md            # Development roadmap
└── PERFORMANCE_STRATEGY.md # Performance guide
```

## 🏗️ Architecture

This project follows **Clean Architecture** principles with a feature-first structure:

- **Presentation Layer**: UI, widgets, Riverpod providers
- **Domain Layer**: Entities, use cases, repository interfaces
- **Data Layer**: Repository implementations, data sources, models

See [ARCHITECTURE.md](docs/ARCHITECTURE.md) for detailed architecture documentation.

## 🚦 Getting Started

### Prerequisites
- Flutter SDK (3.8.1+)
- Dart SDK (3.8.1+)
- Firebase account
- Node.js (for Cloud Functions)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/tsttyy/mentor_app.git
   cd mentor_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase**
   ```bash
   # Install Firebase CLI
   npm install -g firebase-tools
   
   # Login to Firebase
   firebase login
   
   # Configure Firebase (if not already done)
   flutterfire configure
   ```

4. **Deploy Firestore rules**
   ```bash
   firebase deploy --only firestore:rules
   ```

5. **Set up environment variables**
   ```bash
   # Create .env file in root directory
   OPENAI_API_KEY=your_api_key_here
   # or
   GEMINI_API_KEY=your_api_key_here
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

## 📚 Documentation

Comprehensive documentation is available in the `docs/` directory:

- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)**: Complete system architecture, design decisions, and folder structure
- **[DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md)**: Firestore database schema with all collections and fields
- **[FIRESTORE_RULES.md](docs/FIRESTORE_RULES.md)**: Security rules for role-based access control
- **[ROADMAP.md](docs/ROADMAP.md)**: 16-week development roadmap with phases
- **[PERFORMANCE_STRATEGY.md](docs/PERFORMANCE_STRATEGY.md)**: Performance optimization and scalability guide
- **[IMPLEMENTATION_SUMMARY.md](docs/IMPLEMENTATION_SUMMARY.md)**: Quick reference and implementation summary

## 🔐 Security

- **Firestore Security Rules**: Role-based access control (see `docs/FIRESTORE_RULES.md`)
- **Custom Claims**: User roles managed via Firebase Auth custom claims
- **Input Validation**: All inputs validated on client and server
- **Code Execution**: Sandboxed environment with rate limiting
- **Rate Limiting**: Per-user submission limits

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test.dart

# Run integration tests
flutter test integration_test/
```

## 📊 Database Schema

The Firestore database includes:

- **users**: User profiles with roles and gamification data
- **articles**: Learning articles with markdown content
- **problems**: Coding practice problems
- **submissions**: Code submissions and results
- **mentors**: Mentor profiles
- **mentorSessions**: Booking sessions
- **achievements**: User achievements and badges
- **leaderboard**: Global rankings

See [DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md) for complete schema.

## 🚀 Deployment

### Web
```bash
flutter build web
firebase deploy --only hosting
```

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 📈 Roadmap

See [ROADMAP.md](docs/ROADMAP.md) for the complete 16-week development plan:

- **MVP (Weeks 1-4)**: Core platform with articles and AI chat
- **Phase 2 (Weeks 5-8)**: Coding practice platform
- **Phase 3 (Weeks 9-12)**: Gamification and social features
- **Phase 4 (Weeks 13-14)**: Admin tools and moderation
- **Phase 5 (Weeks 15-16)**: Optimization and scaling

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License.

## 👨‍💻 Author

Built as a production-grade learning platform transformation project.

## 🙏 Acknowledgments

- Inspired by GeeksforGeeks
- Built with Flutter and Firebase
- Clean Architecture principles
- Riverpod for state management

---

**Note**: This is a production-grade architecture designed for scale. Refer to the documentation for detailed implementation guidelines.
=======
# Mentor-app
Mentor app
>>>>>>> b958e338423376e67bc0f4b9ce698044d62487f9
