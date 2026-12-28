import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lx_music/services/lx_api_client.dart';
import 'package:lx_music/models/models.dart';

class MemoryTokenStore implements LxTokenStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String token) async => value = token;
  @override
  Future<void> clear() async => value = null;
}

void main() {
  group('LxApiClient', () {
    test('login stores the bearer token and currentUser sends it', () async {
      final requests = <http.Request>[];
      final tokenStore = MemoryTokenStore();
      final client = LxApiClient(
        tokenStore: tokenStore,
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
      expect(tokenStore.value, 'session-token');
      final restoredClient = LxApiClient(
        baseUri: Uri.parse('https://api.lxmusic.test'),
        tokenStore: tokenStore,
        client: MockClient((request) async {
          requests.add(request);
          return http.Response(jsonEncode({'user': {'id': 7}}), 200);
        }),
      );
      await restoredClient.restoreSession();
      await restoredClient.currentUser();

      expect(requests.last.headers['Authorization'], 'Bearer session-token');
      await restoredClient.clearSession();
      expect(tokenStore.value, isNull);
      client.close();
      restoredClient.close();
    });

    test('builds remote stream URLs under the configured API base path', () {
      final client = LxApiClient(baseUri: Uri.parse('https://api.lxmusic.test/v1/'));
      expect(client.streamUrl('track 42'), 'https://api.lxmusic.test/v1/api/tracks/track%2042/stream');
      client.close();
    });

    test('maps remote catalogue rows without a local file path', () {
      final track = Track.fromRemote({
        'id': 42,
        'title': 'Night Drive',
        'artist_id': 9,
        'artist_name': 'LX Artist',
        'artist_username': 'lxartist',
        'genre': 'Electronic',
        'duration_seconds': 215,
        'plays': 12,
        'created_at': '2026-12-28T10:00:00.000Z',
      }, streamUrl: 'https://api.lxmusic.test/api/tracks/42/stream');

      expect(track.id, '42');
      expect(track.isRemote, isTrue);
      expect(track.filePath, isEmpty);
      expect(track.durationMs, 215000);
      expect(track.artistProfileId, '9');
      expect(track.status, 'remote');
    });

    test('artist profile creation uses the authenticated API', () async {
      final tokenStore = MemoryTokenStore()..value = 'artist-session';
      final client = LxApiClient(
        baseUri: Uri.parse('https://api.lxmusic.test'),
        tokenStore: tokenStore,
        client: MockClient((request) async {
          expect(request.url.path, '/api/artists');
          expect(request.headers['Authorization'], 'Bearer artist-session');
          expect(jsonDecode(request.body), {
            'artist_name': 'LX Artist',
            'bio': 'Independent creator',
          });
          return http.Response(jsonEncode({'id': 12, 'artist_name': 'LX Artist'}), 201);
        }),
      );

      await client.restoreSession();
      final profile = await client.createArtistProfile(
        artistName: ' LX Artist ',
        bio: ' Independent creator ',
      );
      expect(profile['id'], 12);
      client.close();
    });

    test('creates an artist profile only when one does not exist', () async {
      final requests = <http.Request>[];
      final client = LxApiClient(
        baseUri: Uri.parse('https://api.lxmusic.test'),
        tokenStore: MemoryTokenStore()..value = 'artist-session',
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path == '/api/me/artist') {
            return http.Response(jsonEncode({'error': 'Artist profile not found'}), 404);
          }
          return http.Response(jsonEncode({
            'id': 23,
            'artist_name': 'LX Artist',
            'bio': 'Independent creator',
          }), 201);
        }),
      );

      await client.restoreSession();
      final profile = await client.ensureArtistProfile(
        artistName: 'LX Artist',
        bio: 'Independent creator',
      );

      expect(profile['id'], 23);
      expect(requests.map((request) => request.url.path), [
        '/api/me/artist',
        '/api/artists',
      ]);
      expect(requests.every((request) =>
          request.headers['Authorization'] == 'Bearer artist-session'), isTrue);
      client.close();
    });

    test('surfaces API error messages', () async {
      final client = LxApiClient(
        baseUri: Uri.parse('https://api.lxmusic.test'),
        tokenStore: MemoryTokenStore(),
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
