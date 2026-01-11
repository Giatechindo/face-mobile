# 🏗️ ARCHITECTURE - FaceLock Attendance System

## 📋 Table of Contents

1. [System Overview](#system-overview)
2. [Technology Stack](#technology-stack)
3. [Project Structure](#project-structure)
4. [Architecture Diagrams](#architecture-diagrams)
5. [Data Flow](#data-flow)
6. [API Endpoints](#api-endpoints)
7. [Database Schema](#database-schema)
8. [State Management](#state-management)

---

## 🎯 System Overview

FaceLock is a face recognition-based attendance system consisting of:

```
┌─────────────────────────────────────────────────────────────────┐
│                    FACELOCK ATTENDANCE SYSTEM                   │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   ┌─────────────────┐         ┌─────────────────────────────┐  │
│   │                 │         │                             │  │
│   │  Flutter Mobile │ ◄─────► │   FastAPI Backend           │  │
│   │  (facelock_     │   REST  │   (facelock_backend)        │  │
│   │   mobile)       │   API   │                             │  │
│   │                 │         │   ┌───────────────────┐     │  │
│   └─────────────────┘         │   │    DeepFace       │     │  │
│                               │   │  (Face Recognition)│    │  │
│                               │   └───────────────────┘     │  │
│                               │                             │  │
│                               │   ┌───────────────────┐     │  │
│                               │   │    SQLite/        │     │  │
│                               │   │    PostgreSQL     │     │  │
│                               │   └───────────────────┘     │  │
│                               └─────────────────────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🔧 Technology Stack

### Backend (`facelock_backend/`)

| Component        | Technology                       |
| ---------------- | -------------------------------- |
| Framework        | FastAPI (Python 3.10+)           |
| ORM              | SQLAlchemy 2.0                   |
| Database         | SQLite (dev) / PostgreSQL (prod) |
| Face Recognition | DeepFace (Facenet512)            |
| Migration        | Alembic                          |
| Validation       | Pydantic                         |
| Server           | Uvicorn                          |

### Frontend (`facelock_mobile/`)

| Component        | Technology         |
| ---------------- | ------------------ |
| Framework        | Flutter 3.x (Dart) |
| State Management | Riverpod           |
| Navigation       | GoRouter           |
| HTTP Client      | Dio                |
| Camera           | camera plugin      |
| Storage          | SharedPreferences  |
| Location         | Geolocator         |

---

## 📁 Project Structure

### Backend Structure

```
facelock_backend/
├── app/
│   ├── api/
│   │   └── v1/
│   │       ├── endpoints/
│   │       │   ├── attendance.py    # Clock-in/out endpoints
│   │       │   ├── users.py         # Employee & face endpoints
│   │       │   └── auth.py          # Auth endpoints (placeholder)
│   │       └── __init__.py          # API router
│   │
│   ├── core/
│   │   ├── config.py               # Settings & env vars
│   │   ├── database.py             # DB connection
│   │   └── security.py             # Security utils
│   │
│   ├── models/
│   │   └── models.py               # SQLAlchemy models
│   │
│   ├── schemas/
│   │   └── schemas.py              # Pydantic schemas
│   │
│   ├── services/
│   │   └── face_service.py         # Face recognition logic
│   │
│   ├── middleware/
│   │   └── rate_limit.py           # Rate limiting
│   │
│   └── main.py                     # App entry point
│
├── alembic/                        # DB migrations
├── uploads/                        # Face images storage
├── .env                           # Environment config
└── requirements.txt
```

### Frontend Structure

```
facelock_mobile/
├── lib/
│   ├── core/
│   │   ├── providers/
│   │   │   └── auth_provider.dart       # Auth & attendance state
│   │   │
│   │   ├── router/
│   │   │   └── app_router.dart          # Navigation routes
│   │   │
│   │   ├── services/
│   │   │   ├── api_service.dart         # API client
│   │   │   ├── location_service.dart    # GPS service
│   │   │   └── storage_service.dart     # Local storage
│   │   │
│   │   ├── theme/
│   │   │   └── app_theme.dart           # Colors, spacing, etc
│   │   │
│   │   └── widgets/
│   │       ├── skeleton_loader.dart     # Loading skeletons
│   │       └── empty_state.dart         # Empty state component
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   └── presentation/screens/
│   │   │       ├── splash_screen.dart
│   │   │       ├── login_screen.dart
│   │   │       ├── face_capture_screen.dart
│   │   │       └── employee_select_screen.dart
│   │   │
│   │   ├── attendance/
│   │   │   └── presentation/screens/
│   │   │       ├── home_screen.dart
│   │   │       └── history_screen.dart
│   │   │
│   │   └── profile/
│   │       └── presentation/screens/
│   │           └── profile_screen.dart
│   │
│   └── main.dart                        # App entry point
│
├── pubspec.yaml
└── README.md
```

---

## 📊 Architecture Diagrams

### User Authentication Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                     AUTHENTICATION FLOW                         │
└─────────────────────────────────────────────────────────────────┘

    ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
    │  Splash  │ ──► │  Check   │ ──► │  Logged  │ ──► │   Home   │
    │  Screen  │     │  Storage │     │    In?   │     │  Screen  │
    └──────────┘     └──────────┘     └────┬─────┘     └──────────┘
                                           │
                                           │ NO
                                           ▼
                                     ┌──────────┐
                                     │  Login   │
                                     │  Screen  │
                                     └────┬─────┘
                                          │
                          ┌───────────────┼───────────────┐
                          │               │               │
                          ▼               ▼               ▼
                    ┌──────────┐   ┌──────────┐   ┌──────────┐
                    │  Face    │   │  Login   │   │  Clock   │
                    │  Scan    │   │  with ID │   │   In     │
                    └────┬─────┘   └────┬─────┘   └────┬─────┘
                         │              │              │
                         └──────────────┴──────────────┘
                                        │
                                        ▼
                                  ┌──────────┐
                                  │  Verify  │
                                  │   Face   │
                                  └────┬─────┘
                                       │
                              ┌────────┴────────┐
                              │                 │
                              ▼                 ▼
                        ┌──────────┐     ┌──────────┐
                        │  Success │     │  Failed  │
                        │          │     │          │
                        │  Set     │     │  Show    │
                        │  Auth    │     │  Error   │
                        │  State   │     │          │
                        └────┬─────┘     └──────────┘
                             │
                             ▼
                       ┌──────────┐
                       │   Home   │
                       │  Screen  │
                       └──────────┘
```

### Clock-In/Out Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                     CLOCK-IN/OUT FLOW                           │
└─────────────────────────────────────────────────────────────────┘

    Home Screen                    Backend
         │                            │
         │  Tap Clock-In Button       │
         │                            │
         ▼                            │
    ┌──────────┐                      │
    │  Face    │                      │
    │  Capture │                      │
    │  Screen  │                      │
    └────┬─────┘                      │
         │                            │
         │  1. Get GPS Location       │
         │                            │
         │  2. Capture Face Image     │
         │                            │
         │  3. POST /clock-in ────────┼─────────────────┐
         │     - image                │                 │
         │     - lat/lon              │                 ▼
         │     - require_smile        │          ┌──────────────┐
         │                            │          │  Liveness    │
         │                            │          │  Check       │
         │                            │          └──────┬───────┘
         │                            │                 │
         │                            │                 ▼
         │                            │          ┌──────────────┐
         │                            │          │  Smile       │
         │                            │          │  Detection   │
         │                            │          └──────┬───────┘
         │                            │                 │
         │                            │                 ▼
         │                            │          ┌──────────────┐
         │                            │          │  Face        │
         │                            │          │  Matching    │
         │                            │          └──────┬───────┘
         │                            │                 │
         │                            │                 ▼
         │                            │          ┌──────────────┐
         │                            │          │  Check       │
         │                            │          │  Already     │
         │                            │          │  Clocked In  │
         │                            │          └──────┬───────┘
         │                            │                 │
         │  4. Response ◄─────────────┼─────────────────┘
         │     - success              │
         │     - employee_name        │
         │     - clock_in_time        │
         │     - is_late              │
         │                            │
         ▼                            │
    ┌──────────┐                      │
    │  Update  │                      │
    │  State   │                      │
    │  Persist │                      │
    └────┬─────┘                      │
         │                            │
         ▼                            │
    ┌──────────┐                      │
    │   Home   │                      │
    │  Screen  │                      │
    │ (Updated)│                      │
    └──────────┘                      │
```

### State Persistence Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    STATE PERSISTENCE FLOW                       │
└─────────────────────────────────────────────────────────────────┘

    ┌──────────────────────────────────────────────────────────┐
    │                    STORAGE SERVICE                        │
    │                  (SharedPreferences)                      │
    │                                                           │
    │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐       │
    │  │ employee_id │  │ check_in_   │  │ last_check_ │       │
    │  │ employee_   │  │    time     │  │   in_date   │       │
    │  │   name      │  │ check_out_  │  │             │       │
    │  │             │  │    time     │  │             │       │
    │  └─────────────┘  └─────────────┘  └─────────────┘       │
    └──────────────────────────────────────────────────────────┘
                              │
                              │
    ┌─────────────────────────┼─────────────────────────┐
    │                         │                         │
    ▼                         ▼                         ▼
┌──────────┐           ┌──────────┐             ┌──────────┐
│  Login   │           │ Clock-In │             │  Splash  │
│ Success  │           │ Success  │             │  Screen  │
│          │           │          │             │          │
│ WRITE:   │           │ WRITE:   │             │ READ:    │
│ - emp_id │           │ - time   │             │ - emp_id │
│ - name   │           │ - date   │             │ - times  │
└──────────┘           └──────────┘             └────┬─────┘
                                                     │
                                          ┌──────────┴──────────┐
                                          │                     │
                                          ▼                     ▼
                                    ┌──────────┐         ┌──────────┐
                                    │ isNewDay │         │ Restore  │
                                    │    ?     │         │  State   │
                                    └────┬─────┘         └──────────┘
                                         │
                                    YES  │
                                         ▼
                                    ┌──────────┐
                                    │ Clear    │
                                    │ Attend.  │
                                    └──────────┘
```

---

## 🔀 Data Flow

### Face Registration

```
Mobile                          Backend                         Storage
   │                               │                               │
   │  POST /register-face          │                               │
   │  - employee_id                │                               │
   │  - face_image ───────────────►│                               │
   │                               │──► Liveness Check             │
   │                               │                               │
   │                               │──► Face Detection             │
   │                               │                               │
   │                               │──► Duplicate Check            │
   │                               │                               │
   │                               │──► Extract Embedding          │
   │                               │                               │
   │                               │──► Store Embedding ──────────►│
   │                               │                               │
   │  ◄──────────────── Response   │                               │
   │                               │                               │
```

### Face Verification

```
Mobile                          Backend                         Database
   │                               │                               │
   │  POST /verify-face            │                               │
   │  - face_image ───────────────►│                               │
   │                               │──► Liveness Check             │
   │                               │                               │
   │                               │──► Extract Embedding          │
   │                               │                               │
   │                               │──► Get All Embeddings ◄──────│
   │                               │                               │
   │                               │──► Compare (Cosine Sim)       │
   │                               │                               │
   │                               │──► Find Best Match            │
   │                               │                               │
   │  ◄──────────────── Response   │                               │
   │  - verified                   │                               │
   │  - employee_id                │                               │
   │  - confidence                 │                               │
```

---

## 🌐 API Endpoints

### Users & Face

| Method | Endpoint                      | Description        |
| ------ | ----------------------------- | ------------------ |
| GET    | `/api/v1/users/`              | List all employees |
| POST   | `/api/v1/users/`              | Create employee    |
| GET    | `/api/v1/users/{id}`          | Get employee by ID |
| DELETE | `/api/v1/users/{id}`          | Delete employee    |
| POST   | `/api/v1/users/register-face` | Register face      |
| POST   | `/api/v1/users/verify-face`   | Verify face        |

### Attendance

| Method | Endpoint                          | Description         |
| ------ | --------------------------------- | ------------------- |
| POST   | `/api/v1/attendance/clock-in`     | Clock in with face  |
| POST   | `/api/v1/attendance/clock-out`    | Clock out with face |
| GET    | `/api/v1/attendance/history/{id}` | Get history         |
| GET    | `/api/v1/attendance/today`        | Today's summary     |
| GET    | `/api/v1/attendance/status/{id}`  | Today's status      |

---

## 🗄️ Database Schema

```
┌─────────────────────┐       ┌─────────────────────┐
│     employees       │       │    face_encodings   │
├─────────────────────┤       ├─────────────────────┤
│ id (PK)             │◄──┐   │ id (PK)             │
│ employee_id (UK)    │   │   │ employee_id (FK) ───┼──►
│ full_name           │   │   │ encoding (JSON)     │
│ email               │   │   │ image_path          │
│ department          │   │   │ created_at          │
│ position            │   └───┤                     │
│ is_active           │       └─────────────────────┘
│ created_at          │
│ updated_at          │       ┌─────────────────────┐
└─────────────────────┘       │    attendances      │
         │                    ├─────────────────────┤
         │                    │ id (PK)             │
         │                    │ employee_id (FK) ───┼──►
         └───────────────────►│ clock_in            │
                              │ clock_out           │
                              │ clock_in_image      │
                              │ clock_out_image     │
                              │ clock_in_location   │
                              │ clock_out_location  │
                              │ clock_in_confidence │
                              │ clock_out_confidence│
                              │ is_late             │
                              │ total_hours         │
                              │ created_at          │
                              └─────────────────────┘
```

---

## 📦 State Management

### Riverpod Providers

```dart
// Auth State
authProvider              // AuthNotifier -> AuthState
currentEmployeeNameProvider // String
currentEmployeeIdProvider   // String?

// Attendance State
checkInTimeProvider       // DateTime?
checkOutTimeProvider      // DateTime?
```

### Provider Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    RIVERPOD PROVIDERS                           │
└─────────────────────────────────────────────────────────────────┘

    ┌───────────────────┐
    │   authProvider    │
    │   (StateNotifier) │
    │                   │
    │   - AuthState     │
    │     - employee    │
    │     - isLoggedIn  │
    │     - isLoading   │
    │     - error       │
    └────────┬──────────┘
             │
             │ derives
             ▼
    ┌────────────────────────────────────────┐
    │                                        │
    ▼                                        ▼
┌───────────────────┐          ┌───────────────────┐
│ currentEmployee   │          │ currentEmployee   │
│   NameProvider    │          │   IdProvider      │
│                   │          │                   │
│   returns: String │          │   returns: String?│
└───────────────────┘          └───────────────────┘


    ┌───────────────────┐          ┌───────────────────┐
    │ checkInTime       │          │ checkOutTime      │
    │   Provider        │          │   Provider        │
    │                   │          │                   │
    │ returns: DateTime?│          │ returns: DateTime?│
    └───────────────────┘          └───────────────────┘
```

---

## 🔐 Security Considerations

### Current Implementation

- ✅ Anti-spoofing (liveness detection)
- ✅ Rate limiting middleware
- ✅ CORS configuration
- ✅ Input validation (Pydantic)
- ✅ SQL injection prevention (SQLAlchemy)

### Recommended Improvements

- ⬜ JWT authentication for API
- ⬜ HTTPS enforcement
- ⬜ Secure storage for face embeddings
- ⬜ API key rotation
- ⬜ Audit logging

---

## 🚀 Deployment

### Development

```bash
# Backend
cd facelock_backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload

# Frontend
cd facelock_mobile
flutter pub get
flutter run -d chrome
```

### Production

```bash
# Backend with Docker
docker-compose up -d

# Flutter build
flutter build apk --release
flutter build ios --release
```

---

_Last updated: 2026-01-11_
