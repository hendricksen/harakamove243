import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({required this.baseUrl, this.defaultHeaders = const {}})
      : _httpClient = http.Client();

  final String baseUrl;
  final Map<String, String> defaultHeaders;
  final http.Client _httpClient;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/ld+json',
        ...defaultHeaders,
      };

  Future<http.Response> get(String path, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path');
    return _httpClient.get(uri, headers: {..._headers, ...?headers});
  }

  Future<http.Response> post(String path, {Map<String, String>? headers, Object? body}) async {
    final uri = Uri.parse('$baseUrl$path');
    return _httpClient.post(
      uri,
      headers: {..._headers, ...?headers},
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> put(String path, {Map<String, String>? headers, Object? body}) async {
    final uri = Uri.parse('$baseUrl$path');
    return _httpClient.put(
      uri,
      headers: {..._headers, ...?headers},
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> delete(String path, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path');
    return _httpClient.delete(uri, headers: {..._headers, ...?headers});
  }
}
