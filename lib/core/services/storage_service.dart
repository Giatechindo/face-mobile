import 'package:shared_preferences/shared_preferences.dart';

/// Service for persisting app state locally
class StorageService {
  static const String _keyEmployeeId = 'employee_id';
  static const String _keyEmployeeName = 'employee_name';
  static const String _keyCheckInTime = 'check_in_time';
  static const String _keyCheckOutTime = 'check_out_time';
  static const String _keyLastCheckInDate = 'last_check_in_date';

  SharedPreferences? _prefs;
  bool _initialized = false;

  /// Initialize storage - can be called multiple times safely
  Future<void> init() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  /// Ensure initialized before any operation
  Future<SharedPreferences> _getPrefs() async {
    if (!_initialized || _prefs == null) {
      await init();
    }
    return _prefs!;
  }

  /// Sync getter for prefs - returns null if not initialized
  SharedPreferences? get prefsSync => _prefs;

  /// Check if service is initialized
  bool get isInitialized => _initialized && _prefs != null;

  // Employee ID
  Future<void> setEmployeeId(String? id) async {
    final prefs = await _getPrefs();
    if (id == null) {
      await prefs.remove(_keyEmployeeId);
    } else {
      await prefs.setString(_keyEmployeeId, id);
    }
  }

  String? getEmployeeId() {
    if (!isInitialized) return null;
    return _prefs?.getString(_keyEmployeeId);
  }

  // Employee Name
  Future<void> setEmployeeName(String? name) async {
    final prefs = await _getPrefs();
    if (name == null) {
      await prefs.remove(_keyEmployeeName);
    } else {
      await prefs.setString(_keyEmployeeName, name);
    }
  }

  String? getEmployeeName() {
    if (!isInitialized) return null;
    return _prefs?.getString(_keyEmployeeName);
  }

  // Check-In Time
  Future<void> setCheckInTime(DateTime? time) async {
    final prefs = await _getPrefs();
    if (time == null) {
      await prefs.remove(_keyCheckInTime);
    } else {
      await prefs.setString(_keyCheckInTime, time.toIso8601String());
    }
  }

  DateTime? getCheckInTime() {
    if (!isInitialized) return null;
    final str = _prefs?.getString(_keyCheckInTime);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  // Check-Out Time
  Future<void> setCheckOutTime(DateTime? time) async {
    final prefs = await _getPrefs();
    if (time == null) {
      await prefs.remove(_keyCheckOutTime);
    } else {
      await prefs.setString(_keyCheckOutTime, time.toIso8601String());
    }
  }

  DateTime? getCheckOutTime() {
    if (!isInitialized) return null;
    final str = _prefs?.getString(_keyCheckOutTime);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  // Last Check-In Date (to reset status on new day)
  Future<void> setLastCheckInDate(String? date) async {
    final prefs = await _getPrefs();
    if (date == null) {
      await prefs.remove(_keyLastCheckInDate);
    } else {
      await prefs.setString(_keyLastCheckInDate, date);
    }
  }

  String? getLastCheckInDate() {
    if (!isInitialized) return null;
    return _prefs?.getString(_keyLastCheckInDate);
  }

  // Check if it's a new day (for resetting state)
  bool isNewDay() {
    if (!isInitialized) return true;
    final lastDate = getLastCheckInDate();
    if (lastDate == null) return true;
    
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return lastDate != today;
  }

  // Clear all auth data (on logout)
  Future<void> clearAuth() async {
    final prefs = await _getPrefs();
    await prefs.remove(_keyEmployeeId);
    await prefs.remove(_keyEmployeeName);
    await prefs.remove(_keyCheckInTime);
    await prefs.remove(_keyCheckOutTime);
    await prefs.remove(_keyLastCheckInDate);
  }

  // Clear only attendance data (for new day reset)
  Future<void> clearAttendance() async {
    final prefs = await _getPrefs();
    await prefs.remove(_keyCheckInTime);
    await prefs.remove(_keyCheckOutTime);
  }
}

/// Global instance
final storageService = StorageService();

