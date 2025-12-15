import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  // --------------------------
  // USER
  // --------------------------
  static const String userKey = "app_user";
  static const String isLoggedInKey = "is_logged_in";

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await _prefs;
    prefs.setString(userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> loadUser() async {
    final prefs = await _prefs;
    String? data = prefs.getString(userKey);
    if (data == null) return null;
    return jsonDecode(data);
  }

  static Future<void> setLoggedIn(bool value) async {
    final prefs = await _prefs;
    prefs.setBool(isLoggedInKey, value);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await _prefs;
    return prefs.getBool(isLoggedInKey) ?? false;
  }

  static Future<void> saveList(
      String key, List<Map<String, dynamic>> list) async {
    final prefs = await _prefs;
    prefs.setString(key, jsonEncode(list));
  }

  static Future<List<Map<String, dynamic>>> loadList(String key) async {
    final prefs = await _prefs;
    String? data = prefs.getString(key);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  static Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }

  static Future<void> initSampleDataIfEmpty() async {
    final prefs = await _prefs;

    if (!prefs.containsKey("cars_list")) {
      await saveList("cars_list", [
        {
          "id": "c1",
          "brand": "Toyota",
          "model": "Corolla",
          "year": 2020,
          "pricePerDay": 80.0,
          "available": true,
          "imageUrl":
              "https://catalogue.automobile.tn/big/2024/07/47180.jpg?t=1",
        },
        {
          "id": "c2",
          "brand": "BMW",
          "model": "X5",
          "year": 2022,
          "pricePerDay": 150.0,
          "available": false,
          "imageUrl":
              "https://www.automobile-magazine.fr/asset/cms/580x326/240327/config/187173/bmw-x5-xdrive30d-289-min.JPG",
        },
      ]);
    }

    // --------------------------
    // CLIENTS
    // --------------------------
    if (!prefs.containsKey("clients_list")) {
      await saveList("clients_list", [
        {
          "id": "cl1",
          "fullName": "Ahmed Ben Ali",
          "phone": "22222222",
          "email": "ahmed@gmail.com",
          "cin": "12345678",
          "address": "Tunis",
        },
        {
          "id": "cl2",
          "fullName": "Sami Trabelsi",
          "phone": "99999999",
          "email": "sami@gmail.com",
          "cin": "87654321",
          "address": "Sousse",
        },
      ]);
    }

    // --------------------------
    // CONTRACTS
    // --------------------------
    if (!prefs.containsKey("contracts_list")) {
      await saveList("contracts_list", [
        {
          "id": "ct1",
          "carId": "c1",
          "clientId": "cl1",
          "startDate": "2025-01-01",
          "endDate": "2025-01-05",
          "deposit": 300.0,
          "status": "active",
        },
        {
          "id": "ct2",
          "carId": "c2",
          "clientId": "cl2",
          "startDate": "2025-01-03",
          "endDate": "2025-01-06",
          "deposit": 200.0,
          "status": "completed",
        },
      ]);
    }
  }
}
