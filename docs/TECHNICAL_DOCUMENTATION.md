# CURIE AI - Technical Documentation

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Target Audience:** Software Engineers, Investors, Stakeholders

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [System Architecture](#2-system-architecture)
3. [Technology Stack](#3-technology-stack)
4. [Feature Specifications](#4-feature-specifications)
5. [Data Architecture](#5-data-architecture)
6. [Security Implementation](#6-security-implementation)
7. [API Integration](#7-api-integration)
8. [Development Guidelines](#8-development-guidelines)
9. [Deployment Strategy](#9-deployment-strategy)
10. [Future Roadmap](#10-future-roadmap)
11. [Glossary](#11-glossary)

---

## 1. Executive Summary

### 1.1 Project Overview

CURIE AI is an AI-powered medical report analysis application designed to help users understand their medical documents. The application uses Google's Gemini 1.5 Flash AI model to analyze medical images and provide easy-to-understand summaries.

### 1.2 Business Value

| Metric | Value |
|--------|-------|
| Target Users | General public, patients, caregivers |
| Platforms | Web, Android, iOS |
| Primary Function | Medical document analysis |
| AI Model | Gemini 1.5 Flash |
| Data Storage | Firebase Cloud |

### 1.3 Key Differentiators

- **AI-Powered Analysis**: Leverages state-of-the-art Gemini AI for accurate medical document interpretation
- **Cross-Platform**: Single codebase for Web, Android, and iOS
- **Privacy-First**: User data is encrypted and stored securely
- **Interactive Q&A**: Users can ask follow-up questions about their reports

---

## 2. System Architecture

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         CURIE AI Application                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐ │
│  │   Auth      │  │    Scan     │  │   Records   │  │   Profile   │ │
│  │  Feature    │  │   Feature   │  │   Feature   │  │   Feature   │ │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘ │
│         │                │                │                │         │
│  ┌──────┴────────────────┴────────────────┴────────────────┴──────┐ │
│  │                     Core Layer                                  │ │
│  │  (Constants, Errors, Network, Theme, Utils, Widgets)           │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                       │
└───────────────────────────────┬───────────────────────────────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        │                       │                       │
        ▼                       ▼                       ▼
┌───────────────┐       ┌───────────────┐       ┌───────────────┐
│   Firebase    │       │   Gemini AI   │       │   Firebase    │
│     Auth      │       │   1.5 Flash   │       │   Firestore   │
└───────────────┘       └───────────────┘       └───────────────┘
                                                        │
                                                        ▼
                                                ┌───────────────┐
                                                │   Firebase    │
                                                │   Storage     │
                                                └───────────────┘
```

### 2.2 Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────────────┐
│                     Presentation Layer                           │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │  Screens (UI)  │  Providers (Riverpod)  │  Widgets          ││
│  └─────────────────────────────────────────────────────────────┘│
├─────────────────────────────────────────────────────────────────┤
│                       Domain Layer                               │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │  Entities  │  Repository Interfaces  │  Use Cases           ││
│  └─────────────────────────────────────────────────────────────┘│
├─────────────────────────────────────────────────────────────────┤
│                        Data Layer                                │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │  Models  │  Repository Implementations  │  Data Sources     ││
│  └─────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

### 2.3 Feature Module Structure

Each feature follows this consistent structure:

```
feature/
├── data/
│   ├── datasources/     # Remote/Local data sources
│   ├── models/          # Data transfer objects
│   └── repositories/    # Repository implementations
├── domain/
│   ├── entities/        # Business entities
│   └── repositories/    # Repository interfaces
└── presentation/
    ├── providers/       # Riverpod state management
    └── screens/         # UI components
```

---

## 3. Technology Stack

### 3.1 Frontend Technologies

| Technology | Version | Purpose |
|------------|---------|---------|
| Flutter | 3.19+ | Cross-platform UI framework |
| Dart | 3.3+ | Programming language |
| Riverpod | 2.6.1 | State management |
| GoRouter | 14.8.1 | Navigation |
| Material Design 3 | - | UI design system |

### 3.2 Backend Services

| Service | Purpose |
|---------|---------|
| Firebase Auth | User authentication |
| Cloud Firestore | NoSQL database |
| Firebase Storage | File storage |
| Gemini 1.5 Flash | AI analysis |

### 3.3 Key Dependencies

```yaml
# State Management
flutter_riverpod: ^2.6.1

# Navigation
go_router: ^14.8.1

# Firebase
firebase_core: ^3.15.2
firebase_auth: ^5.7.0
cloud_firestore: ^5.6.12
firebase_storage: ^12.4.10

# AI
google_generative_ai: ^0.4.7

# Media
image_picker: ^1.1.2
cached_network_image: ^3.4.1

# Utilities
dartz: ^0.10.1
equatable: ^2.0.8
flutter_dotenv: ^5.2.1
```

---

## 4. Feature Specifications

### 4.1 Authentication Feature

**Capabilities:**
- Email/Password registration and login
- Google Sign-In
- Password reset
- Session management

**Flow Diagram:**
```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐
│  Login  │────▶│ Validate│────▶│Firebase │────▶│  Home   │
│ Screen  │     │  Input  │     │  Auth   │     │ Screen  │
└─────────┘     └─────────┘     └─────────┘     └─────────┘
     │                               │
     │                               ▼
     │                         ┌─────────┐
     └────────────────────────▶│  Error  │
                               │ Handler │
                               └─────────┘
```

### 4.2 Scan Feature (AI Analysis)

**Capabilities:**
- Camera capture
- Gallery selection
- AI-powered analysis
- Result storage

**Analysis Flow:**
```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐
│ Select  │────▶│ Upload  │────▶│ Gemini  │────▶│  Save   │
│  Image  │     │ Storage │     │   AI    │     │ Record  │
└─────────┘     └─────────┘     └─────────┘     └─────────┘
                                     │
                                     ▼
                               ┌─────────┐
                               │ Display │
                               │ Result  │
                               └─────────┘
```

### 4.3 Records Feature

**Capabilities:**
- Timeline view
- Search and filter
- Record details
- Delete functionality

### 4.4 Profile Feature

**Capabilities:**
- View profile
- Edit display name
- Sign out
- App information

---

## 5. Data Architecture

### 5.1 Firestore Schema

```
firestore/
├── users/
│   └── {userId}/
│       ├── email: string
│       ├── displayName: string?
│       ├── photoUrl: string?
│       ├── createdAt: timestamp
│       ├── updatedAt: timestamp
│       └── records/
│           └── {recordId}/
│               ├── summary: string
│               ├── imageUrl: string?
│               ├── type: string
│               ├── documentType: string?
│               ├── createdAt: timestamp
│               └── updatedAt: timestamp?
```

### 5.2 Storage Structure

```
storage/
├── medical_images/
│   └── {userId}/
│       └── {imageId}.{ext}
└── profile_pictures/
    └── {userId}/
        └── {fileName}.{ext}
```

### 5.3 Entity Definitions

**UserEntity:**
```dart
class UserEntity {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime? createdAt;
}
```

**MedicalRecordEntity:**
```dart
class MedicalRecordEntity {
  final String id;
  final String userId;
  final String summary;
  final String? imageUrl;
  final String type;
  final String? documentType;
  final DateTime createdAt;
}
```

---

## 6. Security Implementation

### 6.1 Authentication Security

- Firebase Authentication handles all auth operations
- Passwords are never stored locally
- Session tokens are securely managed
- Auto-logout on token expiration

### 6.2 Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      
      match /records/{recordId} {
        allow read, write: if request.auth.uid == userId;
      }
    }
  }
}
```

### 6.3 Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /medical_images/{userId}/{imageId} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

### 6.4 API Key Security

- API keys stored in `.env` file
- `.env` excluded from version control
- Environment-specific configurations
- Server-side validation for sensitive operations

---

## 7. API Integration

### 7.1 Gemini AI Integration

**Service Class:**
```dart
class GeminiAIService {
  Future<MedicalAnalysisResult> analyzeMedicalImage(
    Uint8List imageBytes, 
    String mimeType
  );
  
  Future<String> askFollowUp(
    String recordSummary, 
    String question
  );
}
```

**Analysis Prompt:**
The AI is configured with a specialized prompt for medical document analysis that:
1. Identifies document type
2. Extracts key findings
3. Highlights abnormal values
4. Provides patient-friendly summaries
5. Suggests follow-up actions

### 7.2 Firebase Integration

**Authentication:**
```dart
class AuthRemoteDataSource {
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(String email, String password);
  Future<UserModel?> signInWithGoogle();
  Future<void> signOut();
}
```

**Firestore:**
```dart
class RecordsRemoteDataSource {
  Future<List<MedicalRecordModel>> getRecords(String userId);
  Stream<List<MedicalRecordModel>> watchRecords(String userId);
  Future<void> deleteRecord(String userId, String recordId);
}
```

---

## 8. Development Guidelines

### 8.1 Code Organization

- Follow Clean Architecture principles
- One feature per directory
- Separate concerns between layers
- Use dependency injection

### 8.2 Naming Conventions

| Type | Convention | Example |
|------|------------|---------|
| Files | snake_case | `auth_provider.dart` |
| Classes | PascalCase | `AuthProvider` |
| Variables | camelCase | `currentUser` |
| Constants | camelCase | `appName` |
| Providers | camelCase | `authProvider` |

### 8.3 State Management

Using Riverpod for state management:
- `Provider` for dependencies
- `StateNotifierProvider` for mutable state
- `StreamProvider` for real-time data
- `FutureProvider` for async operations

### 8.4 Error Handling

```dart
// Use Either from dartz for result types
Future<Either<Failure, Success>> operation();

// Failure types
abstract class Failure {
  final String message;
}

class NetworkFailure extends Failure {}
class AuthFailure extends Failure {}
class AIFailure extends Failure {}
```

---

## 9. Deployment Strategy

### 9.1 Build Commands

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

### 9.2 Firebase Deployment

```bash
# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Storage rules
firebase deploy --only storage:rules

# Deploy web hosting
firebase deploy --only hosting
```

### 9.3 Environment Configuration

| Environment | Firebase Project | API Keys |
|-------------|------------------|----------|
| Development | curie-ai-dev | Dev keys |
| Staging | curie-ai-staging | Staging keys |
| Production | curie-ai-prod | Prod keys |

---

## 10. Future Roadmap

### Phase 2: Commerce Platform
- Pharmacy API integration
- Medicine ordering system
- Price comparison feature
- Order tracking

### Phase 3: Multi-language Support
- Myanmar language
- Thai language
- Vietnamese language
- Localization infrastructure

### Phase 4: Telemedicine
- Video consultation integration
- Doctor appointment booking
- Real-time chat with healthcare providers
- Prescription management

---

## 11. Glossary

| Term | Definition |
|------|------------|
| **MVP** | Minimum Viable Product - Basic working system |
| **RAG** | Retrieval-Augmented Generation - AI technique to reduce errors |
| **CRUD** | Create, Read, Update, Delete - Basic database operations |
| **Clean Architecture** | Software design pattern separating concerns |
| **Riverpod** | State management solution for Flutter |
| **Firestore** | NoSQL cloud database by Firebase |
| **Gemini** | Google's AI model family |

---

## Appendix A: File Structure

```
curie_ai/
├── lib/
│   ├── main.dart
│   ├── config/
│   │   ├── firebase/
│   │   │   └── firebase_options.dart
│   │   └── routes/
│   │       └── app_router.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── network/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   └── features/
│       ├── auth/
│       ├── home/
│       ├── scan/
│       ├── records/
│       └── profile/
├── firebase/
│   ├── firebase.json
│   ├── firestore.rules
│   ├── firestore.indexes.json
│   └── storage.rules
├── assets/
├── test/
├── .env
├── .env.example
├── pubspec.yaml
└── README.md
```

---

## Appendix B: Contact Information

For technical inquiries, please contact the development team.

---

*Document Version: 1.0.0*  
*Last Updated: January 2026*
