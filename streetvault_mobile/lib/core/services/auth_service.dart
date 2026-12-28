import 'package:shared_preferences/shared_preferences.dart';
import 'package:streetvault_mobile/core/constants/api_constants.dart';
import 'package:streetvault_mobile/core/services/api_client.dart';
import 'package:streetvault_mobile/models/user.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await ApiClient.post(
      ApiConstants.login,
      {'email': email, 'password': password},
      auth: false,
    );
    final token = res['data']['token'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    return res;
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password, String passwordConfirmation) async {
    return ApiClient.post(
      ApiConstants.register,
      {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      auth: false,
    );
  }

  static Future<User> me() async {
    final res = await ApiClient.get(ApiConstants.me);
    return User.fromJson(res['data']);
  }

  static Future<void> logout() async {
    try {
      await ApiClient.post(ApiConstants.logout, {});
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }
}