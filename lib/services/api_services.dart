import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<double> fetchGoldPrice() async {
    final response = await http.get(
      Uri.parse('https://gold-price.vercel.app/api'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // SESUAIKAN FIELD INI DENGAN API KAMU
      return double.parse(data['price'].toString());
    } else {
      throw Exception('Failed to load price');
    }
  }
}