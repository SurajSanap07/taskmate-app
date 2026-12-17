
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Android Emulator connection
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  // SAVE TOKEN
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // GET TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // COMMON AUTHENTICATED HEADERS
  static Future<Map<String, String>> authHeaders({
    bool jsonContent = false,
  }) async {
    final token = await getToken();

    return {
      if (jsonContent) 'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  // USER REGISTRATION
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    return jsonDecode(response.body);
  }

  // USER LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await saveToken(data['token']);
    }

    return data;
  }

  // GET TASKS
  static Future<Map<String, dynamic>> getTasks() async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks'),
      headers: await authHeaders(),
    );

    return jsonDecode(response.body);
  }

  // CREATE TASK
  static Future<Map<String, dynamic>> createTask(
    Map<String, dynamic> taskData,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: await authHeaders(jsonContent: true),
      body: jsonEncode(taskData),
    );

    return jsonDecode(response.body);
  }

  // UPDATE TASK
  static Future<Map<String, dynamic>> updateTask(
    String id,
    Map<String, dynamic> taskData,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await authHeaders(jsonContent: true),
      body: jsonEncode(taskData),
    );

    return jsonDecode(response.body);
  }

  // DELETE TASK
  static Future<Map<String, dynamic>> deleteTask(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await authHeaders(),
    );

    return jsonDecode(response.body);
  }

  // GET USER PROFILE
  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: await authHeaders(),
    );

    return jsonDecode(response.body);
  }

  // UPDATE USER PROFILE
  static Future<Map<String, dynamic>> updateProfile(
    String name,
    String email,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: await authHeaders(jsonContent: true),
      body: jsonEncode({
        'name': name,
        'email': email,
      }),
    );

    return jsonDecode(response.body);
  }

  // CHANGE PASSWORD
  static Future<Map<String, dynamic>> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/change-password'),
      headers: await authHeaders(jsonContent: true),
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    return jsonDecode(response.body);
  }
}
