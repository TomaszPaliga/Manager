import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:manager/data/services/manager_api.dart';
import 'package:manager/data/services/token_store.dart';

ManagerApi _api(MockClientHandler handler) {
  return ManagerApi(
    MockClient(handler),
    baseUrl: 'http://test',
    tokenStore: MemoryTokenStore('abc'),
  );
}

void main() {
  test('uploadReceipt sends the raw photo with its type', () async {
    http.Request? sent;
    final api = _api((request) async {
      sent = request;
      return http.Response('', 204);
    });

    await api.uploadReceipt('tx-1', Uint8List.fromList([7, 8]), 'image/png');

    expect(sent!.method, 'PUT');
    expect(sent!.url.path, '/transactions/tx-1/receipt');
    expect(sent!.headers['Content-Type'], startsWith('image/png'));
    expect(sent!.bodyBytes, [7, 8]);
  });

  test('no receipt on the server is null, not an error', () async {
    final api = _api((request) async => http.Response('', 404));

    expect(await api.fetchReceipt('tx-1'), isNull);
  });
}
