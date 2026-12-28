import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Configured at build time:
/// flutter build apk --dart-define=LX_API_BASE_URL=https://api.example.com
class LxApiConfig {
  static const String rawBaseUrl = String.fromEnvironment('LX_API_BASE_URL');

  static Uri get baseUri {
    final value = rawBaseUrl.trim();
    if (value.isEmpty) {
      throw StateError('LX_API_BASE_URL is not configured for this build.');
    }
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw StateError('LX_API_BASE_URL must be a valid HTTP(S) URL.');
    }
    if (uri.scheme != 'https' &&
        uri.host != 'localhost' &&
        uri.host != '10.0.2.2' &&
        uri.host != '127.0.0.1') {
      throw StateError('Non-local LX Music API endpoints must use HTTPS.');
    }
    return uri.replace(path: uri.path.replaceFirst(RegExp(r'/+$'), ''));
  }
}

abstract class LxTokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureLxTokenStore implements LxTokenStore {
  SecureLxTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'lx_music_api_token';

  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class LxApiException implements Exception {
  final int statusCode;
  final String message;
  LxApiException(this.statusCode, this.message);

  @override
  String toString() => 'LX Music API ($statusCode): $message';
}

/// Thin, testable transport layer. It deliberately does not replace the
/// existing local-first AppState until the server/client identity migration
/// and a deployed API have been verified.
class LxApiClient {
  LxApiClient({Uri? baseUri, http.Client? client, LxTokenStore? tokenStore})
      : _baseUri = baseUri,
        _client = client ?? http.Client(),
        _tokenStore = tokenStore ?? SecureLxTokenStore();

  final Uri? _baseUri;
  final http.Client _client;
  final LxTokenStore _tokenStore;
  String? _token;

  Uri get _root => _baseUri ?? LxApiConfig.baseUri;
  String? get token => _token;

  Future<void> restoreSession() async {
    _token = await _tokenStore.read();
  }

  Future<void> clearSession() async {
    _token = null;
    await _tokenStore.clear();
  }

  Future<void> _saveToken(Map<String, dynamic> result) async {
    _token = result['token'] as String?;
    if (_token == null || _token!.isEmpty) {
      throw LxApiException(500, 'The server did not return a session token.');
    }
    await _tokenStore.write(_token!);
  }

  Uri _uri(String path) {
    final root = _root;
    return root.replace(
      path: '${root.path.replaceFirst(RegExp(r'/+
    );
  }

  Map<String, String> _headers({bool authenticated = false}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> _decode(http.Response response) async {
    if (response.statusCode == 204 || response.body.isEmpty) return {};
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw LxApiException(response.statusCode, 'The server returned an invalid response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map && decoded['error'] is String
          ? decoded['error'] as String
          : 'Request failed. Please try again.';
      throw LxApiException(response.statusCode, message);
    }
    if (decoded is! Map<String, dynamic>) {
      throw LxApiException(response.statusCode, 'Unexpected server response.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _get(String path, {bool auth = false}) async {
    final response = await _client.get(_uri(path), headers: _headers(authenticated: auth));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    final response = await _client.post(
      _uri(path),
      headers: {..._headers(authenticated: auth), 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required bool artist,
  }) async {
    final result = await _post('/api/auth/register', {
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
      'role': artist ? 'artist' : 'listener',
    });
    await _saveToken(result);
    return result;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await _post('/api/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    await _saveToken(result);
    return result;
  }

  Future<Map<String, dynamic>> currentUser() => _get('/api/auth/me', auth: true);

  String streamUrl(String trackId) => _uri('/api/tracks/$trackId/stream').toString();

  Future<List<Map<String, dynamic>>> catalogue() async {
    final result = await _get('/api/tracks');
    final tracks = result['tracks'];
    if (tracks is! List) return [];
    return tracks.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> artists() async {
    return _get('/api/artists');
  }

  Future<Map<String, dynamic>> createArtistProfile({
    required String artistName,
    String bio = '',
  }) async {
    return _post('/api/artists', {
      'artist_name': artistName.trim(),
      'bio': bio.trim(),
    }, auth: true);
  }

  Future<Map<String, dynamic>> ensureArtistProfile({
    required String artistName,
    String bio = '',
  }) async {
    try {
      final result = await _get('/api/me/artist', auth: true);
      final profile = result['profile'];
      if (profile is Map<String, dynamic>) return profile;
      throw LxApiException(502, 'The server returned an invalid artist profile.');
    } on LxApiException catch (error) {
      if (error.statusCode != 404) rethrow;
      final created = await createArtistProfile(artistName: artistName, bio: bio);
      final profile = created['profile'] ?? created;
      if (profile is! Map<String, dynamic>) {
        throw LxApiException(502, 'The server did not return the new artist profile.');
      }
      return profile;
    }
  }

  Future<Map<String, dynamic>> uploadTrack({
    required File file,
    required String title,
    required String ownershipStatement,
    required String artistName,
    String genre = '',
    String description = '',
  }) async {
    await ensureArtistProfile(artistName: artistName);
    final request = http.MultipartRequest('POST', _uri('/api/tracks'));
    request.headers.addAll(_headers(authenticated: true));
    request.fields.addAll({
      'title': title.trim(),
      'genre': genre.trim(),
      'description': description.trim(),
      'ownership_declared': 'true',
      'ownership_statement': ownershipStatement.trim(),
    });
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }

  Future<Map<String, dynamic>> myTracks() async {
    return _get('/api/me/tracks', auth: true);
  }

  Future<Map<String, dynamic>> myStats() async {
    return _get('/api/me/stats', auth: true);
  }

  Future<void> recordPlay(String trackId) async {
    await _post('/api/tracks/${Uri.encodeComponent(trackId)}/play', {}, auth: true);
  }

  Future<bool> toggleLike(String trackId) async {
    final result = await _post('/api/likes', {'track_id': trackId}, auth: true);
    return result['liked'] == true;
  }

  Future<bool> toggleFollow(String artistId) async {
    final result = await _post('/api/follows', {'artist_id': artistId}, auth: true);
    return result['following'] == true;
  }

  void close() => _client.close();
}
), '')}/${path.replaceFirst(RegExp(r'^/+'), '')}',
    );
  }

