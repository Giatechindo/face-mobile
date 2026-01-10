import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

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

  /// Login with employee ID (for demo - skip face verification)
  Future<bool> loginWithEmployeeId(String employeeId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final employees = await faceLockApi.getEmployees();
      final employee = employees.firstWhere(
        (e) => e.employeeId == employeeId,
        orElse: () => throw Exception('Employee not found'),
      );
      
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
  void setEmployee(Employee employee) {
    state = state.copyWith(
      currentEmployee: employee,
      isLoggedIn: true,
    );
  }

  /// Update current employee from clock-in result
  void setEmployeeFromClockIn(String employeeId, String employeeName) {
    state = state.copyWith(
      currentEmployee: Employee(
        id: 0,
        employeeId: employeeId,
        fullName: employeeName,
        isActive: true,
        hasFaceRegistered: true,
      ),
      isLoggedIn: true,
    );
  }

  /// Logout
  void logout() {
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

final checkInTimeProvider = StateProvider<DateTime?>((ref) => null);
final checkOutTimeProvider = StateProvider<DateTime?>((ref) => null);
