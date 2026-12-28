require('dotenv').config();
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const { connect, getDb } = require('./db');

const app = express();

// Small single-process rate limiter. Use a shared store (for example Redis) when
// running multiple backend instances.
const rateBuckets = new Map();
function rateLimit({ windowMs, max, message }) {
  return (req, res, next) => {
    const key = `${req.ip}:${req.path}`;
    const now = Date.now();
    let bucket = rateBuckets.get(key);
    if (!bucket || now - bucket.startedAt >= windowMs) {
      bucket = { startedAt: now, count: 0 };
      rateBuckets.set(key, bucket);
    }
    bucket.count += 1;
    if (rateBuckets.size > 10000) {
      for (const [entry, value] of rateBuckets) {
        if (now - value.startedAt >= windowMs) rateBuckets.delete(entry);
      }
    }
    res.set('RateLimit-Limit', String(max));
    res.set('RateLimit-Remaining', String(Math.max(0, max - bucket.count)));
    if (bucket.count > max) {
      return res.status(429).json({ error: message || 'Too many requests. Please try again later.' });
    }
    next();
  };
}
const authRateLimit = rateLimit({ windowMs: 15 * 60 * 1000, max: 10, message: 'Too many sign-in attempts. Try again in 15 minutes.' });
const uploadRateLimit = rateLimit({ windowMs: 60 * 60 * 1000, max: 5, message: 'Upload limit reached. Try again later.' });
function detectAudioSignature(buffer) {
  if (buffer.length >= 12 &&
      buffer.subarray(0, 4).toString('ascii') === 'RIFF' &&
      buffer.subarray(8, 12).toString('ascii') === 'WAVE') return 'wav';
  if (buffer.length >= 4 && buffer.subarray(0, 4).toString('ascii') === 'fLaC') return 'flac';
  if (buffer.length >= 4 && buffer.subarray(0, 4).toString('ascii') === 'OggS') return 'ogg';
  if (buffer.length >= 8 && buffer.subarray(4, 8).toString('ascii') === 'ftyp') return 'mp4';
  if (buffer.length >= 2 && buffer[0] === 0xff && (buffer[1] & 0xf6) === 0xf0) return 'aac';
  if (buffer.length >= 2 && buffer[0] === 0xff && (buffer[1] & 0xe0) === 0xe0) return 'mpeg';
  if (buffer.length >= 3 && buffer.subarray(0, 3).toString('ascii') === 'ID3') return 'mpeg';
  return null;
}

function sha256File(filePath) {
  return new Promise((resolve, reject) => {
    const hash = crypto.createHash('sha256');
    const stream = fs.createReadStream(filePath);
    stream.on('data', (chunk) => hash.update(chunk));
    stream.on('error', reject);
    stream.on('end', () => resolve(hash.digest('hex')));
  });
}

const PORT = process.env.PORT || 3000;
const NODE_ENV = process.env.NODE_ENV || 'development';
const configuredJwtSecret = process.env.JWT_SECRET;
if (NODE_ENV === 'production' && (!configuredJwtSecret || configuredJwtSecret.length < 32 || configuredJwtSecret === 'dev-secret-change-me')) {
  throw new Error('Production requires a strong JWT_SECRET of at least 32 characters.');
}
const JWT_SECRET = configuredJwtSecret || 'dev-only-secret-change-before-deployment';

if (!fs.existsSync(process.env.UPLOAD_DIR || './storage/uploads')) {
  fs.mkdirSync(process.env.UPLOAD_DIR || './storage/uploads', { recursive: true });
}

const allowedOrigins = (process.env.CORS_ORIGINS || '').split(',').map((value) => value.trim()).filter(Boolean);
app.use(cors({
  origin(origin, callback) {
    if (!origin || NODE_ENV !== 'production' || allowedOrigins.includes(origin)) return callback(null, true);
    return callback(new Error('Origin is not allowed by CORS.'));
  },
  credentials: true,
}));
app.use(express.json({ limit: '256kb' }));
app.use(express.urlencoded({ extended: true }));


