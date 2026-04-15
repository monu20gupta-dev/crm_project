import 'dart:convert';
import '../../../core/network/api_client.dart';

import '../../../core/network/api_constants.dart';

class EnquiryApiService {
  final ApiClient _apiClient = ApiClient();

  // ---------- SOURCES ----------
  Future<List<dynamic>> getSources() async {
    final response = await _apiClient.get(ApiConstants.sources);
    return response['data'] as List<dynamic>;
  }

  // ---------- COURSES ----------
  Future<List<dynamic>> getCourses() async {
    final response = await _apiClient.get(ApiConstants.courses);
    return response['data'] as List<dynamic>;
  }

  // ---------- ENQUIRIES ----------
  Future<List<dynamic>> getEnquiries(Map<String, dynamic> user) async {
    final response = await _apiClient.get(
      ApiConstants.enquiries,
      headers: {'user': jsonEncode(user)},
    );
    return response['data'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> createEnquiry({
    required String studentName,
    required String phone,
    required String email,
    int? sourceId,
    int? courseId,
    String leadTemperature = 'cold',
  }) async {
    return _apiClient.post(ApiConstants.enquiries, {
      'student_name': studentName,
      'phone': phone,
      'email': email,
      'source_id': sourceId,
      'course_id': courseId,
      'lead_temperature': leadTemperature,
    });
  }

  Future<Map<String, dynamic>> updateLeadTemperature({
    required int enquiryId,
    required String leadTemperature,
    required Map<String, dynamic> user,
  }) async {
    return _apiClient.patch(
      'http://localhost:5000/api/enquiries/$enquiryId/temperature',
      {'lead_temperature': leadTemperature},
      headers: {'user': jsonEncode(user)},
    );
  }

  Future<Map<String, dynamic>> updateEnquiryStatus({
    required int enquiryId,
    required String status,
    required Map<String, dynamic> user,
  }) async {
    return _apiClient.patch(
      'http://localhost:5000/api/enquiries/$enquiryId/status',
      {'status': status},
      headers: {'user': jsonEncode(user)},
    );
  }

  Future<List<dynamic>> getUsers() async {
    final response = await _apiClient.get(
      'http://localhost:5000/api/auth/users',
    );
    return response['data'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> assignEnquiry({
    required int enquiryId,
    required int assignedTo,
    required Map<String, dynamic> user,
  }) async {
    return _apiClient.patch(
      'http://localhost:5000/api/enquiries/$enquiryId/assign',
      {'assigned_to': assignedTo},
      headers: {'user': jsonEncode(user)},
    );
  }

  // ---------- ACTIVITY LOGS ----------
  Future<List<dynamic>> getActivityLogs(int enquiryId) async {
    final response = await _apiClient.get(
      'http://localhost:5000/api/activity-logs/$enquiryId',
    );
    return response['data'] as List<dynamic>;
  }

  Future<void> createActivityLog({
    required int enquiryId,
    required String outcome,
    required String note,
  }) async {
    await _apiClient.post('http://localhost:5000/api/activity-logs', {
      'enquiry_id': enquiryId,
      'outcome': outcome,
      'note': note,
    });
  }

  // ---------- TASKS ----------
  Future<List<dynamic>> getTasks(int enquiryId) async {
    final response = await _apiClient.get(
      'http://localhost:5000/api/tasks/$enquiryId',
    );
    return response['data'] as List<dynamic>;
  }

  Future<void> createTask({
    required int enquiryId,
    required String title,
    required String dueDate,
    String priority = 'medium',
  }) async {
    await _apiClient.post('http://localhost:5000/api/tasks', {
      'enquiry_id': enquiryId,
      'title': title,
      'due_date': dueDate,
      'priority': priority,
    });
  }

  Future<void> updateTaskStatus({
    required int taskId,
    required String status,
  }) async {
    await _apiClient.patch('http://localhost:5000/api/tasks/$taskId/status', {
      'status': status,
    });
  }

  // ---------- DASHBOARD ----------
  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _apiClient.get(
      'http://localhost:5000/api/dashboard/stats',
    );
    return response['data'] as Map<String, dynamic>;
  }

  // ---------- AUTH ----------
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
    String role = 'staff',
    int? branchId,
  }) async {
    return _apiClient.post('http://localhost:5000/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'branch_id': branchId,
    });
  }

  Future<Map<String, dynamic>> updateOutcome({
    required int enquiryId,
    required String outcome,
    required Map<String, dynamic> user,
  }) async {
    return _apiClient.patch(
      'http://localhost:5000/api/enquiries/$enquiryId/outcome',
      {'outcome': outcome},
      headers: {'user': jsonEncode(user)},
    );
  }

  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    return _apiClient.post('http://localhost:5000/api/auth/login', {
      'email': email,
      'password': password,
    });
  }
}
