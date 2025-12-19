import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/sensor_model.dart';
import '../models/message_model.dart';

class ApiService {
  static const String baseUrl = 'http://172.29.26.226:5000/api';

  static Future<Map<String, dynamic>> register(
    User user,
    String password,
    String confirmPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': user.name,
          'email': user.email,
          'password': password,
          'password_confirmation': confirmPassword,
        }),
      );

      final responseData = jsonDecode(response.body);
      print('Response body: $responseData'); // 🔍 debugging

      if (response.statusCode == 201 || response.statusCode == 200) {
        final userData = responseData['user'];
        if (userData == null) {
          throw Exception("User data tidak ditemukan di response");
        }

        return {
          'status': responseData['status'],
          'user': User.fromJson(userData),
          'message': responseData['message'] ?? 'Registrasi berhasil',
        };
      } else {
        return {
          'status': responseData['status'] ?? false,
          'message': responseData['message'] ?? 'Registrasi gagal',
          'errors': responseData['errors'] ?? {},
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['status'] == true) {
        return {
          'status': true,
          // 🔑 CRITICAL FIX: Extract and include the token
          'token': responseData['token'],
          'user': User.fromJson(responseData['user']),
          'message': responseData['message'] ?? 'Login berhasil',
        };
      } else {
        return {
          'status': false,
          'message': responseData['message'] ?? 'Email atau password salah',
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  static Future<List<SensorData>> fetchSensorData(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_sensor_data'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body)['data'];
        return data.map((e) => SensorData.fromJson(e)).toList();
      } else {
        throw Exception('Gagal load sensor: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Map<String, dynamic>> controlActuator(
    String name,
    bool state,
    String token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/control_actuator'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({"name": name, "state": state ? "ON" : "OFF"}),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } catch (e) {
      return {"status": false, "message": "Gagal mengirim perintah: $e"};
    }
  }

  static Future<Map<String, dynamic>> getUserMessages(String userId, String token) async {
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/user/messages"),
        headers: {
          "Authorization": "Bearer $token",
          "X-User-ID": userId, // Flask mengambil ID dari header ini
          "Accept": "application/json",
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // 🔑 Kita return data mentah saja agar di UI lebih fleksibel mengeceknya
        return data; 
      }
      return {"messages": []};
    } catch (e) {
      return {"messages": []};
    }
  }

  static Future<Map<String, dynamic>> getAdminStats(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/admin"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"error": "Gagal mengambil data: ${response.body}"};
      }
    } catch (e) {
      return {"error": "Terjadi kesalahan: $e"};
    }
  }

static Future<Map<String, dynamic>> updateUserStatus(int userId, String status, String token) async {
  try {
    // Ganti .patch menjadi .post
    final response = await http.post( 
      Uri.parse("$baseUrl/admin/user/$userId/status"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"status": status}),
    );

    print("Debug Status Code: ${response.statusCode}");
    return jsonDecode(response.body);
  } catch (e) {
    return {"status": false, "message": "Error: $e"};
  }
}

static Future<Map<String, dynamic>> getUsers(String token) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    print("Response status: ${response.statusCode}");
    print("Response body: ${response.body}");
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // langsung kembalikan Map, termasuk key "users"
      return {
        "status": data["status"] ?? false,
        "users": List<Map<String, dynamic>>.from(data["users"] ?? [])
      };
    } else {
      return {
        "status": false,
        "error": 'Gagal load users: ${response.body}'
      };
    }
  } catch (e) {
    print("Error getUsers: $e");
    return {
      "status": false,
      "error": "Terjadi kesalahan: $e"
    };
  }
}

static Future<Map<String, dynamic>> sendAdminMessage(int userId, String message, String token) async {
  try {
    final response = await http.post(
      Uri.parse("$baseUrl/admin/user/$userId/message"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"message": message}),
    );

    return jsonDecode(response.body);
  } catch (e) {
    return {"status": false, "message": "Gagal mengirim pesan: $e"};
  }
}
}