function authenticate(req, res, next) {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or invalid Authorization header' });
  }
  const token = auth.slice(7);
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.user = payload;
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
}
app.post('/api/auth/register', authRateLimit, async (req, res) => {
  const { username, email, password, role } = req.body;
  if (!username || !email || !password) {
    return res.status(400).json({ error: 'Username, email, and password are required' });
  }
  if (typeof password !== 'string' || password.length < 8 || password.length > 128) {
    return res.status(400).json({ error: 'Password must be between 8 and 128 characters' });
  }
  if (typeof username !== 'string' || username.trim().length < 3 || username.trim().length > 32 ||
      typeof email !== 'string' || email.trim().length > 254) {
    return res.status(400).json({ error: 'Username or email is invalid' });
  }
  const db = getDb();
  const normalizedEmail = email.trim().toLowerCase();
  const normalizedUsername = username.trim();
  const existing = await db.get('SELECT id FROM users WHERE email = ? OR username = ?', [normalizedEmail, normalizedUsername]);
  if (existing) {
    return res.status(409).json({ error: 'Username or email already taken' });
  }
  const passwordHash = await bcrypt.hash(password, 10);
  // Public registration must never be able to grant administrator privileges.
  const userRole = role === 'artist' ? 'artist' : 'listener';
  const result = await db.run(
    'INSERT INTO users (username, email, password_hash, role) VALUES (?, ?, ?, ?)',
    [normalizedUsername, normalizedEmail, passwordHash, userRole]
  );
  const token = jwt.sign({ id: result.lastID, username: normalizedUsername, role: userRole }, JWT_SECRET, { expiresIn: '30d' });
  res.status(201).json({ token, user: { id: result.lastID, username: normalizedUsername, email: normalizedEmail, role: userRole } });
});

app.post('/api/auth/login', authRateLimit, async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }
  const db = getDb();
  const user = await db.get('SELECT id, username, email, role, password_hash FROM users WHERE email = ?', [String(email).trim().toLowerCase()]);
  if (!user) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }
  const valid = await bcrypt.compare(password, user.password_hash);
  if (!valid) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }
  const token = jwt.sign({ id: user.id, username: user.username, role: user.role }, JWT_SECRET, { expiresIn: '30d' });
  res.json({ token, user: { id: user.id, username: user.username, email: user.email, role: user.role } });
});

app.post('/api/artists', authenticate, async (req, res) => {
  if (req.user.role !== 'artist') return res.status(403).json({ error: 'Artist account required' });
  const { artist_name, bio } = req.body;
  if (typeof artist_name !== 'string' || !artist_name.trim() || artist_name.trim().length > 80 || (bio && (typeof bio !== 'string' || bio.length > 2000))) {
    return res.status(400).json({ error: 'Artist name is required' });
  }
  const db = getDb();
  const existing = await db.get('SELECT id FROM artist_profiles WHERE user_id = ?', [req.user.id]);
  if (existing) {
    return res.status(409).json({ error: 'Artist profile already exists' });
  }
  const result = await db.run(
    'INSERT INTO artist_profiles (user_id, artist_name, bio, cover_path) VALUES (?, ?, ?, ?)',
    [req.user.id, artist_name.trim(), bio || '', '']
  );
  res.status(201).json({ id: result.lastID, artist_name: artist_name.trim(), bio: bio || '' });
});

app.get('/api/me/artist', authenticate, async (req, res) => {
  const db = getDb();
  const profile = await db.get(
    `SELECT id, artist_name, bio, verified, created_at
     FROM artist_profiles WHERE user_id = ?`,
    [req.user.id]
  );
  if (!profile) return res.status(404).json({ error: 'Artist profile not found' });
  res.json({ profile });
});

app.get('/api/artists/:id', async (req, res) => {
  const db = getDb();
  const profile = await db.get(
    `SELECT ap.id, ap.artist_name, ap.bio, ap.verified, ap.created_at, u.username
     FROM artist_profiles ap JOIN users u ON ap.user_id = u.id
     WHERE ap.id = ?`,
    [req.params.id]
  );
  if (!profile) {
    return res.status(404).json({ error: 'Artist not found' });
  }
  res.json({ profile });
});