  Map<String, String> _headers({bool authenticated = false}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> _decode(http.Response response) async {
    if (response.statusCode == 204 || response.body.isEmpty) return {};
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw LxApiException(response.statusCode, 'The server returned an invalid response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map && decoded['error'] is String
          ? decoded['error'] as String
          : 'Request failed. Please try again.';
      throw LxApiException(response.statusCode, message);
    }
    if (decoded is! Map<String, dynamic>) {
      throw LxApiException(response.statusCode, 'Unexpected server response.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _get(String path, {bool auth = false}) async {
    final response = await _client.get(_uri(path), headers: _headers(authenticated: auth));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    final response = await _client.post(
      _uri(path),
      headers: {..._headers(authenticated: auth), 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required bool artist,
  }) async {
    final result = await _post('/api/auth/register', {
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
      'role': artist ? 'artist' : 'listener',
    });
    await _saveToken(result);
    return result;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await _post('/api/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    await _saveToken(result);
    return result;
  }

  Future<Map<String, dynamic>> currentUser() => _get('/api/auth/me', auth: true);

  String streamUrl(String trackId) => _uri('/api/tracks/${Uri.encodeComponent(trackId)}/stream').toString();

  Future<List<Map<String, dynamic>>> catalogue() async {
    final result = await _get('/api/tracks');
    final tracks = result['tracks'];
    if (tracks is! List) return [];
    return tracks.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> artists() async {
    return _get('/api/artists');
  }

  Future<Map<String, dynamic>> createArtistProfile({
    required String artistName,
    String bio = '',
  }) async {
    return _post('/api/artists', {
      'artist_name': artistName.trim(),
      'bio': bio.trim(),
    }, auth: true);
  }

  Future<Map<String, dynamic>> ensureArtistProfile({
    required String artistName,
    String bio = '',
  }) async {
    try {
      final result = await _get('/api/me/artist', auth: true);
      final profile = result['profile'];
      if (profile is Map<String, dynamic>) return profile;
      throw LxApiException(502, 'The server returned an invalid artist profile.');
    } on LxApiException catch (error) {
      if (error.statusCode != 404) rethrow;
      final created = await createArtistProfile(artistName: artistName, bio: bio);
      final profile = created['profile'] ?? created;
      if (profile is! Map<String, dynamic>) {
        throw LxApiException(502, 'The server did not return the new artist profile.');
      }
      return profile;
    }
  }

  Future<Map<String, dynamic>> uploadTrack({
    required File file,
    required String title,
    required String ownershipStatement,
    required String artistName,
    String genre = '',
    String description = '',
  }) async {
    await ensureArtistProfile(artistName: artistName);
    final request = http.MultipartRequest('POST', _uri('/api/tracks'));
    request.headers.addAll(_headers(authenticated: true));
    request.fields.addAll({
      'title': title.trim(),
      'genre': genre.trim(),
      'description': description.trim(),
      'ownership_declared': 'true',
      'ownership_statement': ownershipStatement.trim(),
    });
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }

  Future<Map<String, dynamic>> myTracks() async {
    return _get('/api/me/tracks', auth: true);
  }

  Future<Map<String, dynamic>> myStats() async {
    return _get('/api/me/stats', auth: true);
  }

  Future<void> recordPlay(String trackId) async {
    await _post('/api/tracks/${Uri.encodeComponent(trackId)}/play', {}, auth: true);
  }

  Future<bool> toggleLike(String trackId) async {
    final result = await _post('/api/likes', {'track_id': trackId}, auth: true);
    return result['liked'] == true;
  }

  Future<bool> toggleFollow(String artistId) async {
    final result = await _post('/api/follows', {'artist_id': artistId}, auth: true);
    return result['following'] == true;
  }

  void close() => _client.close();
}
