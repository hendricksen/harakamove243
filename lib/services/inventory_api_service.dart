import 'dart:convert';
import 'api_client.dart';
import 'api_config.dart';

class InventoryApiService {
  final ApiClient _client = ApiClient(baseUrl: ApiConfig.baseUrl);

  Future<List<Map<String, dynamic>>> fetchCartons({String? userId}) async {
    try {
      String path = '/api/cartons';
      if (userId != null && userId.isNotEmpty) {
        path += '?user.id=$userId';
      }
      final res = await _client.get(path);
      if (res.statusCode != 200) {
        throw Exception('Failed to load cartons: ${res.statusCode}');
      }
      final List<dynamic> data = jsonDecode(res.body)['hydra:member'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> createCarton(Map<String, dynamic> payload) async {
    final res = await _client.post('/api/cartons', body: payload);
    if (res.statusCode != 201) {
      throw Exception('Failed to create carton: ${res.statusCode}');
    }
    return jsonDecode(res.body);
  }

  Future<List<Map<String, dynamic>>> fetchItems(String cartonId) async {
    try {
      final res = await _client.get('/api/inventory_items?carton.id=$cartonId');
      if (res.statusCode != 200) {
        throw Exception('Failed to load items: ${res.statusCode}');
      }
      final List<dynamic> data = jsonDecode(res.body)['hydra:member'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> addItem(String cartonId, Map<String, dynamic> payload) async {
    final res = await _client.post('/api/inventory_items', body: {...payload, 'carton': '/api/cartons/$cartonId'});
    if (res.statusCode != 201) {
      throw Exception('Failed to add item: ${res.statusCode}');
    }
    return jsonDecode(res.body);
  }
}