app.get('/api/artists', async (req, res) => {
  const db = getDb();
  const profiles = await db.all(
    `SELECT ap.id, ap.artist_name, ap.bio, ap.verified, ap.created_at, u.username
     FROM artist_profiles ap JOIN users u ON ap.user_id = u.id
     ORDER BY ap.created_at DESC`
  );
  res.json({ artists: profiles });
});

app.get('/api/auth/me', authenticate, async (req, res) => {
  const db = getDb();
  const user = await db.get('SELECT id, username, email, role, created_at FROM users WHERE id = ?', [req.user.id]);
  if (!user) {
    return res.status(404).json({ error: 'User not found' });
  }
  res.json({ user });
});

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, process.env.UPLOAD_DIR || './storage/uploads'),
  filename: (req, file, cb) => {
    const unique = `${Date.now()}-${crypto.randomBytes(8).toString('hex')}`;
    const ext = path.extname(file.originalname);
    cb(null, `${unique}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 80 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const allowed = ['audio/mpeg', 'audio/wav', 'audio/mp4', 'audio/aac', 'audio/ogg', 'audio/flac', 'audio/x-m4a'];
    if (!allowed.includes(file.mimetype)) {
      return cb(new Error('Unsupported audio format'), false);
    }
    cb(null, true);
  },
});
app.post('/api/tracks', authenticate, (req, res, next) => {
  if (req.user.role !== 'artist') return res.status(403).json({ error: 'Artist account required' });
  next();
}, uploadRateLimit, upload.single('file'), async (req, res) => {
  const { title, genre, description, ownership_statement } = req.body;
  const file = req.file;
  if (!file) {
    return res.status(400).json({ error: 'Audio file is required' });
  }
  if (!title) {
    return res.status(400).json({ error: 'Track title is required' });
  }

  const ownershipDeclared = req.body.ownership_declared === 'true' || req.body.ownership_declared === true;
  if (!ownershipDeclared) {
    fs.unlinkSync(file.path);
    return res.status(400).json({ error: 'Ownership declaration is required before upload' });
  }
  if (!ownership_statement || ownership_statement.trim().length < 10) {
    fs.unlinkSync(file.path);
    return res.status(400).json({ error: 'Rights statement must be at least 10 characters' });
  }

  // Validate the actual container signature; multipart MIME values are supplied
  // by clients and must not be trusted as proof of file type.
  const signatureBuffer = Buffer.alloc(16);
  const fileDescriptor = fs.openSync(file.path, 'r');
  let signatureLength;
  try {
    signatureLength = fs.readSync(fileDescriptor, signatureBuffer, 0, signatureBuffer.length, 0);
  } finally {
    fs.closeSync(fileDescriptor);
  }
  const signature = detectAudioSignature(signatureBuffer.subarray(0, signatureLength));
  const compatibleMime = {
    mpeg: ['audio/mpeg'],
    wav: ['audio/wav', 'audio/x-wav'],
    mp4: ['audio/mp4', 'audio/x-m4a'],
    aac: ['audio/aac', 'audio/aacp'],
    ogg: ['audio/ogg'],
    flac: ['audio/flac', 'audio/x-flac'],
  };
  if (!signature || !compatibleMime[signature]?.includes(file.mimetype)) {
    fs.unlinkSync(file.path);
    return res.status(400).json({ error: 'The uploaded file content does not match a supported audio format.' });
  }

  const sha256 = await sha256File(file.path);

  const db = getDb();
  const existingFingerprint = await db.get('SELECT id FROM track_fingerprints WHERE sha256 = ?', [sha256]);
  if (existingFingerprint) {
    fs.unlinkSync(file.path);
    return res.status(409).json({ error: 'This audio fingerprint already exists in the LX Music catalog' });
  }

  const artistProfile = await db.get('SELECT id FROM artist_profiles WHERE user_id = ?', [req.user.id]);
  if (!artistProfile) {
    fs.unlinkSync(file.path);
    return res.status(400).json({ error: 'Artist profile required to upload tracks' });
  }

  const trackResult = await db.run(
    `INSERT INTO tracks (artist_id, title, genre, description, file_path, original_filename, file_size, mime_type, sha256_fingerprint, ownership_declared, ownership_statement, scan_status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [artistProfile.id, title, genre || '', description || '', file.path, file.originalname, file.size, file.mimetype, sha256, ownershipDeclared ? 1 : 0, ownership_statement || '', 'pending_review']
  );

  await db.run('INSERT INTO track_fingerprints (track_id, sha256) VALUES (?, ?)', [trackResult.lastID, sha256]);
  await db.run('INSERT INTO upload_scans (track_id, verdict, reason) VALUES (?, ?, ?)', [trackResult.lastID, 'pending_review', 'Scan processing — awaiting review']);

  // A file upload and SHA-256 match are not a copyright or safety review.
  // Keep new media private until an explicit moderation workflow approves it.

  const track = await db.get('SELECT id, title, artist_id, scan_status FROM tracks WHERE id = ?', [trackResult.lastID]);
  res.status(201).json({
    track: {
      id: track.id,
      title: track.title,
      artist_id: track.artist_id,
      scan_status: track.scan_status,
      stream_path: track.scan_status === 'approved' ? `/api/tracks/${track.id}/stream` : null,
    },
  });
});
app.get('/api/tracks', async (req, res) => {
  const db = getDb();
  const tracks = await db.all(
    `SELECT t.id, t.title, t.genre, t.description, t.duration_seconds, t.plays, t.created_at,
            ap.id AS artist_id, ap.artist_name, u.username AS artist_username
     FROM tracks t
     JOIN artist_profiles ap ON t.artist_id = ap.id
     JOIN users u ON ap.user_id = u.id
     WHERE t.scan_status = 'approved'
     ORDER BY t.created_at DESC`
  );
  res.json({ tracks });
});

