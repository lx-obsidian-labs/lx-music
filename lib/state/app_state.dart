import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../models/models.dart';
import '../services/db.dart';
import '../services/scan_service.dart';

class AppState extends ChangeNotifier {
  final db = AppDb.instance;
  final _uuid = const Uuid();
  StreamSubscription<User?>? _authSub;
  AppUser? currentUser;
  List<Track> feed = [];
  List<Track> myTracks = [];
  bool loading = false;
  String? error;

  Future<void> init() async {
    await db.db;
    currentUser = null;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        currentUser = await db.syncFirebaseUser(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
        );
        await refresh();
      }
      _authSub ??= FirebaseAuth.instance.authStateChanges().listen((user) async {
        if (user == null) {
          currentUser = null;
          feed = [];
          myTracks = [];
          notifyListeners();
          return;
        }
        try {
          final synced = await db.syncFirebaseUser(
            id: user.uid,
            email: user.email ?? '',
            displayName: user.displayName,
          );
          if (currentUser?.id != synced.id) {
            currentUser = synced;
            await refresh();
          }
        } catch (e) {
          debugPrint('LX Music auth sync failed: $e');
        }
      });
    } catch (e) {
      error = 'Authentication is temporarily unavailable. You can retry after launch.';
      debugPrint('LX Music auth startup failed: $e');
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<bool> register(String email, String username, String password, String displayName, bool artist) async {
    error = null;
    final e = email.trim().toLowerCase();
    final u = username.trim();
    final n = displayName.trim();
    if (e.isEmpty || !e.contains('@')) { error = 'Enter a valid email.'; notifyListeners(); return false; }
    if (u.length < 3) { error = 'Username must be at least 3 characters.'; notifyListeners(); return false; }
    if (n.isEmpty) { error = 'Display name is required.'; notifyListeners(); return false; }
    if (password.length < 8) { error = 'Password must be at least 8 characters.'; notifyListeners(); return false; }
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: e, password: password);
      try { await cred.user?.updateDisplayName(n); } catch (_) {}
      final uid = cred.user?.uid;
      if (uid == null) {
        error = 'Could not create account. Please try again.';
        notifyListeners();
        return false;
      }
      try {
        currentUser = await db.register(id: uid, email: e, username: u, displayName: n, isArtist: artist);
        await refresh();
        return true;
      } catch (_) {
        try { await cred.user?.delete(); } catch (_) {}
        error = 'That username is already taken. Choose another.';
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e2) {
      error = _mapAuthError(e2, isLogin: false);
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Could not create account. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    error = null;
    final e = email.trim().toLowerCase();
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: e, password: password);
      final user = cred.user;
      if (user == null) {
        error = 'Invalid email or password.';
        notifyListeners();
        return false;
      }
      currentUser = await db.syncFirebaseUser(id: user.uid, email: user.email ?? e, displayName: user.displayName);
      await refresh();
      return true;
    } on FirebaseAuthException catch (e2) {
      error = _mapAuthError(e2, isLogin: true);
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Could not sign in. Check your details.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    error = null;
    final e = email.trim().toLowerCase();
    if (e.isEmpty || !e.contains('@')) { error = 'Enter your email to reset.'; notifyListeners(); return false; }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: e);
      return true;
    } on FirebaseAuthException catch (e2) {
      error = _mapAuthError(e2, isLogin: true);
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Could not send reset email. Please try again.';
      notifyListeners();
      return false;
    }
  }

  String _mapAuthError(FirebaseAuthException e, {required bool isLogin}) {
    switch (e.code) {
      case 'invalid-email':
        return 'Enter a valid email.';
      case 'email-already-in-use':
        return 'That email is already registered.';
      case 'weak-password':
        return 'Password must be at least 8 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-password':
        return isLogin ? 'Invalid email or password.' : 'Could not create account. Please check the password.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled for this project yet.';
      case 'user-disabled':
        return 'This account is disabled.';
      case 'network-request-failed':
        return 'Network unavailable. Check your connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return isLogin ? 'Could not sign in. Check your details.' : 'Could not create account. Try a different email or username.';
    }
  }

  Future<void> logout() async {
    try { await GoogleSignIn().signOut(); } catch (_) {}
    try { await FirebaseAuth.instance.signOut(); } catch (_) {}
    currentUser = null;
    feed = [];
    myTracks = [];
    error = null;
    notifyListeners();
  }

  Future<String?> signInWithGoogle() async {
    if (currentUser != null) {
      return 'Sign out first before signing in with Google.';
    }
    error = null;
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return 'Google sign-in cancelled.';
      }
      final googleAuth = await googleUser.authentication;
      final cred = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      await FirebaseAuth.instance.signInWithCredential(cred);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        currentUser = await db.syncFirebaseUser(id: user.uid, email: user.email ?? '', displayName: user.displayName);
        await refresh();
      }
      error = null;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      error = _mapAuthError(e, isLogin: true);
      notifyListeners();
      return error;
    } catch (_) {
      error = 'Could not sign in with Google. Try again.';
      notifyListeners();
      return error;
    }
  }

  Future<void> refresh() async {
    if (currentUser == null) return;
    loading = true;
    notifyListeners();
    try {
      feed = await db.allApprovedForFeed();
      myTracks = await db.tracksByOwner(currentUser!.id);
    } catch (e) {
      error = 'Could not load music. Please try again.';
      debugPrint('LX Music refresh failed: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({String? displayName}) async {
    if (currentUser == null) return;
    final name = (displayName ?? '').trim();
    if (name.isEmpty) return;
    await db.updateProfile(userId: currentUser!.id, displayName: name);
    try { await FirebaseAuth.instance.currentUser?.updateDisplayName(name); } catch (_) {}
    currentUser = await db.getUser(currentUser!.id);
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

  Future<bool> addComment(Track t, String text) async {
    if (currentUser == null || text.trim().isEmpty) return false;
    try {
      await db.addComment(Comment(
        id: _uuid.v4(),
        trackId: t.id,
        userId: currentUser!.id,
        username: currentUser!.username,
        text: text.trim(),
        createdAt: DateTime.now(),
      ));
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('LX Music add comment failed: $e');
      return false;
    }
  }

  Future<List<Comment>> comments(Track t) => db.commentsForTrack(t.id);

  Future<void> recordPlay(Track t) async {
    if (currentUser == null) return;
    if (t.status == 'local') return; // local device plays are not catalog analytics
    await db.recordPlay(currentUser!.id, t.id);
  }

  Future<String?> createPlaylist(String name) async {
    if (currentUser == null) return null;
    final clean = name.trim();
    if (clean.isEmpty) return null;
    final id = await db.createPlaylist(currentUser!.id, clean);
    notifyListeners();
    return id;
  }

  Future<void> deletePlaylist(String id) async {
    await db.deletePlaylist(id);
    notifyListeners();
  }

  Future<void> removeFromPlaylist(String playlistId, String trackId) async {
    await db.removeTrackFromPlaylist(playlistId, trackId);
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

  Future<void> markNotificationsRead() async {
    if (currentUser == null) return;
    await db.markNotificationsRead(currentUser!.id);
    notifyListeners();
  }

  Future<List<Track>> search(String q) => db.searchTracks(q);

  Future<Map<String, int>> myStats() async {
    if (currentUser == null) return {};
    return db.artistStats(currentUser!.id);
  }
}


