import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // PENTING:
  // - Gunakan 'http://10.0.2.2:3000/api' jika tes pakai Android Emulator
  // - Gunakan 'http://IP_LAPTOP_KAMU:3000/api' (misal http://192.168.1.5:3000/api) jika tes pakai HP Android fisik!
  static const String baseUrl = 'http://192.168.1.12:3000/api';

  // Simpan & Ambil Token JWT
  static Future<void> saveSession(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
    await prefs.setString('user_data', jsonEncode(user));
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('user_data');
    if (raw == null) return null;
    return jsonDecode(raw);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_data');
  }

  static Future<Map<String, String>> _headers({bool withAuth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (withAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ================= AUTH =================
  static Future<Map<String, dynamic>> login(String userInput, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: await _headers(),
      body: jsonEncode({'userInput': userInput, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data;
    throw Exception(data['message'] ?? 'Login gagal');
  }

  static Future<Map<String, dynamic>> register({
    required String email,
    required String username,
    required String password,
    required List<String> topics,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _headers(),
      body: jsonEncode({
        'email': email,
        'username': username,
        'password': password,
        'topics': topics,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) return data;
    throw Exception(data['message'] ?? 'Registrasi gagal');
  }

  // ================= UPLOAD FILE / KAMERA =================
  static Future<String> uploadFile(File file) async {
    final token = await getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data['url'];
    throw Exception(data['message'] ?? 'Gagal mengunggah file');
  }

  // ================= THREADS =================
  static Future<List<Map<String, dynamic>>> getThreads({int? userId}) async {
    final uri = userId != null
        ? Uri.parse('$baseUrl/threads?userId=$userId')
        : Uri.parse('$baseUrl/threads');
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    }
    throw Exception('Gagal memuat daftar thread');
  }

  static Future<Map<String, dynamic>> createThread({
    required String name,
    required String boardType,
    required String description,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/threads'),
      headers: await _headers(withAuth: true),
      body: jsonEncode({
        'name': name,
        'boardType': boardType,
        'description': description,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) return data;
    throw Exception(data['message'] ?? 'Gagal membuat thread');
  }

  static Future<bool> toggleFollowThread(int threadId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/threads/$threadId/follow'),
      headers: await _headers(withAuth: true),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data['isFollowed'] ?? false;
    throw Exception(data['message'] ?? 'Gagal mengubah status follow');
  }

  // ================= POSTS =================
  static Future<List<Map<String, dynamic>>> getPosts({int? userId, int? threadId}) async {
    final queryParams = <String, String>{};
    if (userId != null) queryParams['userId'] = userId.toString();
    if (threadId != null) queryParams['threadId'] = threadId.toString();

    final uri = Uri.parse('$baseUrl/posts').replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    }
    throw Exception('Gagal memuat postingan');
  }

  static Future<Map<String, dynamic>> createPost({
    required String title,
    required String caption,
    required String mediaType,
    String mediaUrl = '',
    required int threadId,
    double? locationLat,
    double? locationLng,
    String? locationName,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/posts'),
      headers: await _headers(withAuth: true),
      body: jsonEncode({
        'title': title,
        'caption': caption,
        'mediaType': mediaType,
        'mediaUrl': mediaUrl,
        'threadId': threadId,
        'locationLat': locationLat,
        'locationLng': locationLng,
        'locationName': locationName,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) return data;
    throw Exception(data['message'] ?? 'Gagal membuat postingan');
  }

  static Future<Map<String, dynamic>> toggleUpvote(int postId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/posts/$postId/upvote'),
      headers: await _headers(withAuth: true),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Gagal upvote postingan');
  }

  static Future<bool> toggleRepost(int postId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/posts/$postId/repost'),
      headers: await _headers(withAuth: true),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data['isReposted'] ?? false;
    throw Exception('Gagal repost');
  }

  // ================= COMMENTS =================
  static Future<Map<String, dynamic>> addComment(int postId, String text) async {
    final res = await http.post(
      Uri.parse('$baseUrl/posts/$postId/comments'),
      headers: await _headers(withAuth: true),
      body: jsonEncode({'text': text}),
    );
    if (res.statusCode == 201) return jsonDecode(res.body);
    throw Exception('Gagal mengirim komentar');
  }

  static Future<Map<String, dynamic>> addReply(int commentId, String text) async {
    final res = await http.post(
      Uri.parse('$baseUrl/comments/$commentId/replies'),
      headers: await _headers(withAuth: true),
      body: jsonEncode({'text': text}),
    );
    if (res.statusCode == 201) return jsonDecode(res.body);
    throw Exception('Gagal membalas komentar');
  }

  // ================= PROFILE, DM & NOTIF =================
  static Future<Map<String, dynamic>> updateProfile({
    required String username,
    required String bio,
    required String portfolioLink,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/users/profile'),
      headers: await _headers(withAuth: true),
      body: jsonEncode({
        'username': username,
        'bio': bio,
        'portfolioLink': portfolioLink,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data;
    throw Exception(data['message'] ?? 'Gagal memperbarui profil');
  }

  static Future<List<Map<String, dynamic>>> getMessages(String targetUsername) async {
    final res = await http.get(
      Uri.parse('$baseUrl/messages/$targetUsername'),
      headers: await _headers(withAuth: true),
    );
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    }
    throw Exception('Gagal memuat pesan');
  }

  static Future<Map<String, dynamic>> sendMessage(String targetUsername, String text) async {
    final res = await http.post(
      Uri.parse('$baseUrl/messages/$targetUsername'),
      headers: await _headers(withAuth: true),
      body: jsonEncode({'text': text}),
    );
    if (res.statusCode == 201) return jsonDecode(res.body);
    throw Exception('Gagal mengirim pesan');
  }

  static Future<List<Map<String, dynamic>>> getNotifications() async {
    final res = await http.get(
      Uri.parse('$baseUrl/notifications'),
      headers: await _headers(withAuth: true),
    );
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    }
    throw Exception('Gagal memuat notifikasi');
  }
}