app.get('/api/me/tracks', authenticate, async (req, res) => {
  const db = getDb();
  const tracks = await db.all(
    `SELECT t.id, t.title, t.genre, t.description, t.duration_seconds, t.plays,
            t.scan_status, t.created_at, ap.id AS artist_id,
            ap.artist_name, u.username AS artist_username
     FROM tracks t
     JOIN artist_profiles ap ON t.artist_id = ap.id
     JOIN users u ON ap.user_id = u.id
     WHERE ap.user_id = ?
     ORDER BY t.created_at DESC`,
    [req.user.id]
  );
  res.json({ tracks: tracks.map((track) => ({
    ...track,
    stream_path: track.scan_status === 'approved'
      ? `/api/tracks/${track.id}/stream`
      : null,
  })) });
});

app.get('/api/me/stats', authenticate, async (req, res) => {
  const db = getDb();
  const stats = await db.get(
    `SELECT COUNT(DISTINCT t.id) AS tracks,
            COALESCE(SUM(t.plays), 0) AS plays,
            (SELECT COUNT(*) FROM likes l JOIN tracks lt ON lt.id = l.track_id
             JOIN artist_profiles lap ON lap.id = lt.artist_id WHERE lap.user_id = ?) AS likes,
            (SELECT COUNT(*) FROM follows f JOIN artist_profiles ap ON ap.id = f.following_id
             WHERE ap.user_id = ?) AS followers
     FROM tracks t JOIN artist_profiles ap ON ap.id = t.artist_id
     WHERE ap.user_id = ?`,
    [req.user.id, req.user.id, req.user.id]
  );
  res.json({ stats: stats || { tracks: 0, plays: 0, likes: 0, followers: 0 } });
});

app.post('/api/tracks/:id/play', authenticate, async (req, res) => {
  const db = getDb();
  const track = await db.get(
    "SELECT id FROM tracks WHERE id = ? AND scan_status = 'approved'",
    [req.params.id]
  );
  if (!track) return res.status(404).json({ error: 'Approved track not found' });
  await db.run('INSERT INTO listening_history (user_id, track_id) VALUES (?, ?)', [req.user.id, track.id]);
  await db.run('UPDATE tracks SET plays = plays + 1 WHERE id = ?', [track.id]);
  res.status(204).end();
});

