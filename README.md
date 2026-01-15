# CURIE AI - Medical Report Analysis Application

<p align="center">
  <strong>AI-Powered Medical Report Analysis for Everyone</strong>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#roadmap">Roadmap</a>
</p>

---

## 📋 Overview

CURIE AI is a cross-platform mobile application that leverages Google's Gemini 1.5 Flash AI to analyze medical documents and provide easy-to-understand summaries. Built with Flutter, it supports Web, Android, and iOS platforms.

### Key Capabilities

- 📄 **Document Scanning**: Capture or upload medical documents
- 🤖 **AI Analysis**: Powered by Gemini 1.5 Flash for accurate analysis
- 💬 **Interactive Q&A**: Ask follow-up questions about your reports
- 📱 **Cross-Platform**: Works on Web, Android, and iOS
- 🔒 **Secure Storage**: Firebase-backed secure data storage

---

## ✨ Features

### 1. Medical Document Analysis
- Scan lab reports, prescriptions, X-rays, MRI scans, and more
- AI extracts key findings and provides plain-language explanations
- Highlights abnormal values and important notes

### 2. User Timeline
- Chronological view of all medical records
- Search and filter functionality
- Organized by date with grouping

### 3. Interactive AI Chat
- Ask follow-up questions about any analysis
- Get clarifications on medical terminology
- Receive personalized health insights

### 4. Secure Authentication
- Email/password authentication
- Google Sign-In support
- Secure session management

---

## 🏗️ Architecture

CURIE AI follows **Clean Architecture** principles with a **Feature-driven** structure for maximum maintainability and scalability.

```
lib/
├── main.dart                    # Application entry point
├── config/
│   ├── firebase/               # Firebase configuration
│   └── routes/                 # App routing (GoRouter)
├── core/
│   ├── constants/              # App constants, colors, text styles
│   ├── errors/                 # Failures and exceptions
│   ├── network/                # Network utilities
│   ├── theme/                  # App theming
│   ├── utils/                  # Utility functions
│   └── widgets/                # Reusable widgets
└── features/
    ├── auth/                   # Authentication feature
    │   ├── data/
    │   │   ├── datasources/   # Remote data sources
    │   │   ├── models/        # Data models
    │   │   └── repositories/  # Repository implementations
    │   ├── domain/
    │   │   ├── entities/      # Business entities
    │   │   └── repositories/  # Repository interfaces
    │   └── presentation/
    │       ├── providers/     # Riverpod providers
    │       └── screens/       # UI screens
    ├── scan/                   # AI Scan feature
    ├── records/                # Medical records feature
    ├── home/                   # Home/Dashboard feature
    └── profile/                # User profile feature
```

### Data Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│    View     │────▶│  Provider   │────▶│ Repository  │
│  (Screen)   │◀────│ (Riverpod)  │◀────│   (Impl)    │
└─────────────┘     └─────────────┘     └─────────────┘
                                              │
                    ┌─────────────────────────┼─────────────────────────┐
                    │                         │                         │
                    ▼                         ▼                         ▼
            ┌─────────────┐           ┌─────────────┐           ┌─────────────┐
            │  Firebase   │           │   Gemini    │           │  Firebase   │
            │    Auth     │           │     AI      │           │  Firestore  │
            └─────────────┘           └─────────────┘           └─────────────┘
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.19.0 or higher
- Dart SDK 3.3.0 or higher
- Firebase CLI
- Android Studio / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/curie-ai.git
   cd curie-ai
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
   - Enable Authentication (Email/Password, Google Sign-In)
   - Create Firestore Database
   - Enable Firebase Storage
   - Download configuration files:
     - `google-services.json` → `android/app/`
     - `GoogleService-Info.plist` → `ios/Runner/`

4. **Configure Environment Variables**
   ```bash
   cp .env.example .env
   ```
   Edit `.env` and add your API keys:
   ```
   GEMINI_API_KEY=your_gemini_api_key
   FIREBASE_API_KEY=your_firebase_api_key
   FIREBASE_PROJECT_ID=your_project_id
   # ... other Firebase config
   ```

