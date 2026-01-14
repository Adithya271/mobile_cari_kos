import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class APIService {
  static const String baseUrl = 'https://adithyainfokos.online/api';
  static String token = "";
  static String nama = "";
  static String userEmail = "";
  static String nomorHp = "";
  static String? profilGambar = "";
  static int idUser = 0;

  static Future<Map<String, dynamic>> loginpencari(
      String email, String password) async {
    final apiUrl = Uri.parse('$baseUrl/loginpencari');

    final response = await http.post(
      apiUrl,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    final responseData = json.decode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      // Login success
      token = responseData['data']['token'];

      // Additional user data
      idUser = responseData['data']['id'];
      nama = responseData['data']['nama'];
      userEmail = responseData['data']['email'];
      nomorHp = responseData['data']['nomorHp'];
      profilGambar = responseData['data']['profilGambar'];

      // Save the token to shared preferences
      await saveTokenToPreferences(token);

      return {'success': true, 'token': token};
    } else {
      // Login failed
      String errorMessage = responseData['message'] ?? 'Login failed';
      return {'success': false, 'message': errorMessage};
    }
  }

  // Save the token to shared preferences
  static Future<void> saveTokenToPreferences(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('token', token);
  }

  static Future<Map<String, dynamic>> getUserPencari() async {
    final apiUrl = Uri.parse('$baseUrl/userpencari');

    try {
      final response = await http.get(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = json.decode(response.body);

      print('Response Body: ${response.body}');
      print('Status Code: ${response.statusCode}');

      if (response.statusCode == 200 &&
          responseData['respon_status']['status'] == "SUCCESS") {
        // User data fetched successfully
        List<dynamic> records = responseData['data']['records'];

        

        // Find the user data for the logged-in user
        Map<String, dynamic> userData = {};
        for (var record in records) {
          if (record['email'] == userEmail) {
            userData = record;
            break;
          }
        }

        if (userData.isNotEmpty) {
          // Extract nomorHp from userData
          String nomorHp = userData['nomorHp'];
          print('nomorHp: $nomorHp');

          return {
            'success': true,
            'userData': userData,
            'nomorHp': nomorHp,
          };
        } else {

          return {'success': false, 'message': 'User data not found'};
        }
      } else {

        String errorMessage = responseData['respon_status']['message'] ??
            'Failed to fetch user data';
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'message': 'Error occurred'};
    }
  }

//pemilik
  static Future<Map<String, dynamic>> loginpemilik(
      String email, String password) async {
    final apiUrl = Uri.parse('$baseUrl/loginpemilik');

    final response = await http.post(
      apiUrl,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    final responseData = json.decode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      // Login success
      token = responseData['data']['token'];

      // user data
      idUser = responseData['data']['id'];
      nama = responseData['data']['nama'];
      userEmail = responseData['data']['email'];
      nomorHp = responseData['data']['nomorHp'];
      profilGambar = responseData['data']['profilGambar'];

      await saveTokenToPreferences(token);

      return {'success': true, 'token': token};
    } else {
      print('Error response: ${response.body}');
      String errorMessage = responseData['message'] ?? 'Login failed';
      return {'success': false, 'message': errorMessage};
    }
  }

  static Future<Map<String, dynamic>> getUserPemilik() async {
    final apiUrl = Uri.parse('$baseUrl/userpemilik');

    try {
      final response = await http.get(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = json.decode(response.body);

      print('Response Body: ${response.body}');
      print('Status Code: ${response.statusCode}');

      if (response.statusCode == 200 &&
          responseData['respon_status']['status'] == "SUCCESS") {
        // User data fetched successfully
        List<dynamic> records = responseData['data']['records'];

        // Find the user data for the logged-in user
        Map<String, dynamic> userData = {};
        for (var record in records) {
          if (record['email'] == userEmail) {
            userData = record;
            break;
          }
        }

        if (userData.isNotEmpty) {
          // Extract nomorHp from userData
          String nomorHp = userData['nomorHp'];
          print('nomorHp: $nomorHp');

          return {
            'success': true,
            'userData': userData,
            'nomorHp': nomorHp,
          };
        } else {
          // User data not found for the logged-in user
          return {'success': false, 'message': 'User data not found'};
        }
      } else {
        // Failed to fetch user data
        String errorMessage = responseData['respon_status']['message'] ??
            'Failed to fetch user data';
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'message': 'Error occurred'};
    }
  }

//register
  static Future<Map<String, dynamic>> registerpemilik(
      String nama, String email, String password, String nomorHp) async {
    final apiUrl = Uri.parse('$baseUrl/registerpemilik');

    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    final bodyData = {
      'nama': nama,
      'email': email,
      'nomorHp': nomorHp,
      'password': password,
      'role': 'pemilik',
    };

    try {
      final response = await http.post(
        apiUrl,
        headers: headers,
        body: json.encode(bodyData),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        print('Error response: ${response.body}');
        return {'success': false, 'message': 'Error occurred'};
      }
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'message': 'Error occurred'};
    }
  }

  static Future<Map<String, dynamic>> registerpencari(
      String nama, String email, String password, String nomorHp) async {
    final apiUrl = Uri.parse('$baseUrl/registerpencari');

    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    final bodyData = {
      'nama': nama,
      'email': email,
      'nomorHp': nomorHp,
      'password': password,
      'role': 'pencari',
    };

    try {
      final response = await http.post(
        apiUrl,
        headers: headers,
        body: json.encode(bodyData),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        print('Error response: ${response.body}');
        return {'success': false, 'message': 'Error occurred'};
      }
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'message': 'Error occurred'};
    }
  }

//logout

  static Future<void> removeTokenFromPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
  }

  static Future<Map<String, dynamic>> logout() async {
    final apiUrl = Uri.parse('$baseUrl/logout');

    try {
      final response = await http.get(
        apiUrl,
        headers: {'Authorization': 'Bearer $token'},
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        token = '';
        nama = '';
        userEmail = '';

        await removeTokenFromPreferences();

        print('Logout successful');
        return {'success': true, 'message': 'Successfully logged out.'};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Logout failed'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Logout failed due to network error.'
      };
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
      String email, String password) async {
    final apiUrl = Uri.parse('$baseUrl/resetpassword');

    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    final bodyData = {
      'email': email,
      'password': password,
    };

    try {
      final response = await http.post(
        apiUrl,
        headers: headers,
        body: json.encode(bodyData),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        print('Error response: ${response.body}');
        return {'success': false, 'message': 'Error occurred'};
      }
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'message': 'Error occurred'};
    }
  }
}
