import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/face_capture_screen.dart';
import '../../features/auth/presentation/screens/employee_select_screen.dart';
import '../../features/attendance/presentation/screens/home_screen.dart';
import '../../features/attendance/presentation/screens/history_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

part 'app_router.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      // Profile page
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      // Employee selection for registration
      GoRoute(
        path: '/employees',
        builder: (context, state) => const EmployeeSelectScreen(),
      ),
      // Face registration with employee ID
      GoRoute(
        path: '/register-face/:employeeId',
        builder: (context, state) {
          final employeeId = state.pathParameters['employeeId']!;
          return FaceCaptureScreen(
            mode: 'register',
            employeeId: employeeId,
          );
        },
      ),
      // Face verification (no specific employee)
      GoRoute(
        path: '/verify-face',
        builder: (context, state) => const FaceCaptureScreen(
          mode: 'verify',
        ),
      ),
      // Clock in with face
      GoRoute(
        path: '/clock-in',
        builder: (context, state) => const FaceCaptureScreen(
          mode: 'clock-in',
        ),
      ),
      GoRoute(
        path: '/clock-out',
        builder: (context, state) => const FaceCaptureScreen(
          mode: 'clock-out',
        ),
      ),
      GoRoute(
        path: '/attendance-history',
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
  );
}


