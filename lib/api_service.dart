import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static final Uri _baseUrl = Uri.parse("http://10.10.150.126:5000/predict");

  static Future<Map<String, dynamic>> getPrediction(Map<String, dynamic> data) async {
    final response = await http.post(
      _baseUrl,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to fetch prediction");
    }
  }
}