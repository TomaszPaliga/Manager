import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'token_store.dart';

typedef JsonMap = Map<String, dynamic>;

// Talks to server/serve.dart. Knows HTTP and JSON, nothing about models.
// The client is passed in so tests can use MockClient.
class ManagerApi {
  ManagerApi(
    this._client, {
    required this.baseUrl,
    required this._tokenStore,
    this.timeout = const Duration(seconds: 5),
  });

  final http.Client _client;
  final String baseUrl;
  final TokenStore _tokenStore;
  final Duration timeout;

  // Set in main.dart, called when the server says the token is no longer
  // valid (for example after the server was restarted)
  void Function()? onUnauthorized;

  Future<JsonMap> login(String username, String password) async {
    final response = await _send(
      'POST',
      '/login',
      body: {'username': username, 'password': password},
      signedIn: false,
    );
    return _decodeMap(response);
  }

  Future<void> logout() async {
    // No onUnauthorized here, we are logging out anyway
    await _send('POST', '/logout', reportUnauthorized: false);
  }

  Future<List<JsonMap>> fetchTransactions() async {
    return _decodeList(await _send('GET', '/transactions'));
  }

  Future<JsonMap> createTransaction(JsonMap json) async {
    return _decodeMap(await _send('POST', '/transactions', body: json));
  }

  Future<JsonMap> updateTransaction(String id, JsonMap json) async {
    final path = '/transactions/${Uri.encodeComponent(id)}';
    return _decodeMap(await _send('PUT', path, body: json));
  }

  Future<void> deleteTransaction(String id) async {
    await _send('DELETE', '/transactions/${Uri.encodeComponent(id)}');
  }

  Future<List<JsonMap>> fetchBudgets() async {
    return _decodeList(await _send('GET', '/budgets'));
  }

  // null when there is no receipt (the server answers 404)
  Future<Uint8List?> fetchReceipt(String transactionId) async {
    try {
      final response = await _send('GET', _receiptPath(transactionId));
      return response.bodyBytes;
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  Future<void> uploadReceipt(
    String transactionId,
    Uint8List bytes,
    String contentType,
  ) async {
    await _send(
      'PUT',
      _receiptPath(transactionId),
      bytes: bytes,
      bytesType: contentType,
    );
  }

  String _receiptPath(String transactionId) =>
      '/transactions/${Uri.encodeComponent(transactionId)}/receipt';

  // body is sent as JSON, bytes as they are (for photos)
  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
    List<int>? bytes,
    String? bytesType,
    bool signedIn = true,
    bool reportUnauthorized = true,
  }) async {
    final headers = {'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }
    if (bytes != null) {
      headers['Content-Type'] = bytesType ?? 'application/octet-stream';
    }
    if (signedIn) {
      final token = await _tokenStore.read();
      if (token == null) {
        throw const ApiException(401, 'Not signed in');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final uri = Uri.parse('$baseUrl$path');
    final Object? encoded = bytes ?? (body == null ? null : jsonEncode(body));
    final request = switch (method) {
      'GET' => _client.get(uri, headers: headers),
      'POST' => _client.post(uri, headers: headers, body: encoded),
      'PUT' => _client.put(uri, headers: headers, body: encoded),
      'DELETE' => _client.delete(uri, headers: headers),
      _ => throw ArgumentError.value(method, 'method'),
    };
    // Throws TimeoutException when the server doesn't answer in time
    final response = await request.timeout(timeout);

    if (response.statusCode == 401 && signedIn) {
      await _tokenStore.clear();
      if (reportUnauthorized) {
        onUnauthorized?.call();
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        response.statusCode,
        '$method $path returned ${response.statusCode}',
      );
    }
    return response;
  }

  // utf8.decode instead of response.body, otherwise Polish letters can break
  Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  JsonMap _decodeMap(http.Response response) {
    final json = _decode(response);
    if (json is! JsonMap) {
      throw const FormatException('Expected a JSON object');
    }
    return json;
  }

  List<JsonMap> _decodeList(http.Response response) {
    final json = _decode(response);
    if (json is! List) {
      throw const FormatException('Expected a JSON list');
    }
    return json.whereType<JsonMap>().toList();
  }
}
