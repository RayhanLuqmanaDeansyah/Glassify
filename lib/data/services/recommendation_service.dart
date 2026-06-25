import 'dart:convert';
import 'package:http/http.dart' as http;

class RecommendationService {
  // 1. Sesuaikan port ke 3000 dan endpoint ke /api/face-Shape sesuai server.js kamu
  final String baseUrl = 'http://10.0.2.2:3000/api/face-Shape';

  // Fungsi untuk mengambil deskripsi wajah berdasarkan ID face_shape
  Future<Map<String, dynamic>> fetchFaceShapeAndGlasses(int faceShapeId) async {
    try {
      // 2. Alamatnya menjadi: http://10.0.2.2:3000/api/face-Shape/$faceShapeId
      final response = await http.get(
        Uri.parse('$baseUrl/$faceShapeId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response
            .body); // Mengembalikan object JSON dari faceShapeController.getShapeById
      } else {
        throw 'Gagal memuat data wajah (Status: ${response.statusCode})';
      }
    } catch (e) {
      throw 'Koneksi ke backend gagal: $e';
    }
  }
}
