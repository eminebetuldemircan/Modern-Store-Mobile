import 'package:flutter/material.dart';
import 'api_service.dart';

class AuthManager extends ChangeNotifier {
  static final AuthManager _instance = AuthManager._internal();
  factory AuthManager() => _instance;
  AuthManager._internal();

  bool get isLoggedIn => ApiService.loggedInUserId != null;
  String? get userName => ApiService.loggedInUserName;
  String? get userId => ApiService.loggedInUserId;

  void login(String userId, String userName) {
    ApiService.loggedInUserId = userId;
    ApiService.loggedInUserName = userName;
    notifyListeners();
  }

  void logout() {
    ApiService.loggedInUserId = null;
    ApiService.loggedInUserName = null;
    ApiService.activeCartId = null;
    notifyListeners();
  }

  // Profil bilgilerini güncellemek için
  void updateUserName(String newName) {
    ApiService.loggedInUserName = newName;
    notifyListeners();
  }
}
