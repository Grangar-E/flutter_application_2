import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> getLatestRates(String base) async {
    final uri = Uri.https('open.er-api.com', '/v6/latest/$base');

    http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('Превышено время ожидания запроса');
    } catch (_) {
      throw const ApiException('Нет подключения к интернету');
    }

    if (response.statusCode != 200) {
      throw ApiException('Ошибка сервера: HTTP ${response.statusCode}');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw const ApiException('Сервер вернул некорректный JSON');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Неверный формат ответа');
    }

    if (decoded['result'] != 'success') {
      throw ApiException(
        'API вернул ошибку: ${decoded['error-type'] ?? 'unknown'}',
      );
    }

    return decoded;
  }
}