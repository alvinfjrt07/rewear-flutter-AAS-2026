
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class AuthService {
  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse(Api.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse(Api.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    print('STATUS LOGIN: ${response.statusCode}');
    print('RESPONSE LOGIN: ${response.body}');

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['token'] != null) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', result['token']);

      final user = result['user'] is Map
          ? Map<String, dynamic>.from(result['user'])
          : result;

      await prefs.setString(
        'username',
        user['username']?.toString() ?? '',
      );

      await prefs.setString(
        'email',
        user['email']?.toString() ?? email,
      );

      await prefs.setString(
        'role',
        user['role']?.toString() ?? 'karyawan',
      );
    }

    return result;
  }

  static Future<Map<String, String>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'username': prefs.getString('username') ?? '',
      'email': prefs.getString('email') ?? '',
      'role': prefs.getString('role') ?? 'karyawan',
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('username');
    await prefs.remove('email');
    await prefs.remove('role');
  }
}