app.patch('/api/admin/tracks/:id/review', authenticate, async (req, res) => {
  if (req.user.role !== 'admin') return res.status(403).json({ error: 'Administrator access required' });
  const decision = req.body.decision;
  if (!['approved', 'rejected'].includes(decision)) {
    return res.status(400).json({ error: 'Decision must be approved or rejected' });
  }
  const db = getDb();
  const track = await db.get('SELECT id, artist_id FROM tracks WHERE id = ?', [req.params.id]);
  if (!track) return res.status(404).json({ error: 'Track not found' });
  await db.run('UPDATE tracks SET scan_status = ?, updated_at = datetime(\'now\') WHERE id = ?', [decision, track.id]);
  await db.run('INSERT INTO moderation_reviews (track_id, reviewer_id, decision, notes) VALUES (?, ?, ?, ?)',
    [track.id, req.user.id, decision === 'approved' ? 'upheld' : 'overturned', String(req.body.notes || '').slice(0, 2000)]);
  const owner = await db.get('SELECT user_id FROM artist_profiles WHERE id = ?', [track.artist_id]);
  if (owner) {
    await db.run('INSERT INTO notifications (user_id, type, message) VALUES (?, ?, ?)',
      [owner.user_id, 'moderation', `Your track review is complete: ${decision}.`]);
  }
  res.json({ id: track.id, scan_status: decision });
});

app.get('/api/tracks/:id', async (req, res) => {
  const db = getDb();
  const track = await db.get(
    `SELECT t.id, t.title, t.genre, t.description, t.duration_seconds, t.plays, t.created_at,
            ap.id AS artist_id, ap.artist_name, u.username AS artist_username
     FROM tracks t
     JOIN artist_profiles ap ON t.artist_id = ap.id
     JOIN users u ON ap.user_id = u.id
     WHERE t.id = ? AND t.scan_status = 'approved'`,
    [req.params.id]
  );
  if (!track) {
    return res.status(404).json({ error: 'Approved track not found' });
  }
  res.json({ track });
});

app.get('/api/tracks/:id/stream', async (req, res) => {
  const db = getDb();
  const track = await db.get('SELECT * FROM tracks WHERE id = ?', [req.params.id]);
  if (!track) {
    return res.status(404).json({ error: 'Track not found' });
  }
  if (track.scan_status !== 'approved') {
    return res.status(403).json({ error: 'Track is not approved for public streaming' });
  }
  if (!fs.existsSync(track.file_path)) {
    return res.status(404).json({ error: 'Audio file not found on server' });
  }

  const stat = fs.statSync(track.file_path);
  const fileSize = stat.size;
  const range = req.headers.range;

  if (range) {
    const parts = range.replace(/bytes=/, '').split('-');
    const start = Number.parseInt(parts[0], 10);
    const end = parts[1] ? Number.parseInt(parts[1], 10) : fileSize - 1;
    if (!Number.isInteger(start) || !Number.isInteger(end) || start < 0 || end < start || start >= fileSize || end >= fileSize) {
      return res.status(416).set('Content-Range', `bytes */${fileSize}`).end();
    }
    const chunksize = end - start + 1;
    const file = fs.createReadStream(track.file_path, { start, end });
    const head = {
      'Content-Range': `bytes ${start}-${end}/${fileSize}`,
      'Accept-Ranges': 'bytes',
      'Content-Length': chunksize,
      'Content-Type': track.mime_type,
    };
    res.writeHead(206, head);
    file.pipe(res);
  } else {
    const head = {
      'Content-Length': fileSize,
      'Content-Type': track.mime_type,
    };
    res.writeHead(200, head);
    fs.createReadStream(track.file_path).pipe(res);
  }
});

app.post('/api/likes', authenticate, async (req, res) => {
  const { track_id } = req.body;
  if (!track_id) {
    return res.status(400).json({ error: 'track_id is required' });
  }
  const db = getDb();
  const existing = await db.get('SELECT id FROM likes WHERE user_id = ? AND track_id = ?', [req.user.id, track_id]);
  if (existing) {
    await db.run('DELETE FROM likes WHERE id = ?', [existing.id]);
    return res.json({ liked: false });
  }
  await db.run('INSERT INTO likes (user_id, track_id) VALUES (?, ?)', [req.user.id, track_id]);
  res.json({ liked: true });
});

