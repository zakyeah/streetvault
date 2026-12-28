import 'package:flutter/material.dart';
import 'package:streetvault_mobile/core/services/auth_service.dart';
import 'package:streetvault_mobile/models/user.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _loading = false;

  User? get user => _user;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;

  Future<void> tryAutoLogin() async {
    if (await AuthService.isLoggedIn()) {
      try {
        _user = await AuthService.me();
        notifyListeners();
      } catch (_) {
        await AuthService.logout();
      }
    }
  }

  Future<void> login(String email, String password) async {
    _loading = true;
    notifyListeners();
    try {
      final res = await AuthService.login(email, password);
      _user = User.fromJson(res['data']['user']);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> register(
      String name, String email, String password, String confirm) async {
    _loading = true;
    notifyListeners();
    try {
      await AuthService.register(name, email, password, confirm);
      await login(email, password);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _user = null;
    notifyListeners();
  }
}