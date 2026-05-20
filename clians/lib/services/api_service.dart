import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ── Base URL configuration ──────────────────────────────────────────────────
  //
  //  • Android emulator  → 10.0.2.2  (maps to host machine's localhost)
  //  • iOS simulator     → 127.0.0.1
  //  • Physical device   → use your machine's local IP (e.g. 192.168.1.34)
  //
  //  Change ONLY _host to switch environments:
  static const String _host = '10.169.210.185';
  static const int _port = 5001;
  static const String baseUrl = 'http://$_host:$_port/api';

  // ── Request timeout ─────────────────────────────────────────────────────────
  static const Duration _timeout = Duration(seconds: 15);

  // ── Token helpers ───────────────────────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  // ── Username helpers ─────────────────────────────────────────────────────────
  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  Future<void> setUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
  }

  // ── Role helpers ─────────────────────────────────────────────────────────────
  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  Future<void> setRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('role', role);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('username');
    await prefs.remove('role');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // ── Ping / health-check ─────────────────────────────────────────────────────
  /// Returns true if the API server is reachable, false otherwise.
  Future<bool> ping() async {
    try {
      final response = await http
          .get(Uri.parse('http://$_host:$_port/swagger/v1/swagger.json'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  // ── Error mapper ─────────────────────────────────────────────────────────────
  /// Extracts a human-readable message from the response body when possible,
  /// then falls back to generic messages for connection / timeout failures.
  Exception _mapError(dynamic e, [http.Response? response]) {
    if (e is SocketException || e is HttpException) {
      return Exception(
          'Cannot connect to server ($_host:$_port). '
          'Make sure the API is running and your device is on the same Wi-Fi network.');
    }
    if (e is TimeoutException) {
      return Exception(
          'Request timed out. The server may be slow or unreachable.');
    }
    if (response != null) {
      // Try to pull the "message" field out of the JSON body first
      String? serverMessage;
      try {
        final body = jsonDecode(response.body);
        serverMessage = (body['message'] ?? body['Message']) as String?;
      } catch (_) {
        // Body is not JSON — ignore
      }

      switch (response.statusCode) {
        case 400:
          return Exception(serverMessage ?? 'Bad request — please check your input.');
        case 401:
          return Exception(serverMessage ?? 'Session expired. Please log in again.');
        case 403:
          return Exception(
              serverMessage ?? 'Access denied. You do not have permission for this action.');
        case 404:
          return Exception(serverMessage ?? 'Resource not found.');
        case 409:
          return Exception(
              serverMessage ?? 'Conflict — this record may already exist.');
        case 500:
          return Exception(serverMessage ?? 'Server error. Please try again later.');
        default:
          return Exception(
              serverMessage ?? 'Server returned status ${response.statusCode}.');
      }
    }
    return Exception('An unexpected error occurred. Please try again.');
  }

  // ── GET ─────────────────────────────────────────────────────────────────────
  Future<dynamic> get(String endpoint) async {
    http.Response? response;
    try {
      response = await http
          .get(
            Uri.parse('$baseUrl/$endpoint'),
            headers: await _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        await logout();
        throw _mapError(null, response);
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return {};
        return jsonDecode(response.body);
      }
      throw _mapError(null, response);
    } on SocketException catch (e) {
      throw _mapError(e);
    } on TimeoutException catch (e) {
      throw _mapError(e);
    } on Exception catch (e) {
      if (e.toString().startsWith('Exception: ')) rethrow;
      throw _mapError(e, response);
    }
  }

  // ── POST ────────────────────────────────────────────────────────────────────
  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    http.Response? response;
    try {
      response = await http
          .post(
            Uri.parse('$baseUrl/$endpoint'),
            headers: await _getHeaders(),
            body: jsonEncode(data),
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        await logout();
        throw _mapError(null, response);
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return {};
        return jsonDecode(response.body);
      }
      throw _mapError(null, response);
    } on SocketException catch (e) {
      throw _mapError(e);
    } on TimeoutException catch (e) {
      throw _mapError(e);
    } on Exception catch (e) {
      if (e.toString().startsWith('Exception: ')) rethrow;
      throw _mapError(e, response);
    }
  }

  // ── PUT ─────────────────────────────────────────────────────────────────────
  Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    http.Response? response;
    try {
      response = await http
          .put(
            Uri.parse('$baseUrl/$endpoint'),
            headers: await _getHeaders(),
            body: jsonEncode(data),
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        await logout();
        throw _mapError(null, response);
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return {};
        return jsonDecode(response.body);
      }
      throw _mapError(null, response);
    } on SocketException catch (e) {
      throw _mapError(e);
    } on TimeoutException catch (e) {
      throw _mapError(e);
    } on Exception catch (e) {
      if (e.toString().startsWith('Exception: ')) rethrow;
      throw _mapError(e, response);
    }
  }

  // ── DELETE ──────────────────────────────────────────────────────────────────
  Future<dynamic> delete(String endpoint) async {
    http.Response? response;
    try {
      response = await http
          .delete(
            Uri.parse('$baseUrl/$endpoint'),
            headers: await _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        await logout();
        throw _mapError(null, response);
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return {};
        return jsonDecode(response.body);
      }
      throw _mapError(null, response);
    } on SocketException catch (e) {
      throw _mapError(e);
    } on TimeoutException catch (e) {
      throw _mapError(e);
    } on Exception catch (e) {
      if (e.toString().startsWith('Exception: ')) rethrow;
      throw _mapError(e, response);
    }
  }

  // ── High-level domain helpers ─────────────────────────────────────────────

  /// Login → returns the full auth response map {token, username, role}
  Future<Map<String, dynamic>> login(String username, String password) async {
    final data = await post('Auth/login', {
      'username': username,
      'password': password,
    });
    return Map<String, dynamic>.from(data as Map);
  }

  /// Register a new student account
  Future<void> register(String username, String password) async {
    await post('Auth/register', {
      'username': username,
      'password': password,
      'role': 'Student',
    });
  }

  /// Update the logged-in user's profile
  Future<void> updateProfile({
    String? newUsername,
    String? currentPassword,
    String? newPassword,
  }) async {
    await put('Auth/profile', {
      if (newUsername != null) 'newUsername': newUsername,
      if (currentPassword != null) 'currentPassword': currentPassword,
      if (newPassword != null) 'newPassword': newPassword,
    });
  }

  /// Fetch issues (students see only their own; IT Staff see all)
  Future<List<dynamic>> getIssues() async {
    final data = await get('Issues');
    return data as List<dynamic>;
  }

  /// Report a new issue
  Future<void> reportIssue({
    required String title,
    required String description,
    required String computerIdentifier,
  }) async {
    await post('Issues', {
      'title': title,
      'description': description,
      'computerIdentifier': computerIdentifier,
    });
  }

  /// Update an issue's status (IT Staff only)
  Future<void> updateIssueStatus(int id, String status) async {
    await put('Issues/$id/status', {'status': status});
  }

  /// Fetch notifications for the current user
  Future<List<dynamic>> getNotifications() async {
    final data = await get('Notifications');
    return data as List<dynamic>;
  }

  /// Mark a notification as read
  Future<void> markNotificationRead(int id) async {
    await put('Notifications/$id/read', {});
  }
}
