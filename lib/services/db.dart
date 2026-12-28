import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

class AppDb {
  static final AppDb instance = AppDb._();
  AppDb._();
  Database? _db;
  final _uuid = const Uuid();

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'lx_music.db');
    _db = await openDatabase(path, version: 2, onCreate: _create, onUpgrade: _upgrade);
    return _db!;
  }

  Future<void> _create(Database d, int v) async {
    await d.execute('''CREATE TABLE users(id TEXT PRIMARY KEY,email TEXT UNIQUE,username TEXT UNIQUE,display_name TEXT,bio TEXT,avatar_path TEXT,is_artist INTEGER,created_at TEXT)''');
    await d.execute('''CREATE TABLE auth(id TEXT PRIMARY KEY,user_id TEXT,password_hash TEXT)''');
    await d.execute('''CREATE TABLE artist_profiles(id TEXT PRIMARY KEY,user_id TEXT UNIQUE,artist_name TEXT,bio TEXT,cover_path TEXT,verified INTEGER,created_at TEXT)''');
    await d.execute('''CREATE TABLE tracks(id TEXT PRIMARY KEY,owner_user_id TEXT,artist_name TEXT,artist_profile_id TEXT,title TEXT,genre TEXT,description TEXT,file_path TEXT,artwork_path TEXT,duration_ms INTEGER,fingerprint TEXT,status TEXT,ownership_declaration TEXT,created_at TEXT,plays INTEGER DEFAULT 0)''');
    await d.execute('''CREATE TABLE track_scans(id TEXT PRIMARY KEY,track_id TEXT,file_hash TEXT,size_bytes INTEGER,mime TEXT,verdict TEXT,notes TEXT,created_at TEXT)''');
    await d.execute('''CREATE TABLE likes(user_id TEXT,track_id TEXT,created_at TEXT,PRIMARY KEY(user_id,track_id))''');
    await d.execute('''CREATE TABLE follows(follower_id TEXT,following_artist_id TEXT,created_at TEXT,PRIMARY KEY(follower_id,following_artist_id))''');
    await d.execute('''CREATE TABLE comments(id TEXT PRIMARY KEY,track_id TEXT,user_id TEXT,username TEXT,text TEXT,created_at TEXT)''');
    await d.execute('''CREATE TABLE playlists(id TEXT PRIMARY KEY,user_id TEXT,name TEXT,created_at TEXT)''');
    await d.execute('''CREATE TABLE playlist_tracks(playlist_id TEXT,track_id TEXT,added_at TEXT,PRIMARY KEY(playlist_id,track_id))''');
    await d.execute('''CREATE TABLE listening_history(id TEXT PRIMARY KEY,user_id TEXT,track_id TEXT,played_at TEXT)''');
    await d.execute('''CREATE TABLE notifications(id TEXT PRIMARY KEY,user_id TEXT,type TEXT,message TEXT,created_at TEXT,read_flag INTEGER DEFAULT 0)''');
    await _createPersonalLibraryTables(d);
  }

  Future<void> _upgrade(Database d, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createPersonalLibraryTables(d);
  }

  Future<void> _createPersonalLibraryTables(Database d) async {
    await d.execute('''CREATE TABLE IF NOT EXISTS library_tracks(id TEXT PRIMARY KEY,owner_user_id TEXT,artist_name TEXT,artist_profile_id TEXT,title TEXT,genre TEXT,description TEXT,file_path TEXT,artwork_path TEXT,duration_ms INTEGER,fingerprint TEXT,status TEXT,ownership_declaration TEXT,created_at TEXT,plays INTEGER DEFAULT 0)''');
    await d.execute('''CREATE TABLE IF NOT EXISTS library_favorites(user_id TEXT,track_id TEXT,created_at TEXT,PRIMARY KEY(user_id,track_id))''');
    await d.execute('CREATE INDEX IF NOT EXISTS idx_listening_history_user_played ON listening_history(user_id, played_at DESC)');
  }

  String hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt::$password')).toString();
  }

  Future<AppUser> register({required String email, required String username, required String password, required String displayName, bool isArtist=false}) async {
    final d = await db;
    final id = _uuid.v4();
    final now = DateTime.now();
    final user = AppUser(id:id,email:email.trim().toLowerCase(),username:username.trim(),displayName:displayName.trim(),isArtist:isArtist,createdAt:now);
    await d.insert('users', user.toMap());
    await d.insert('auth', {'id':_uuid.v4(),'user_id':id,'password_hash':hashPassword(password, id)});
    if (isArtist) {
      await d.insert('artist_profiles', {'id':_uuid.v4(),'user_id':id,'artist_name':displayName.trim(),'bio':'','cover_path':null,'verified':0,'created_at':now.toIso8601String()});
    }
    return user;
  }

  Future<AppUser?> login({required String email, required String password}) async {
    final d = await db;
    final rows = await d.query('users', where:'email=?', whereArgs:[email.trim().toLowerCase()], limit:1);
    if (rows.isEmpty) return null;
    final user = AppUser.fromMap(rows.first);
    final auth = await d.query('auth', where:'user_id=?', whereArgs:[user.id], limit:1);
    if (auth.isEmpty) return null;
    final ok = auth.first['password_hash'] == hashPassword(password, user.id);
    return ok ? user : null;
  }

  Future<AppUser?> getUser(String id) async {
    final d = await db;
    final rows = await d.query('users', where:'id=?', whereArgs:[id], limit:1);
    if (rows.isEmpty) return null; return AppUser.fromMap(rows.first);
  }

  Future<Map<String,Object?>?> artistProfileForUser(String userId) async {
    final d = await db;
    final rows = await d.query('artist_profiles', where:'user_id=?', whereArgs:[userId], limit:1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> ensureArtistProfile(String userId, String artistName) async {
    final d = await db;
    final existing = await artistProfileForUser(userId);
    if (existing != null) return;
    await d.insert('artist_profiles', {'id':_uuid.v4(),'user_id':userId,'artist_name':artistName,'bio':'','cover_path':null,'verified':0,'created_at':DateTime.now().toIso8601String()});
    await d.update('users', {'is_artist':1}, where:'id=?', whereArgs:[userId]);
  }

  Future<List<Track>> publishedTracks() async {
    final d = await db;
    final rows = await d.query('tracks', where:'status=?', whereArgs:['published'], orderBy:'created_at DESC');
    return rows.map(Track.fromMap).toList();
  }
  Future<List<Track>> tracksByOwner(String userId) async {
    final d = await db;
    final rows = await d.query('tracks', where:'owner_user_id=?', whereArgs:[userId], orderBy:'created_at DESC');
    return rows.map(Track.fromMap).toList();
  }
  Future<List<Track>> allApprovedForFeed() async {
    final d = await db;
    final rows = await d.query('tracks', where:"status IN ('published','approved')", orderBy:'created_at DESC');
    return rows.map(Track.fromMap).toList();
  }

  Future<void> insertTrack(Track t) async { final d = await db; await d.insert('tracks', t.toMap()); }
  Future<void> insertScan({required String trackId, required String fileHash, required int sizeBytes, required String mime, required String verdict, required String notes}) async {
    final d = await db; await d.insert('track_scans', {'id':_uuid.v4(),'track_id':trackId,'file_hash':fileHash,'size_bytes':sizeBytes,'mime':mime,'verdict':verdict,'notes':notes,'created_at':DateTime.now().toIso8601String()});
  }
  Future<Track?> findByFingerprint(String fp) async {
    final d = await db; final rows = await d.query('tracks', where:'fingerprint=?', whereArgs:[fp], limit:1);
    if (rows.isEmpty) return null; return Track.fromMap(rows.first);
  }

  Future<bool> isLiked(String userId, String trackId) async { final d=await db; final r=await d.query('likes', where:'user_id=? AND track_id=?', whereArgs:[userId,trackId]); return r.isNotEmpty; }
  Future<void> toggleLike(String userId, String trackId) async {
    final d=await db; final liked = await isLiked(userId, trackId);
    if (liked) { await d.delete('likes', where:'user_id=? AND track_id=?', whereArgs:[userId,trackId]); }
    else { await d.insert('likes', {'user_id':userId,'track_id':trackId,'created_at':DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.ignore); }
  }
  Future<int> likeCount(String trackId) async { final d=await db; final r=await d.rawQuery('SELECT COUNT(*) c FROM likes WHERE track_id=?',[trackId]); return (r.first['c'] as int?)??0; }
  Future<int> followerCount(String artistProfileId) async { final d=await db; final r=await d.rawQuery('SELECT COUNT(*) c FROM follows WHERE following_artist_id=?',[artistProfileId]); return (r.first['c'] as int?)??0; }
  Future<bool> isFollowing(String userId, String artistProfileId) async { final d=await db; final r=await d.query('follows', where:'follower_id=? AND following_artist_id=?', whereArgs:[userId,artistProfileId]); return r.isNotEmpty; }
  Future<void> toggleFollow(String userId, String artistProfileId) async {
    final d=await db; if (await isFollowing(userId, artistProfileId)) { await d.delete('follows', where:'follower_id=? AND following_artist_id=?', whereArgs:[userId,artistProfileId]); }
    else { await d.insert('follows', {'follower_id':userId,'following_artist_id':artistProfileId,'created_at':DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.ignore); }
  }

  Future<List<Comment>> commentsForTrack(String trackId) async { final d=await db; final r=await d.query('comments', where:'track_id=?', whereArgs:[trackId], orderBy:'created_at DESC'); return r.map(Comment.fromMap).toList(); }
  Future<void> addComment(Comment c) async { final d=await db; await d.insert('comments', c.toMap()); }

  Future<void> saveLibraryTrack(Track track) async {
    final d = await db;
    await d.insert('library_tracks', track.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> isFavorite(String userId, String trackId) async {
    final d = await db;
    final rows = await d.query('library_favorites',
        where: 'user_id=? AND track_id=?', whereArgs: [userId, trackId], limit: 1);
    return rows.isNotEmpty;
  }

  Future<void> toggleFavorite(String userId, Track track) async {
    final d = await db;
    await saveLibraryTrack(track);
    if (await isFavorite(userId, track.id)) {
      await d.delete('library_favorites',
          where: 'user_id=? AND track_id=?', whereArgs: [userId, track.id]);
    } else {
      await d.insert('library_favorites', {
        'user_id': userId,
        'track_id': track.id,
        'created_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<List<Track>> favoriteTracks(String userId) async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT t.* FROM library_tracks t
      INNER JOIN library_favorites f ON f.track_id=t.id
      WHERE f.user_id=? ORDER BY f.created_at DESC
    ''', [userId]);
    return rows.map(Track.fromMap).toList();
  }

  Future<void> recordListening(String userId, Track track) async {
    final d = await db;
    await saveLibraryTrack(track);
    await d.insert('listening_history', {
      'id': _uuid.v4(),
      'user_id': userId,
      'track_id': track.id,
      'played_at': DateTime.now().toIso8601String(),
    });
    await d.rawUpdate('UPDATE tracks SET plays = plays + 1 WHERE id=?', [track.id]);
    await d.rawDelete('''
      DELETE FROM listening_history WHERE user_id=? AND id NOT IN (
        SELECT id FROM listening_history WHERE user_id=?
        ORDER BY played_at DESC LIMIT 500
      )
    ''', [userId, userId]);
  }

  Future<List<Track>> recentTracks(String userId, {int limit = 100}) async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT t.* FROM library_tracks t
      INNER JOIN (
        SELECT track_id, MAX(played_at) AS last_played
        FROM listening_history WHERE user_id=?
        GROUP BY track_id
      ) h ON h.track_id=t.id
      ORDER BY h.last_played DESC LIMIT ?
    ''', [userId, limit]);
    return rows.map(Track.fromMap).toList();
  }

  Future<void> clearListeningHistory(String userId) async {
    final d = await db;
    await d.delete('listening_history', where: 'user_id=?', whereArgs: [userId]);
  }

  Future<List<Map<String,Object?>>> playlistsForUser(String userId) async { final d=await db; return d.query('playlists', where:'user_id=?', whereArgs:[userId], orderBy:'created_at DESC'); }
  Future<String> createPlaylist(String userId, String name) async { final d=await db; final id=_uuid.v4(); await d.insert('playlists', {'id':id,'user_id':userId,'name':name,'created_at':DateTime.now().toIso8601String()}); return id; }
  Future<void> addTrackToPlaylist(String playlistId, String trackId) async { final d=await db; await d.insert('playlist_tracks', {'playlist_id':playlistId,'track_id':trackId,'added_at':DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.ignore); }
  Future<List<Track>> tracksInPlaylist(String playlistId) async { final d=await db; final r=await d.rawQuery('SELECT t.* FROM tracks t INNER JOIN playlist_tracks pt ON pt.track_id=t.id WHERE pt.playlist_id=? ORDER BY pt.added_at DESC',[playlistId]); return r.map(Track.fromMap).toList(); }

  Future<List<Map<String,Object?>>> notificationsForUser(String userId) async { final d=await db; return d.query('notifications', where:'user_id=?', whereArgs:[userId], orderBy:'created_at DESC'); }
  Future<void> addNotification(String userId, String type, String message) async { final d=await db; await d.insert('notifications', {'id':_uuid.v4(),'user_id':userId,'type':type,'message':message,'created_at':DateTime.now().toIso8601String(),'read_flag':0}); }

  Future<List<Track>> searchTracks(String q) async { final d=await db; final like='%${q.toLowerCase()}%'; final r=await d.rawQuery("SELECT * FROM tracks WHERE status IN ('published','approved') AND (lower(title) LIKE ? OR lower(artist_name) LIKE ? OR lower(genre) LIKE ?) ORDER BY created_at DESC",[like,like,like]); return r.map(Track.fromMap).toList(); }

  Future<Map<String,int>> artistStats(String userId) async {
    final d=await db;
    final tracks = Sqflite.firstIntValue(await d.rawQuery('SELECT COUNT(*) FROM tracks WHERE owner_user_id=?',[userId])) ?? 0;
    final plays = Sqflite.firstIntValue(await d.rawQuery('SELECT SUM(plays) FROM tracks WHERE owner_user_id=?',[userId])) ?? 0;
    final ap = await artistProfileForUser(userId);
    final followers = ap==null ? 0 : await followerCount(ap['id'] as String);
    final likes = Sqflite.firstIntValue(await d.rawQuery('SELECT COUNT(*) FROM likes l INNER JOIN tracks t ON t.id=l.track_id WHERE t.owner_user_id=?',[userId])) ?? 0;
    return {'tracks':tracks,'plays':plays,'followers':followers,'likes':likes};
  }
}

