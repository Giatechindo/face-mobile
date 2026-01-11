import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

/// Auth state to track logged in user
class AuthState {
  final Employee? currentEmployee;
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.currentEmployee,
    this.isLoggedIn = false,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    Employee? currentEmployee,
    bool? isLoggedIn,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      currentEmployee: currentEmployee ?? this.currentEmployee,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Auth notifier to manage authentication state
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  /// Restore auth state from storage
  Future<void> restoreFromStorage() async {
    final employeeId = storageService.getEmployeeId();
    final employeeName = storageService.getEmployeeName();
    
    if (employeeId != null && employeeName != null) {
      state = state.copyWith(
        currentEmployee: Employee(
          id: '',  // UUID not needed for restored session
          employeeId: employeeId,
          fullName: employeeName,
          isActive: true,
          hasFaceRegistered: true,
        ),
        isLoggedIn: true,
      );
    }
  }

  /// Login with employee ID (for demo - skip face verification)
  Future<bool> loginWithEmployeeId(String employeeId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final employees = await faceLockApi.getEmployees();
      final employee = employees.firstWhere(
        (e) => e.employeeId == employeeId,
        orElse: () => throw Exception('Employee not found'),
      );
      
      // Persist to storage
      await storageService.setEmployeeId(employee.employeeId);
      await storageService.setEmployeeName(employee.fullName);
      
      state = state.copyWith(
        currentEmployee: employee,
        isLoggedIn: true,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Login with face verification - finds matching employee
  Future<bool> loginWithFace(FaceVerifyResult result) async {
    if (!result.verified || result.employeeId == null) {
      state = state.copyWith(
        isLoading: false,
        error: result.message,
      );
      return false;
    }

    try {
      final employees = await faceLockApi.getEmployees();
      final employee = employees.firstWhere(
        (e) => e.employeeId == result.employeeId,
        orElse: () => throw Exception('Employee not found'),
      );
      
      // Persist to storage
      await storageService.setEmployeeId(employee.employeeId);
      await storageService.setEmployeeName(employee.fullName);
      
      state = state.copyWith(
        currentEmployee: employee,
        isLoggedIn: true,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Set current employee after successful clock-in
  void setEmployee(Employee employee) async {
    await storageService.setEmployeeId(employee.employeeId);
    await storageService.setEmployeeName(employee.fullName);
    
    state = state.copyWith(
      currentEmployee: employee,
      isLoggedIn: true,
    );
  }

  /// Update current employee from clock-in result
  void setEmployeeFromClockIn(String employeeId, String employeeName) async {
    // Persist to storage
    await storageService.setEmployeeId(employeeId);
    await storageService.setEmployeeName(employeeName);
    
    state = state.copyWith(
      currentEmployee: Employee(
        id: '',  // UUID not needed for clock-in session
        employeeId: employeeId,
        fullName: employeeName,
        isActive: true,
        hasFaceRegistered: true,
      ),
      isLoggedIn: true,
    );
  }

  /// Logout
  void logout() async {
    await storageService.clearAuth();
    state = const AuthState();
  }
}

/// Provider for auth state
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// Provider for current employee name
final currentEmployeeNameProvider = Provider<String>((ref) {
  final authState = ref.watch(authProvider);
  return authState.currentEmployee?.fullName ?? 'Guest';
});

/// Provider for current employee ID
final currentEmployeeIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.currentEmployee?.employeeId;
});

/// Check-in time provider with persistence
final checkInTimeProvider = StateProvider<DateTime?>((ref) => null);
final checkOutTimeProvider = StateProvider<DateTime?>((ref) => null);

/// Helper to persist check-in time
Future<void> persistCheckInTime(DateTime? time) async {
  await storageService.setCheckInTime(time);
  if (time != null) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await storageService.setLastCheckInDate(today);
  }
}

/// Helper to persist check-out time
Future<void> persistCheckOutTime(DateTime? time) async {
  await storageService.setCheckOutTime(time);
}

/// Restore attendance times from storage
Future<Map<String, DateTime?>> restoreAttendanceTimes() async {
  // Check if it's a new day - if so, clear old attendance
  if (storageService.isNewDay()) {
    await storageService.clearAttendance();
    return {'checkIn': null, 'checkOut': null};
  }
  
  return {
    'checkIn': storageService.getCheckInTime(),
    'checkOut': storageService.getCheckOutTime(),
  };
}

