import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/staff_model.dart';
import '../services/location_service.dart';
import 'dart:convert';

class AuthProvider extends ChangeNotifier {
  static const String _staffKey = 'staff_data';
  static const String _tokenKey = 'auth_token';
  static const String _checkInKey = 'is_checked_in';

  LoginResponse? _loginResponse;
  bool _isCheckedIn = false;
  bool _isLoading = false;
  String? _error;

  LoginResponse? get loginResponse => _loginResponse;
  bool get isCheckedIn => _isCheckedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get token => _loginResponse?.token;
  StaffModel? get staff => _loginResponse?.staff;

  bool get isLoggedIn => _loginResponse != null;

  String? get userRole {
    if (_loginResponse?.staff.designation == 'TECHNICIAN') {
      return 'TECHNICIAN';
    }
    return null;
  }

  /// Initialize auth state from stored data
  Future<void> initializeAuth() async {
    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final staffJson = prefs.getString(_staffKey);
      final token = prefs.getString(_tokenKey);
      _isCheckedIn = prefs.getBool(_checkInKey) ?? false;

      if (staffJson != null && token != null) {
        final staffData = StaffModel.fromJson(jsonDecode(staffJson));
        _loginResponse = LoginResponse(staff: staffData, token: token);
      }
    } catch (e) {
      _error = 'Failed to initialize auth: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update check-in status
  Future<void> setCheckedIn(bool status) async {
    _isCheckedIn = status;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_checkInKey, status);
    notifyListeners();
  }

  /// Store login response after OTP verification
  Future<void> setLoginResponse(LoginResponse loginResponse) async {
    try {
      _loginResponse = loginResponse;
      _error = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _staffKey,
        jsonEncode(loginResponse.staff.toJson()),
      );
      await prefs.setString(_tokenKey, loginResponse.token);
      
      // Reset check-in on fresh login unless we want to keep it
      _isCheckedIn = false;
      await prefs.setBool(_checkInKey, false);

      notifyListeners();
    } catch (e) {
      _error = 'Failed to save login data: $e';
      notifyListeners();
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      _loginResponse = null;
      _error = null;
      _isCheckedIn = false;

      // Stop tracking
      LocationTrackingService().stopTracking();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_staffKey);
      await prefs.remove(_tokenKey);
      await prefs.remove(_checkInKey);

      notifyListeners();
    } catch (e) {
      _error = 'Failed to logout: $e';
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