5. **Run the application**
   ```bash
   # For Android
   flutter run -d android
   
   # For iOS
   flutter run -d ios
   
   # For Web
   flutter run -d chrome
   ```

### Firebase Security Rules

Deploy the security rules:
```bash
cd firebase
firebase deploy --only firestore:rules,storage:rules
```

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.19+ |
| **Language** | Dart 3.3+ |
| **State Management** | Riverpod 2.x |
| **Navigation** | GoRouter |
| **AI Engine** | Google Gemini 1.5 Flash |
| **Backend** | Firebase (Auth, Firestore, Storage) |
| **Architecture** | Clean Architecture (Feature-driven) |

### Key Dependencies

```yaml
dependencies:
  flutter_riverpod: ^2.6.1      # State management
  go_router: ^14.8.1            # Navigation
  firebase_core: ^3.15.2        # Firebase core
  firebase_auth: ^5.7.0         # Authentication
  cloud_firestore: ^5.6.12      # Database
  firebase_storage: ^12.4.10    # File storage
  google_generative_ai: ^0.4.7  # Gemini AI
  image_picker: ^1.1.2          # Camera/Gallery
  cached_network_image: ^3.4.1  # Image caching
  dartz: ^0.10.1                # Functional programming
```

---

## 📁 Project Structure

```
curie_ai/
├── android/                    # Android platform files
├── ios/                        # iOS platform files
├── web/                        # Web platform files
├── lib/                        # Dart source code
├── assets/                     # Static assets
│   ├── images/
│   ├── icons/
│   └── animations/
├── firebase/                   # Firebase configuration
│   ├── firebase.json
│   ├── firestore.rules
│   ├── firestore.indexes.json
│   └── storage.rules
├── test/                       # Unit and widget tests
├── .env                        # Environment variables
├── pubspec.yaml               # Dependencies
└── README.md                  # This file
```

---

## 🔐 Security

### Data Protection
- All user data is encrypted at rest in Firebase
- Secure authentication with Firebase Auth
- Row-level security with Firestore rules
- API keys stored in environment variables

### Firestore Rules
- Users can only access their own data
- Medical records are private to each user
- Validation rules ensure data integrity

### Storage Rules
- Max file size: 10MB
- Supported formats: JPEG, PNG, PDF
- User-specific storage paths

---

## 🗺️ Roadmap

### Phase 1 (Current) - MVP
- [x] User authentication
- [x] Medical document scanning
- [x] AI-powered analysis
- [x] Records management
- [x] Follow-up Q&A

### Phase 2 - Commerce Platform
- [ ] Pharmacy API integration
- [ ] Medicine ordering
- [ ] Price comparison

### Phase 3 - Multi-language Support
- [ ] Myanmar language
- [ ] Thai language
- [ ] Vietnamese language

### Phase 4 - Telemedicine
- [ ] Video consultations
- [ ] Doctor appointments
- [ ] Real-time chat with doctors

---

## 📊 Database Schema

### Users Collection
```javascript
users/{userId}
├── email: string
├── displayName: string?
├── photoUrl: string?
├── createdAt: timestamp
└── updatedAt: timestamp
```

### Records Subcollection
```javascript
users/{userId}/records/{recordId}
├── summary: string
├── imageUrl: string?
├── type: string ("SCAN" | "CHAT")
├── documentType: string?
├── createdAt: timestamp
└── updatedAt: timestamp?
```

---

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run with coverage
flutter test --coverage
```

---

## 📝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Google Gemini AI for powerful medical analysis
- Firebase for reliable backend infrastructure
- Flutter team for the amazing framework

---

## 📞 Support

For support, email support@curieai.com or join our community.

---

<p align="center">
  Made with ❤️ by the CURIE AI Team
</p>
