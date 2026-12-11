import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';

class ApiService {
  static const String _endpoint = 'https://dummyjson.com/products?limit=50';

  Future<List<ApiItem>> fetchItems() async {
    final response = await http.get(Uri.parse(_endpoint));

    if (response.statusCode == 200) {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      final List<dynamic> rawList = decoded['products'] ?? [];
      return rawList.map((item) => ApiItem.fromJson(item)).toList();
    } else {
      throw Exception(
          'Gagal mengambil data API (Status: ${response.statusCode})');
    }
  }
}
