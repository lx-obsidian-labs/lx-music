import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/db.dart';
import '../services/scan_service.dart';
import '../services/lx_api_client.dart';
import 'dart:io';

class AppState extends ChangeNotifier {
  static const _sessionKey = 'lx_current_user_id';
  static const _deviceLibraryId = 'device';
  final db = AppDb.instance;
  final _uuid = const Uuid();
  AppUser? currentUser;
  List<Track> feed = [];
  List<Track> myTracks = [];
  List<Track> remoteCatalogue = [];
  bool remoteLoading = false;
  String? remoteCatalogueError;
  final LxApiClient _api = LxApiClient();
  bool loading = false;
  String? error;

  Future<void> init() async {
    await db.db;
    await restoreSession();
  }

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_sessionKey);
    if (id == null || id.isEmpty) return;
    final user = await db.getUser(id);
    if (user != null) {
      currentUser = user;
      await refresh();
    } else {
      await prefs.remove(_sessionKey);
    }
  }

  Future<void> _persistSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, userId);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  Future<bool> register(String email, String username, String password, String displayName, bool artist) async {
    error = null;
    try {
      final e = email.trim();
      final u = username.trim();
      final n = displayName.trim();
      if (e.isEmpty || !e.contains('@')) { error = 'Enter a valid email.'; notifyListeners(); return false; }
      if (u.length < 3) { error = 'Username must be at least 3 characters.'; notifyListeners(); return false; }
      if (n.isEmpty) { error = 'Display name is required.'; notifyListeners(); return false; }
      if (password.length < 8) { error = 'Password must be at least 8 characters.'; notifyListeners(); return false; }
      currentUser = await db.register(email: e, username: u, password: password, displayName: n, isArtist: artist);
      await _persistSession(currentUser!.id);
      await refresh();
      return true;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('UNIQUE') && msg.toLowerCase().contains('email')) {
        error = 'That email is already registered.';
      } else if (msg.contains('UNIQUE') && msg.toLowerCase().contains('username')) {
        error = 'That username is already taken.';
      } else {
        error = 'Could not create account. Please try again.';
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    error = null;
    final u = await db.login(email: email, password: password);
    if (u == null) {
      error = 'Invalid email or password.';
      notifyListeners();
      return false;
    }
    currentUser = u;
    await _persistSession(u.id);
    await refresh();
    return true;
  }

  Future<void> logout() async {
    await _clearSession();
    currentUser = null;
    feed = [];
    myTracks = [];
    error = null;
    notifyListeners();
  }

  Future<void> refreshRemoteCatalogue() async {
    if (LxApiConfig.rawBaseUrl.trim().isEmpty) {
      remoteCatalogueError = 'Online catalogue is not configured in this build.';
      notifyListeners();
      return;
    }
    remoteLoading = true;
    remoteCatalogueError = null;
    notifyListeners();
    try {
      final rows = await _api.catalogue();
      remoteCatalogue = rows.map((row) => Track.fromRemote(
        row,
        streamUrl: _api.streamUrl('${row['id']}'),
      )).toList(growable: false);
    } catch (e) {
      remoteCatalogueError = e is LxApiException
          ? e.message
          : 'Could not load the online catalogue. Check your connection and try again.';
    } finally {
      remoteLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (currentUser == null) return;
    loading = true;
    notifyListeners();
    feed = await db.allApprovedForFeed();
    myTracks = await db.tracksByOwner(currentUser!.id);
    loading = false;
    notifyListeners();
  }

  Future<String?> uploadTrack({
    required File file,
    required String title,
    required String artistName,
    required String genre,
    required String description,
    required bool ownershipDeclared,
    required String rightsStatement,
    String? artworkPath,
  }) async {
    if (currentUser == null) return 'Not signed in.';
    final user = currentUser!;
    final cleanTitle = title.trim();
    final cleanArtist = artistName.trim();
    final cleanRights = rightsStatement.trim();

    if (cleanTitle.isEmpty) return 'Song title is required.';
    if (cleanArtist.isEmpty) return 'Artist name is required.';
    if (!ownershipDeclared) return 'You must confirm you own this music or have rights to distribute it.';
    if (cleanRights.length < 10) return 'Add a clear ownership/rights statement (at least 10 characters).';

    await db.ensureArtistProfile(user.id, cleanArtist);
    final profile = await db.artistProfileForUser(user.id);
    final artistProfileId = (profile?['id'] as String?) ?? user.id;

    final scan = await AudioScanService.scanFile(file, ownershipDeclared: ownershipDeclared, rightsStatement: cleanRights);
    if (!scan.ok) return scan.notes;

    final existing = await db.findByFingerprint(scan.fingerprint);
    if (existing != null) {
      return 'Upload blocked: this audio fingerprint already exists in the catalog (possible duplicate/copyright conflict).';
    }

    final track = Track(
      id: _uuid.v4(),
      ownerUserId: user.id,
      artistName: cleanArtist,
      artistProfileId: artistProfileId,
      title: cleanTitle,
      genre: genre.trim().isEmpty ? null : genre.trim(),
      description: description.trim().isEmpty ? null : description.trim(),
      filePath: file.path,
      artworkPath: artworkPath,
      durationMs: 0,
      fingerprint: scan.fingerprint,
      status: scan.verdict == 'approved' ? 'published' : scan.verdict,
      ownershipDeclaration: cleanRights,
      createdAt: DateTime.now(),
    );
    await db.insertTrack(track);
    await db.insertScan(trackId: track.id, fileHash: scan.fingerprint, sizeBytes: scan.sizeBytes, mime: scan.mime, verdict: scan.verdict, notes: scan.notes);
    await db.addNotification(user.id, 'upload', 'Track "${track.title}" scan: ${scan.verdict}. ${scan.notes}');
    await refresh();
    return null;
  }

  Future<void> toggleLike(Track t) async {
    if (currentUser == null) return;
    await db.toggleLike(currentUser!.id, t.id);
    await refresh();
  }

  Future<bool> isLiked(Track t) async {
    if (currentUser == null) return false;
    return db.isLiked(currentUser!.id, t.id);
  }

  Future<int> likeCount(Track t) => db.likeCount(t.id);

  Future<void> toggleFollowArtist(String artistProfileId) async {
    if (currentUser == null) return;
    await db.toggleFollow(currentUser!.id, artistProfileId);
    notifyListeners();
  }

  Future<bool> isFollowingArtist(String artistProfileId) async {
    if (currentUser == null) return false;
    return db.isFollowing(currentUser!.id, artistProfileId);
  }

  Future<int> followerCount(String artistProfileId) => db.followerCount(artistProfileId);

  Future<void> addComment(Track t, String text) async {
    if (currentUser == null || text.trim().isEmpty) return;
    await db.addComment(Comment(
      id: _uuid.v4(),
      trackId: t.id,
      userId: currentUser!.id,
      username: currentUser!.username,
      text: text.trim(),
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<List<Comment>> comments(Track t) => db.commentsForTrack(t.id);

  Future<void> recordPlay(Track t) async {
    await db.recordListening(_deviceLibraryId, t);
    notifyListeners();
  }

  Future<bool> isFavorite(Track track) =>
      db.isFavorite(_deviceLibraryId, track.id);

  Future<void> toggleFavorite(Track track) async {
    await db.toggleFavorite(_deviceLibraryId, track);
    notifyListeners();
  }

  Future<List<Track>> favoriteTracks() =>
      db.favoriteTracks(_deviceLibraryId);

  Future<List<Track>> recentTracks({int limit = 100}) =>
      db.recentTracks(_deviceLibraryId, limit: limit);

  Future<void> clearListeningHistory() async {
    await db.clearListeningHistory(_deviceLibraryId);
    notifyListeners();
  }

  Future<void> createPlaylist(String name) async {
    if (currentUser == null) return;
    final clean = name.trim();
    if (clean.isEmpty) return;
    await db.createPlaylist(currentUser!.id, clean);
    notifyListeners();
  }

  Future<List<Map<String, Object?>>> playlists() async {
    if (currentUser == null) return [];
    return db.playlistsForUser(currentUser!.id);
  }

  Future<void> addToPlaylist(String playlistId, String trackId) async {
    await db.addTrackToPlaylist(playlistId, trackId);
  }

  Future<List<Track>> playlistTracks(String id) => db.tracksInPlaylist(id);

  Future<List<Map<String, Object?>>> notifications() async {
    if (currentUser == null) return [];
    return db.notificationsForUser(currentUser!.id);
  }

  Future<List<Track>> search(String q) => db.searchTracks(q);

  Future<Map<String, int>> myStats() async {
    if (currentUser == null) return {};
    return db.artistStats(currentUser!.id);
  }
}
