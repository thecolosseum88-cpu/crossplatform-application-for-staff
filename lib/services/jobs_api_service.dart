import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/job_model.dart';
import '../config/api_config.dart';

class JobsApiService {
  /// Fetch my tasks/jobs with authentication
  ///
  /// Parameters:
  /// - [token]: JWT token from AuthProvider
  ///
  /// Returns: List of JobModel
  /// Throws: Exception if fetch fails
  static Future<List<JobModel>> getMyJobs({required String token}) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.myJobsEndpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            const Duration(seconds: ApiConfig.requestTimeout),
            onTimeout: () =>
                throw Exception('Request timeout. Please try again.'),
          );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        // Handle both array and object responses
        if (jsonData is List) {
          return jsonData
              .cast<Map<String, dynamic>>()
              .map((job) => JobModel.fromJson(job))
              .toList();
        } else if (jsonData is Map && jsonData['jobs'] != null) {
          final jobs = jsonData['jobs'] as List;
          return jobs
              .map((job) => JobModel.fromJson(job as Map<String, dynamic>))
              .toList();
        } else if (jsonData is Map && jsonData['data'] != null) {
          final jobs = jsonData['data'] as List;
          return jobs
              .map((job) => JobModel.fromJson(job as Map<String, dynamic>))
              .toList();
        }
        return [];
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to fetch jobs. Status: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch jobs: $e');
    }
  }

  /// Update ticket status
  ///
  /// Parameters:
  /// - [ticketId]: The ID of the ticket to update
  /// - [status]: New status (e.g., 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')
  /// - [token]: JWT token from AuthProvider
  ///
  /// Returns: Updated JobModel
  /// Throws: Exception if update fails
  static Future<JobModel> updateTicketStatus({
    required String ticketId,
    required String status,
    required String token,
  }) async {
    try {
      final url = ApiConfig.updateTicketStatusEndpoint(ticketId);
      final response = await http
          .put(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'status': status}),
          )
          .timeout(
            const Duration(seconds: ApiConfig.requestTimeout),
            onTimeout: () =>
                throw Exception('Request timeout. Please try again.'),
          );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        final ticketData = jsonData['data'] ?? jsonData['ticket'] ?? jsonData;
        return JobModel.fromJson(ticketData as Map<String, dynamic>);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 404) {
        throw Exception('Ticket not found.');
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Invalid status update.');
      } else {
        throw Exception(
          'Failed to update ticket. Status: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update ticket status: $e');
    }
  }
}

class AttendanceApiService {
  /// Check-in with current timestamp
  ///
  /// Parameters:
  /// - [token]: JWT token from AuthProvider
  ///
  /// Returns: AttendanceModel with check-in details
  /// Throws: Exception if check-in fails
  static Future<AttendanceModel> checkIn({
    required String token,
    Map<String, double>? location,
  }) async {
    try {
      final url = ApiConfig.checkInEndpoint;
      final payload = <String, dynamic>{
        'checkInTime': DateTime.now().toUtc().toIso8601String(),
      };

      if (location != null) {
        payload['location'] = location;
      }
      
      // LOGGING FOR VERIFICATION
      print('--- ATTENDANCE CHECK-IN REQUEST ---');
      print('URL: $url');
      print('Payload: ${jsonEncode(payload)}');
      print('-----------------------------------');

      final response = await http
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(
            const Duration(seconds: ApiConfig.requestTimeout),
            onTimeout: () =>
                throw Exception('Request timeout. Please try again.'),
          );

      print('--- ATTENDANCE CHECK-IN RESPONSE ---');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('------------------------------------');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        return AttendanceModel.fromJson(jsonData['data'] ?? jsonData);
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Already checked in');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        throw Exception('Check-in failed. Status: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Check-in failed: $e');
    }
  }

  /// Check-out with current timestamp
  ///
  /// Parameters:
  /// - [token]: JWT token from AuthProvider
  ///
  /// Returns: AttendanceModel with check-out details
  /// Throws: Exception if check-out fails
  static Future<AttendanceModel> checkOut({
    required String token,
    Map<String, double>? location,
  }) async {
    try {
      final url = ApiConfig.checkOutEndpoint;
      final payload = <String, dynamic>{
        'checkOutTime': DateTime.now().toUtc().toIso8601String(),
      };

      if (location != null) {
        payload['location'] = location;
      }

      // LOGGING FOR VERIFICATION
      print('--- ATTENDANCE CHECK-OUT REQUEST ---');
      print('URL: $url');
      print('Payload: ${jsonEncode(payload)}');
      print('------------------------------------');

      final response = await http
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(
            const Duration(seconds: ApiConfig.requestTimeout),
            onTimeout: () =>
                throw Exception('Request timeout. Please try again.'),
          );

      print('--- ATTENDANCE CHECK-OUT RESPONSE ---');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('-------------------------------------');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        return AttendanceModel.fromJson(jsonData['data'] ?? jsonData);
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Already checked out');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        throw Exception('Check-out failed. Status: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Check-out failed: $e');
    }
  }
}
