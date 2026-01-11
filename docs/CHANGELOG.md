# 📋 CHANGELOG - FaceLock Attendance System

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [1.1.0] - 2026-01-11

### 🔧 Backend Bug Fixes

- **Fixed** `/attendance/status/{employee_id}` endpoint
  - Changed non-existent `Attendance.date` column to proper `clock_in` datetime range filtering
  - Fixed response field names from `clock_in_time` to `clock_in.isoformat()`
  - Fixed response field names from `clock_out_time` to `clock_out.isoformat()`

### 🔐 Login Flow Improvements

- **Fixed** Login screen no longer bypasses face verification
- **Added** "Login with ID" dialog for manual employee login fallback
- **Added** Haptic feedback on login actions
- **Updated** Face verification mode now sets auth state and navigates to home

### 👤 Profile Page (New Feature)

- **Added** Complete profile screen with:
  - Employee info card (department, position, email)
  - Attendance statistics (total days, on-time, late count)
  - Face registration status indicator
  - Recent attendance preview (last 5 records)
  - Action buttons (re-register face, view history, logout)
- **Added** `/profile` route
- **Updated** Home screen avatar is now clickable → navigates to profile

### 📍 Location Feature

- **Added** `LocationService` with:
  - Permission handling
  - Get current position
  - Distance calculation
  - Radius checking
  - Settings navigation
- **Fixed** Location button on home screen now shows location dialog
- **Updated** Clock-in/out now sends GPS coordinates to backend
- **Added** "📍 Location recorded" indicator on successful clock-in/out

### 🎨 UI/UX Polish

- **Added** `AppColors` class with centralized color palette
- **Added** `AppSpacing` class for consistent spacing values
- **Added** `AppRadius` class for border radius presets
- **Added** `AppShadows` class for box shadow presets
- **Added** `SkeletonLoader` widgets for loading states:
  - `SkeletonLoader` (basic)
  - `SkeletonCircle` (for avatars)
  - `SkeletonCard` (for list items)
  - `SkeletonHistoryItem` (for attendance history)
- **Added** `EmptyState` widget with factory constructors:
  - `EmptyState.noHistory()`
  - `EmptyState.noEmployees()`
  - `EmptyState.error()`
  - `EmptyState.noConnection()`
- **Added** Pull-to-refresh on history screen
- **Added** Haptic feedback on main actions
- **Updated** History screen uses skeleton loader and animated empty state

### 💾 State Management Improvements

- **Added** `StorageService` for persistent state using SharedPreferences:
  - Employee ID & name persistence
  - Check-in/out time persistence
  - New day detection for auto-reset
- **Updated** Auth provider to persist/restore from storage
- **Updated** Splash screen to restore state and auto-navigate
- **Updated** Main.dart to initialize storage before app start
- **Added** Auto-clear attendance data on new day
- **Added** Clear storage on logout

---

## [1.0.0] - 2026-01-10

### Initial Release

- Face recognition attendance system with DeepFace
- Employee management (CRUD)
- Face registration with:
  - Anti-spoofing (liveness detection)
  - Duplicate face check
- Face verification
- Clock-in/out with face verification
- Active liveness check (smile detection)
- Attendance history
- Location tracking (lat/lon storage)
- Late detection (after 9:00 AM)
- Mobile app with Flutter
- Clean architecture with Riverpod

---

## 🗓️ Planned Features

### v1.2.0 (Upcoming)

- [ ] JWT Authentication for API security
- [ ] Admin web dashboard
- [ ] Report generation (PDF/Excel)
- [ ] Push notifications (clock-out reminder)
- [ ] Geo-fencing (office radius validation)

### v1.3.0 (Future)

- [ ] Multiple office locations support
- [ ] Shift management
- [ ] Leave/permission request
- [ ] Overtime tracking
- [ ] Biometric fallback (PIN/Fingerprint)
- [ ] Multi-language support

---

## 📝 Notes

### Breaking Changes

- None in this release

### Migration Guide

- Run `flutter pub get` to install new dependencies
- Restart the app to initialize storage service

### Known Issues

- Camera may not work on some web browsers (use Chrome)
- Location permission dialog may not appear on web (works on mobile)
