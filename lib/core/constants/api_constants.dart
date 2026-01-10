class ApiConstants {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  
  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  
  // Attendance Endpoints
  static const String checkIn = '/attendance/check-in';
  static const String checkOut = '/attendance/check-out';
  static const String attendanceHistory = '/attendance/history';
  
  // User Endpoints
  static const String userProfile = '/users/me';
  static const String updateFace = '/users/face';
}
