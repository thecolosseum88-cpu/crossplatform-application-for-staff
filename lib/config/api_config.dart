/// API Configuration
/// This file contains all API endpoints and configuration
/// No sensitive data should be stored here

class ApiConfig {
  /// Base URL for the staff backend API
  static const String baseUrl = 'https://backend.bmgtelecom.com/api/staff';

  /// Send OTP endpoint
  static const String sendOtpEndpoint = '$baseUrl/auth/send-otp';

  /// Verify OTP endpoint
  static const String verifyOtpEndpoint = '$baseUrl/auth/verify-otp';

  /// Jobs/Tasks endpoints
  // Backend uses tickets endpoint for technician tasks (as per API docs and server path)
  static const String jobsBaseUrl =
      'https://backend.bmgtelecom.com/api/tickets';
  static const String myJobsEndpoint = '$jobsBaseUrl/my';

  /// Ticket status update endpoint
  static String updateTicketStatusEndpoint(String id) => '$jobsBaseUrl/$id/status';

  /// Attendance endpoints
  static const String attendanceBaseUrl =
      'https://backend.bmgtelecom.com/api/attendance';
  static const String checkInEndpoint = '$attendanceBaseUrl/check-in';
  static const String checkOutEndpoint = '$attendanceBaseUrl/check-out';
  static const String updateLocationEndpoint = '$attendanceBaseUrl/update-location';
  static const String updateFcmTokenEndpoint = '$baseUrl/update-fcm-token';

  /// Request timeout in seconds
  static const int requestTimeout = 60;
}
