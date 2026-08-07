import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  // Points at the local dev server in server/app.py.
  // - Android emulator can't reach the host's "localhost" directly; 10.0.2.2
  //   is the special alias Android emulators use to reach the host machine.
  // - iOS simulator / web / desktop can use localhost directly.
  // - Running on a REAL physical device: replace this with your computer's
  //   LAN IP (e.g. http://192.168.1.42:5000) and make sure the phone is on
  //   the same Wi-Fi network as the server.
  static String get _host {
    if (kIsWeb) return "localhost";
    if (Platform.isAndroid) return "10.0.2.2";
    return "localhost";
  }

  // Reusable base URL (no path) for other backend calls, e.g. travel_plan_page.dart.
  static String get devServerBase => "http://$_host:5000";

  static Uri get _baseUrl => Uri.parse("http://$_host:5000/predict");

  static Future<Map<String, dynamic>> getPrediction(Map<String, dynamic> data) async {
    final response = await http
        .post(
          _baseUrl,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to fetch prediction");
    }
  }
}