import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/staff_model.dart';
import '../config/api_config.dart';

class AuthApiService {
  /// Send OTP to the provided phone number
  ///
  /// Parameters:
  /// - [phoneNumber]: User's phone number
  ///
  /// Returns: true if OTP sent successfully
  /// Throws: Exception with appropriate message on failure
  static Future<bool> sendOtp({required String phoneNumber}) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.sendOtpEndpoint),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'phone': phoneNumber,
            }),
          )
          .timeout(
            const Duration(seconds: ApiConfig.requestTimeout),
            onTimeout: () => throw Exception('Request timeout. Please try again.'),
          );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Invalid phone number');
      } else if (response.statusCode == 429) {
        throw Exception('Too many requests. Please try again later.');
      } else {
        throw Exception(
          'Failed to send OTP. Status: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }

  /// Verify OTP and get login response
  ///
  /// Parameters:
  /// - [phoneNumber]: User's phone number
  /// - [otp]: 6-digit OTP received
  ///
  /// Returns: [LoginResponse] with staff data and token
  /// Throws: Exception with appropriate message on failure
  static Future<LoginResponse> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.verifyOtpEndpoint),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'phone': phoneNumber,
              'otp': otp,
            }),
          )
          .timeout(
            const Duration(seconds: ApiConfig.requestTimeout),
            onTimeout: () => throw Exception('Request timeout. Please try again.'),
          );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return LoginResponse.fromJson(jsonData);
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Invalid phone number or OTP');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid OTP. Please try again.');
      } else if (response.statusCode == 404) {
        throw Exception('Phone number not registered');
      } else {
        throw Exception(
          'Verification failed. Status: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }
}
