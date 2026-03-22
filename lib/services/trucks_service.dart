import 'dart:convert';
import 'api_client.dart';
import 'api_config.dart';

class TrucksService {
  final ApiClient _client = ApiClient(baseUrl: ApiConfig.baseUrl);

  Future<List<Map<String, dynamic>>> fetchAll() async {
    try {
      final res = await _client.get('/api/trucks');
      if (res.statusCode != 200) {
        throw Exception('Failed to load trucks: ${res.statusCode}');
      }
      final List<dynamic> data = jsonDecode(res.body)['hydra:member'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      // Mode offline : retourne vide
      return [];
    }
  }

  Future<Map<String, dynamic>> fetchOne(String id) async {
    try {
      final res = await _client.get('/api/trucks/$id');
      if (res.statusCode != 200) {
        throw Exception('Failed to load truck: ${res.statusCode}');
      }
      return jsonDecode(res.body);
    } catch (e) {
      throw Exception('Failed to fetch truck: $e');
    }
  }
}
