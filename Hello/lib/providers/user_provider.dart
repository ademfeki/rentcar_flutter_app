import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

class UserProvider extends ChangeNotifier {
  User? _user;
  bool _isLoggedIn = false;

  User? get user => _user;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> loadUser() async {
    final data = await StorageService.loadUser();
    if (data != null) {
      _user = User.fromJson(data);
    }
    _isLoggedIn = await StorageService.isLoggedIn();
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final data = await StorageService.loadUser();
    if (data == null) return false;

    final savedUser = User.fromJson(data);

    if (savedUser.username == username && savedUser.password == password) {
      _user = savedUser;
      _isLoggedIn = true;
      await StorageService.setLoggedIn(true);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> register(String username, String password) async {
    _user = User(username: username, password: password);
    await StorageService.saveUser(_user!.toJson());
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    _isLoggedIn = false;
    await StorageService.setLoggedIn(false);
    notifyListeners();
  }
}
