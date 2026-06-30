import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceHelper {
  static const _authTokenKey = 'authToken';
  static const _userImageKey = 'userImage';

  Future<void> setAuthToken(String token) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_authTokenKey, token);
  }

  Future<String?> getAuthToken() async {
    final preferences = await SharedPreferences.getInstance();
    final token = preferences.getString(_authTokenKey);
    if (token != null && token.isNotEmpty) {
      return token;
    }

    final userData = preferences.getString('userData');
    if (userData == null || userData.isEmpty) {
      return null;
    }

    try {
      final decoded = json.decode(userData);
      return decoded is Map<String, dynamic>
          ? decoded['token']?.toString()
          : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> setUserImage(String imageUrl) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userImageKey, imageUrl);
  }

  Future<String?> getUserImage() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_userImageKey);
  }
}
