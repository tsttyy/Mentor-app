# Quick Start Guide

## 🎯 Overview

This guide will help you get started with the Mentor App transformation project. Follow these steps to set up your development environment and begin implementation.

## 📋 Prerequisites Checklist

- [ ] Flutter SDK 3.8.1+ installed
- [ ] Dart SDK 3.8.1+ installed
- [ ] Firebase account created
- [ ] Firebase project set up
- [ ] Node.js installed (for Cloud Functions)
- [ ] Git repository cloned

## 🚀 Step-by-Step Setup

### 1. Install Dependencies

```bash
# Install Flutter dependencies
flutter pub get

# Install Firebase CLI (if not already installed)
npm install -g firebase-tools
```

### 2. Firebase Configuration

```bash
# Login to Firebase
firebase login

# Initialize Firebase in your project (if not already done)
firebase init

# Select:
# - Firestore
# - Functions
# - Hosting
# - Storage
```

### 3. Configure Firebase for Flutter

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure

# This will:
# - Detect your Firebase projects
# - Generate firebase_options.dart
# - Configure for all platforms
```

### 4. Set Up Firestore

#### 4.1 Deploy Security Rules

```bash
# Copy rules from docs/FIRESTORE_RULES.md to firestore.rules
# Then deploy:
firebase deploy --only firestore:rules
```

#### 4.2 Create Indexes

Go to Firebase Console → Firestore → Indexes and create:

**Articles Collection:**
- `category` + `status` + `publishedAt` (descending)
- `authorId` + `createdAt` (descending)
- `status` + `publishedAt` (descending)

**Submissions Collection:**
- `userId` + `submittedAt` (descending)
- `problemId` + `submittedAt` (descending)
- `userId` + `problemId` + `verdict` (composite)

**Users Collection:**
- `xp` (descending)
- `role` + `xp` (composite, descending)
- `problemsSolved` (descending)

See `docs/DATABASE_SCHEMA.md` for complete index list.

### 5. Set Up Cloud Functions

```bash
cd functions

# Install dependencies
npm install

# Deploy functions
firebase deploy --only functions

# Important functions to set up:
# - setUserRole: Set custom claims for user roles
# - updateLeaderboard: Update leaderboard rankings
# - processSubmission: Handle code execution
```

### 6. Environment Variables

Create a `.env` file in the root directory:

```env
# AI Service (choose one)
OPENAI_API_KEY=your_openai_api_key
# or
GEMINI_API_KEY=your_gemini_api_key

# Code Execution Service (if using Judge0)
JUDGE0_API_KEY=your_judge0_api_key
JUDGE0_API_URL=https://judge0-api.p.rapidapi.com
```

### 7. Enable Firebase Services

In Firebase Console, enable:

- [x] Authentication
  - Email/Password
  - Google Sign-In
- [x] Cloud Firestore
- [x] Cloud Functions
- [x] Firebase Storage
- [x] Firebase Hosting
- [x] Firebase Analytics
- [x] Crashlytics

### 8. Run the App

```bash
# Run on web
flutter run -d chrome

# Run on Android
flutter run -d android

# Run on iOS
flutter run -d ios
```

## 📁 Project Structure Overview

```
lib/
├── core/                    # ✅ Created
│   ├── constants/          # App constants, Firestore paths
│   ├── error/              # Error handling
│   └── utils/              # Validators, extensions
│
├── features/               # ⏳ To be created
│   ├── auth/              # Authentication
│   ├── articles/          # Articles system
│   ├── coding/            # Coding practice
│   ├── mentor/            # Mentorship
│   ├── profile/           # User profiles
│   ├── admin/             # Admin dashboard
│   └── ai_chat/           # AI chat bot
│
└── main.dart              # ✅ Existing (needs update)
```

## 🎯 Next Steps

### Week 1: Foundation
1. ✅ Review architecture documentation
2. ✅ Set up core infrastructure (done)
3. ⏳ Create feature folder structure
4. ⏳ Create domain entities
5. ⏳ Set up Riverpod providers

### Week 2: Authentication
1. ⏳ Migrate auth to clean architecture
2. ⏳ Implement role-based access
3. ⏳ Add Google OAuth
4. ⏳ Set up custom claims

### Week 3-4: Core Features
1. ⏳ Build articles system
2. ⏳ Implement AI chat
3. ⏳ Create user profiles

## 🔧 Common Issues & Solutions

### Issue: Firebase not initialized
**Solution**: Run `flutterfire configure`

### Issue: Firestore rules deployment fails
**Solution**: Check `firestore.rules` syntax, ensure you're logged in

### Issue: Dependencies conflict
**Solution**: Run `flutter pub get --upgrade`

### Issue: Build errors
**Solution**: Run `flutter clean && flutter pub get`

## 📚 Key Documentation Files

- **Architecture**: `docs/ARCHITECTURE.md`
- **Database**: `docs/DATABASE_SCHEMA.md`
- **Security**: `docs/FIRESTORE_RULES.md`
- **Roadmap**: `docs/ROADMAP.md`
- **Performance**: `docs/PERFORMANCE_STRATEGY.md`

## 🧪 Testing Setup

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html
```

## 🚀 Deployment Checklist

Before deploying to production:

- [ ] All Firestore indexes created
- [ ] Security rules deployed and tested
- [ ] Cloud Functions deployed
- [ ] Environment variables configured
- [ ] Error monitoring set up (Crashlytics)
- [ ] Analytics configured
- [ ] Performance monitoring enabled
- [ ] Rate limiting configured
- [ ] CDN configured for static assets
- [ ] Backup strategy in place

## 💡 Development Tips

1. **Use Firebase Emulator** for local development:
   ```bash
   firebase emulators:start
   ```

2. **Enable Offline Persistence** in Firestore for better UX

3. **Use Riverpod DevTools** for state debugging:
   ```bash
   flutter pub global activate riverpod_devtools
   ```

4. **Profile Performance** regularly:
   ```bash
   flutter run --profile
   ```

5. **Monitor Firestore Usage** in Firebase Console

## 🆘 Getting Help

- Check documentation in `docs/` directory
- Review architecture decisions in `docs/ARCHITECTURE.md`
- Check Firebase documentation
- Review Flutter best practices

## ✅ Verification

After setup, verify:

1. ✅ App runs without errors
2. ✅ Firebase connection works
3. ✅ Firestore rules are active
4. ✅ Authentication works
5. ✅ Dependencies installed correctly

---

**Ready to start building!** 🚀

Refer to `docs/ROADMAP.md` for the complete development plan.
