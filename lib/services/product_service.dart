
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api.dart';

class ProductService {
  // Mengambil semua produk
  static Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse(Api.products),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil produk');
    }
  }

  // Mengambil semua kategori
  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('${Api.baseUrl}/api/categories'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil kategori');
    }
  }

  // Menambahkan kategori
  static Future<Map<String, dynamic>> addCategory(
    String namaKategori,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.post(
      Uri.parse('${Api.baseUrl}/api/categories'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'nama_kategori': namaKategori,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['message'] ?? 'Gagal menambahkan kategori',
      );
    }
  }

  // Mengedit kategori
  static Future<Map<String, dynamic>> updateCategory(
    int id,
    String namaKategori,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.put(
      Uri.parse('${Api.baseUrl}/api/categories/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'nama_kategori': namaKategori,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['message'] ?? 'Gagal mengedit kategori',
      );
    }
  }

  // Menghapus kategori
  static Future<Map<String, dynamic>> deleteCategory(
    int id,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.delete(
      Uri.parse('${Api.baseUrl}/api/categories/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['message'] ?? 'Gagal menghapus kategori',
      );
    }
  }

  // Menambahkan produk
  static Future<Map<String, dynamic>> addProduct(
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.post(
      Uri.parse(Api.products),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['message'] ?? 'Gagal menambahkan produk',
      );
    }
  }

  // Upload gambar ke Cloudinary melalui backend
  static Future<String> uploadImage(
    Uint8List imageBytes,
    String fileName,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final extension = fileName.split('.').last.toLowerCase();

    String mimeType;

    if (extension == 'jpg' || extension == 'jpeg') {
      mimeType = 'jpeg';
    } else if (extension == 'png') {
      mimeType = 'png';
    } else if (extension == 'webp') {
      mimeType = 'webp';
    } else {
      throw Exception(
        'Format gambar harus JPG, JPEG, PNG, atau WEBP',
      );
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${Api.products}/upload-image'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      http.MultipartFile.fromBytes(
        'gambar',
        imageBytes,
        filename: fileName,
        contentType: MediaType('image', mimeType),
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    print('STATUS UPLOAD: ${response.statusCode}');
    print('HASIL UPLOAD: ${response.body}');

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final gambar = result['gambar'];

      if (gambar == null || gambar.toString().isEmpty) {
        throw Exception('URL gambar tidak ditemukan');
      }

      print('URL GAMBAR: $gambar');

      return gambar.toString();
    } else {
      throw Exception(
        result['message'] ?? 'Gagal upload gambar',
      );
    }
  }

  // Mengedit produk
  static Future<Map<String, dynamic>> updateProduct(
    int id,
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.put(
      Uri.parse('${Api.products}/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['message'] ?? 'Gagal memperbarui produk',
      );
    }
  }

  // Menghapus produk
  static Future<Map<String, dynamic>> deleteProduct(
    int id,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.delete(
      Uri.parse('${Api.products}/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['message'] ?? 'Gagal menghapus produk',
      );
    }
  }
}