app.get('/api/tracks/:id/likes', async (req, res) => {
  const db = getDb();
  const count = await db.get('SELECT COUNT(*) as n FROM likes WHERE track_id = ?', [req.params.id]);
  res.json({ likes: count.n });
});

app.post('/api/follows', authenticate, async (req, res) => {
  const { artist_id } = req.body;
  if (!artist_id) {
    return res.status(400).json({ error: 'artist_id is required' });
  }
  const db = getDb();
  const existing = await db.get('SELECT id FROM follows WHERE follower_id = ? AND following_id = ?', [req.user.id, artist_id]);
  if (existing) {
    await db.run('DELETE FROM follows WHERE id = ?', [existing.id]);
    return res.json({ following: false });
  }
  await db.run('INSERT INTO follows (follower_id, following_id) VALUES (?, ?)', [req.user.id, artist_id]);
  res.json({ following: true });
});

app.get('/api/artists/:id/followers', async (req, res) => {
  const db = getDb();
  const count = await db.get('SELECT COUNT(*) as n FROM follows WHERE following_id = ?', [req.params.id]);
  res.json({ followers: count.n });
});

app.post('/api/comments', authenticate, async (req, res) => {
  const { track_id, body } = req.body;
  if (!track_id || !body) {
    return res.status(400).json({ error: 'track_id and body are required' });
  }
  const db = getDb();
  const result = await db.run(
    'INSERT INTO comments (track_id, user_id, body) VALUES (?, ?, ?)',
    [track_id, req.user.id, body]
  );
  const comment = await db.get(
    `SELECT c.*, u.username FROM comments c JOIN users u ON c.user_id = u.id WHERE c.id = ?`,
    [result.lastID]
  );
  res.status(201).json({ comment });
});

app.get('/api/tracks/:id/comments', async (req, res) => {
  const db = getDb();
  const comments = await db.all(
    `SELECT c.*, u.username FROM comments c JOIN users u ON c.user_id = u.id
     WHERE c.track_id = ? ORDER BY c.created_at DESC`,
    [req.params.id]
  );
  res.json({ comments });
});

app.post('/api/playlists', authenticate, async (req, res) => {
  const { name, description } = req.body;
  if (!name) {
    return res.status(400).json({ error: 'Playlist name is required' });
  }
  const db = getDb();
  const result = await db.run(
    'INSERT INTO playlists (user_id, name, description) VALUES (?, ?, ?)',
    [req.user.id, name, description || '']
  );
  res.status(201).json({ id: result.lastID, user_id: req.user.id, name, description: description || '' });
});

app.get('/api/playlists', authenticate, async (req, res) => {
  const db = getDb();
  const playlists = await db.all('SELECT * FROM playlists WHERE user_id = ? ORDER BY created_at DESC', [req.user.id]);
  res.json({ playlists });
});

app.post('/api/playlists/:id/tracks', authenticate, async (req, res) => {
  const { track_id } = req.body;
  const db = getDb();
  const playlist = await db.get('SELECT * FROM playlists WHERE id = ? AND user_id = ?', [req.params.id, req.user.id]);
  if (!playlist) {
    return res.status(404).json({ error: 'Playlist not found' });
  }
  const maxPos = await db.get('SELECT MAX(position) as maxPos FROM playlist_tracks WHERE playlist_id = ?', [req.params.id]);
  const position = (maxPos.maxPos || -1) + 1;
  await db.run('INSERT INTO playlist_tracks (playlist_id, track_id, position) VALUES (?, ?, ?)', [req.params.id, track_id, position]);
  res.json({ added: true, position });
});

app.get('/api/health', async (req, res) => {
  res.json({ status: 'ok', service: 'lx-music-backend', version: '0.1.0' });
});

connect().then(() => {
  app.listen(PORT, () => {
    console.log(`LX Music backend running on http://localhost:${PORT}`);
  });
}).catch((err) => {
  console.error('Failed to start backend:', err);
  process.exit(1);
});

module.exports = app;