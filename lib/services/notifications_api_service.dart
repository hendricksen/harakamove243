import 'dart:convert';
import 'api_client.dart';
import 'api_config.dart';

class NotificationsApiService {
  final ApiClient _client = ApiClient(baseUrl: ApiConfig.baseUrl);

  Future<List<Map<String, dynamic>>> fetchAll({String? userId}) async {
    try {
      String path = '/api/notifications';
      if (userId != null && userId.isNotEmpty) {
        path += '?user.id=$userId';
      }
      final res = await _client.get(path);
      if (res.statusCode != 200) {
        throw Exception('Failed to load notifications: ${res.statusCode}');
      }
      final List<dynamic> data = jsonDecode(res.body)['hydra:member'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> payload) async {
    final res = await _client.post('/api/notifications', body: payload);
    if (res.statusCode != 201) {
      throw Exception('Failed to create notification: ${res.statusCode}');
    }
    return jsonDecode(res.body);
  }

  Future<void> markAsRead(String id) async {
    final res = await _client.put('/api/notifications/$id', body: {'isRead': true});
    if (res.statusCode != 200) {
      throw Exception('Failed to mark notification as read: ${res.statusCode}');
    }
  }
}
