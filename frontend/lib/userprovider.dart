import 'package:flutter/material.dart';
import 'package:my_flutter_app/user.dart';

class UserProvider with ChangeNotifier {
  UserCredentials? _user;

  UserCredentials? get user => _user;

  void setUser(UserCredentials user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }
}
