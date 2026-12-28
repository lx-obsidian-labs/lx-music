import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lx_music/services/lx_api_client.dart';

void main() {
  group('LxApiClient', () {
    test('login stores the bearer token and currentUser sends it', () async {
      final requests = <http.Request>[];
      final client = LxApiClient(
        baseUri: Uri.parse('https://api.lxmusic.test'),
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path == '/api/auth/login') {
            return http.Response(jsonEncode({
              'token': 'session-token',
              'user': {'id': 7, 'username': 'listener', 'role': 'listener'}
            }), 200);
          }
          return http.Response(jsonEncode({
            'user': {'id': 7, 'username': 'listener', 'role': 'listener'}
          }), 200);
        }),
      );

      await client.login(email: 'listener@example.com', password: 'secret');
      await client.currentUser();

      expect(requests.last.headers['Authorization'], 'Bearer session-token');
      client.close();
    });

    test('surfaces API error messages', () async {
      final client = LxApiClient(
        baseUri: Uri.parse('https://api.lxmusic.test'),
        client: MockClient((_) async =>
            http.Response(jsonEncode({'error': 'Invalid credentials'}), 401)),
      );

      await expectLater(
        client.login(email: 'bad@example.com', password: 'bad'),
        throwsA(isA<LxApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      client.close();
    });
  });
}
