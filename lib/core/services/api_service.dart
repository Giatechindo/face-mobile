import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// API configuration
class ApiConfig {
  // Change this to your backend URL - use 127.0.0.1 for web
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  
  // For Android emulator, use 10.0.2.2 instead of localhost
  // static const String baseUrl = 'http://10.0.2.2:8000/api/v1';
  
  // For physical device, use your computer's IP address
  // static const String baseUrl = 'http://192.168.x.x:8000/api/v1';
}

/// Response models
class Employee {
  final String id;  // UUID from backend
  final String employeeId;
  final String fullName;
  final String? email;
  final String? department;
  final String? position;
  final bool isActive;
  final bool hasFaceRegistered;

  Employee({
    required this.id,
    required this.employeeId,
    required this.fullName,
    this.email,
    this.department,
    this.position,
    required this.isActive,
    required this.hasFaceRegistered,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'].toString(),  // UUID comes as string
      employeeId: json['employee_id'],
      fullName: json['full_name'],
      email: json['email'],
      department: json['department'],
      position: json['position'],
      isActive: json['is_active'] ?? true,
      hasFaceRegistered: json['has_face_registered'] ?? false,
    );
  }
}

class FaceRegisterResult {
  final bool success;
  final String message;
  final String employeeId;
  final String? faceEncodingId;  // UUID from backend

  FaceRegisterResult({
    required this.success,
    required this.message,
    required this.employeeId,
    this.faceEncodingId,
  });

  factory FaceRegisterResult.fromJson(Map<String, dynamic> json) {
    return FaceRegisterResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      employeeId: json['employee_id'] ?? '',
      faceEncodingId: json['face_encoding_id']?.toString(),
    );
  }
}

class FaceVerifyResult {
  final bool success;
  final bool verified;
  final String? employeeId;
  final String? employeeName;
  final double confidence;
  final String message;

  FaceVerifyResult({
    required this.success,
    required this.verified,
    this.employeeId,
    this.employeeName,
    required this.confidence,
    required this.message,
  });

  factory FaceVerifyResult.fromJson(Map<String, dynamic> json) {
    return FaceVerifyResult(
      success: json['success'] ?? false,
      verified: json['verified'] ?? false,
      employeeId: json['employee_id'],
      employeeName: json['employee_name'],
      confidence: (json['confidence'] ?? 0).toDouble(),
      message: json['message'] ?? '',
    );
  }
}

class ClockInResult {
  final bool success;
  final String message;
  final String? employeeId;
  final String? employeeName;
  final DateTime? clockInTime;
  final double? confidence;
  final bool isLate;

  ClockInResult({
    required this.success,
    required this.message,
    this.employeeId,
    this.employeeName,
    this.clockInTime,
    this.confidence,
    this.isLate = false,
  });

  factory ClockInResult.fromJson(Map<String, dynamic> json) {
    return ClockInResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      employeeId: json['employee_id'],
      employeeName: json['employee_name'],
      clockInTime: json['clock_in_time'] != null 
          ? DateTime.parse(json['clock_in_time']) 
          : null,
      confidence: json['confidence']?.toDouble(),
      isLate: json['is_late'] ?? false,
    );
  }
}

class ClockOutResult {
  final bool success;
  final String message;
  final String? employeeId;
  final String? employeeName;
  final DateTime? clockOutTime;

  ClockOutResult({
    required this.success,
    required this.message,
    this.employeeId,
    this.employeeName,
    this.clockOutTime,
  });

  factory ClockOutResult.fromJson(Map<String, dynamic> json) {
    return ClockOutResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      employeeId: json['employee_id'],
      employeeName: json['employee_name'],
      clockOutTime: json['clock_out_time'] != null 
          ? DateTime.parse(json['clock_out_time']) 
          : null,
    );
  }
}

class AttendanceRecord {
  final String id;  // UUID from backend
  final String? employeeId;
  final String? employeeName;
  final DateTime clockIn;
  final DateTime? clockOut;
  final bool isLate;

  AttendanceRecord({
    required this.id,
    this.employeeId,
    this.employeeName,
    required this.clockIn,
    this.clockOut,
    this.isLate = false,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'].toString(),  // UUID comes as string
      employeeId: json['employee_id'],
      employeeName: json['employee_name'],
      clockIn: DateTime.parse(json['clock_in']),
      clockOut: json['clock_out'] != null ? DateTime.parse(json['clock_out']) : null,
      isLate: json['is_late'] ?? false,
    );
  }
}

/// API Service for FaceLock backend
class FaceLockApiService {
  late final Dio _dio;

  FaceLockApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 180), // 3 minutes for face processing
      headers: {
        'Accept': 'application/json',
      },
    ));

    // Add logging in debug mode
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
    ));
  }

  /// Get list of all employees
  Future<List<Employee>> getEmployees() async {
    try {
      final response = await _dio.get('/users/');
      final List<dynamic> employeesJson = response.data['employees'];
      return employeesJson.map((e) => Employee.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load employees: $e');
    }
  }

  /// Get single employee by ID
  Future<Employee> getEmployee(String employeeId) async {
    try {
      final response = await _dio.get('/users/$employeeId');
      return Employee.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load employee: $e');
    }
  }

  /// Register face for an employee
  Future<FaceRegisterResult> registerFace({
    required String employeeId,
    required Uint8List imageBytes,
    String filename = 'face.jpg',
  }) async {
    try {
      final formData = FormData.fromMap({
        'employee_id': employeeId,
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: filename,
        ),
      });

      final response = await _dio.post(
        '/users/register-face',
        data: formData,
      );
      
      return FaceRegisterResult.fromJson(response.data);
    } catch (e) {
      return FaceRegisterResult(
        success: false,
        message: 'Registration failed: $e',
        employeeId: employeeId,
      );
    }
  }

  /// Verify face against registered faces
  Future<FaceVerifyResult> verifyFace({
    required Uint8List imageBytes,
    String? employeeId,
    String filename = 'face.jpg',
  }) async {
    try {
      final Map<String, dynamic> formDataMap = {
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: filename,
        ),
      };
      
      if (employeeId != null) {
        formDataMap['employee_id'] = employeeId;
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _dio.post(
        '/users/verify-face',
        data: formData,
      );
      
      return FaceVerifyResult.fromJson(response.data);
    } catch (e) {
      return FaceVerifyResult(
        success: false,
        verified: false,
        confidence: 0,
        message: 'Verification failed: $e',
      );
    }
  }

  /// Clock in with face verification
  Future<ClockInResult> clockIn({
    required Uint8List imageBytes,
    double? latitude,
    double? longitude,
    bool requireSmile = false,
    String filename = 'face.jpg',
  }) async {
    try {
      final Map<String, dynamic> formDataMap = {
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: filename,
        ),
        'require_smile': requireSmile,
      };
      
      if (latitude != null) {
        formDataMap['latitude'] = latitude;
      }
      if (longitude != null) {
        formDataMap['longitude'] = longitude;
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _dio.post(
        '/attendance/clock-in',
        data: formData,
      );
      
      return ClockInResult.fromJson(response.data);
    } catch (e) {
      return ClockInResult(
        success: false,
        message: 'Clock-in failed: $e',
      );
    }
  }

  /// Clock out with face verification
  Future<ClockOutResult> clockOut({
    required Uint8List imageBytes,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: 'face_capture.jpg',
        ),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      });

      final response = await _dio.post(
        '/attendance/clock-out',
        data: formData,
      );

      return ClockOutResult.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response?.data != null) {
        return ClockOutResult.fromJson(e.response!.data);
      }
      return ClockOutResult(
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  Future<List<AttendanceRecord>> getAttendanceHistory(String employeeId) async {
    try {
      final response = await _dio.get('/attendance/history/$employeeId');
      
      final records = (response.data['records'] as List)
          .map((e) => AttendanceRecord.fromJson(e))
          .toList();
          
      return records;
    } catch (e) {
      print('Get history error: $e');
      throw Exception('Failed to get attendance history');
    }
  }

  /// Get attendance status for today
  Future<Map<String, dynamic>> getTodayStatus(String employeeId) async {
    try {
      final response = await _dio.get('/attendance/status/$employeeId');
      return response.data;
    } catch (e) {
      print('Error getting status: $e');
      return {};
    }
  }

  /// Create new employee
  Future<Employee> createEmployee({
    required String employeeId,
    required String fullName,
    String? department,
    String? position,
  }) async {
    try {
      final response = await _dio.post(
        '/users/',
        data: {
          'employee_id': employeeId,
          'full_name': fullName,
          'department': department,
          'position': position,
        },
      );
      return Employee.fromJson(response.data);
    } catch (e) {
      if (e is DioException) {
         throw Exception(e.response?.data['detail'] ?? 'Failed to create employee');
      }
      throw Exception('Failed to create employee: $e');
    }
  }

  /// Delete employee
  Future<bool> deleteEmployee(String employeeId) async {
    try {
      await _dio.delete('/users/$employeeId');
      return true;
    } catch (e) {
      print('Delete employee error: $e');
      return false;
    }
  }
}

/// Global instance
final faceLockApi = FaceLockApiService();
