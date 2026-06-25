import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthService {
  final String baseUrl = 'http://192.168.56.1:3000/api/users';

  // ==================== FUNGSI LOGIN ====================
  Future<UserModel?> login(String identifier, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'content-type': 'application/json'},
        // SUDAH BENAR: Mencocokkan key dengan 'email' sesuai backend
        body: jsonEncode({'email': identifier, 'password': password}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return UserModel.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw errorData['message'] ?? 'login gagal';
      }
    } catch (e) {
      throw e.toString();
    }
  }

  // ==================== FUNGSI REGISTER ====================
  Future<bool> register(
      String name, String email, String password, String gender) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'gender': gender,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        throw errorData['message'] ?? 'Registrasi Gagal';
      }
    } catch (e) {
      throw e.toString();
    }
  }
}
