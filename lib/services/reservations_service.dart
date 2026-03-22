import 'dart:convert';
import 'api_client.dart';
import 'api_config.dart';

class ReservationsService {
  final ApiClient _client = ApiClient(baseUrl: ApiConfig.baseUrl);

  Future<List<Map<String, dynamic>>> fetchAll({String? createdBy}) async {
    try {
      String path = '/api/reservations';
      if (createdBy != null && createdBy.isNotEmpty) {
        path += '?createdBy=$createdBy';
      }
      final res = await _client.get(path);
      if (res.statusCode != 200) {
        throw Exception('Failed to load reservations: ${res.statusCode}');
      }
      final List<dynamic> data = jsonDecode(res.body)['hydra:member'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> payload) async {
    final res = await _client.post('/api/reservations', body: payload);
    if (res.statusCode != 201) {
      throw Exception('Failed to create reservation: ${res.statusCode}');
    }
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> updateStatus(String id, String status) async {
    final res = await _client.put('/api/reservations/$id', body: {'status': status});
    if (res.statusCode != 200) {
      throw Exception('Failed to update reservation: ${res.statusCode}');
    }
    return jsonDecode(res.body);
  }

  Future<void> delete(String id) async {
    final res = await _client.delete('/api/reservations/$id');
    if (res.statusCode != 204) {
      throw Exception('Failed to delete reservation: ${res.statusCode}');
    }
  }
}
