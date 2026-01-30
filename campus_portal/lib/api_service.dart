import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://tifaw.my.id/mobile_fajar/api_campusconnect';

  // ============ LOGIN ============
  static Future<Map<String, dynamic>> login(String nim, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nim': nim, 'password': password}),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // ============ REGISTER ============
  static Future<Map<String, dynamic>> register(
      String nim, String fullName, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'nim': nim,
          'full_name': fullName,
          'email': email,
          'password': password,
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // ============ ARTICLES ============
  static Future<Map<String, dynamic>> getArticles() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/articles.php'));
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> createArticle(
      int userId, String title, String content) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/articles.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'title': title,
          'content': content,
          'category': 'General',
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // UPDATE ARTICLE - TANPA STATIC
  Future<Map<String, dynamic>> updateArticle(
      int articleId, String title, String content) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/articles.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': articleId,
          'title': title,
          'content': content,
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteArticle(int articleId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/articles.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id': articleId}),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // ============ MESSAGES ============
  static Future<Map<String, dynamic>> getMessages(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages.php?user_id=$userId'),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> sendMessage(
      int senderId, int receiverId, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'sender_id': senderId,
          'receiver_id': receiverId,
          'message': message,
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteMessage(int messageId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/messages.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id': messageId}),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // ============ PROFILE ============
  static Future<Map<String, dynamic>> getUserProfile(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile.php?user_id=$userId'),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // UPDATE PROFILE - TANPA STATIC
  Future<Map<String, dynamic>> updateProfile(
      int userId, String fullName, String email, String phone) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/profile.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'full_name': fullName,
          'email': email,
          'phone': phone,
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }

  // ============ CONTACTS ============
  static Future<Map<String, dynamic>> getContacts(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/contacts.php?user_id=$userId'),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Connection failed: $e'};
    }
  }
}