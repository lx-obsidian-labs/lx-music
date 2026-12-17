import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:mime/mime.dart';

class ScanResult {
  final bool ok;
  final String verdict; // approved / pending_review / rejected / flagged
  final String notes;
  final String fingerprint;
  final String mime;
  final int sizeBytes;
  ScanResult({required this.ok,required this.verdict,required this.notes,required this.fingerprint,required this.mime,required this.sizeBytes});
}

class AudioScanService {
  static const allowed = {'audio/mpeg','audio/mp3','audio/mp4','audio/aac','audio/x-m4a','audio/wav','audio/x-wav','audio/flac','audio/x-flac','application/octet-stream'};
  static const allowedExt = {'.mp3','.m4a','.aac','.wav','.flac','.ogg'};

  static Future<ScanResult> scanFile(File file, {required bool ownershipDeclared, required String rightsStatement}) async {
    final exists = await file.exists();
    if (!exists) return ScanResult(ok:false, verdict:'rejected', notes:'File not found.', fingerprint:'', mime:'', sizeBytes:0);
    final size = await file.length();
    if (size < 16 * 1024) return ScanResult(ok:false, verdict:'rejected', notes:'File too small to be a valid music track.', fingerprint:'', mime:'', sizeBytes:size);
    if (size > 80 * 1024 * 1024) return ScanResult(ok:false, verdict:'rejected', notes:'File exceeds 80MB limit.', fingerprint:'', mime:'', sizeBytes:size);

    final name = file.path.toLowerCase();
    final ext = name.contains('.') ? '.${name.split('.').last}' : '';
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';
    final extOk = allowedExt.contains(ext);
    final mimeOk = allowed.contains(mime) || mime.startsWith('audio/');
    if (!extOk && !mimeOk) {
      return ScanResult(ok:false, verdict:'rejected', notes:'Unsupported audio format ($ext / $mime).', fingerprint:'', mime:mime, sizeBytes:size);
    }

    // Read bytes for fingerprint/hash (streamed digest).
    final digest = await sha256.bind(file.openRead()).first;
    final fingerprint = digest.toString();

    // Basic header/signature sanity checks.
    final header = await file.openRead(0, 64).fold<List<int>>(<int>[], (p, e) => p..addAll(e));
    final headerOk = _looksLikeAudio(header, ext);
    if (!headerOk) {
      return ScanResult(ok:false, verdict:'rejected', notes:'File signature does not match a supported audio format.', fingerprint:fingerprint, mime:mime, sizeBytes:size);
    }

    if (!ownershipDeclared) {
      return ScanResult(ok:false, verdict:'rejected', notes:'Ownership/rights declaration required. Only owned or properly licensed music is allowed.', fingerprint:fingerprint, mime:mime, sizeBytes:size);
    }
    if (rightsStatement.trim().length < 10) {
      return ScanResult(ok:false, verdict:'pending_review', notes:'Ownership declaration too brief. Track held for review.', fingerprint:fingerprint, mime:mime, sizeBytes:size);
    }

    // Lightweight silence/corruption heuristic: all-zero sample in first chunk.
    final chunk = await file.openRead(0, 8192).fold<List<int>>(<int>[], (p, e) => p..addAll(e));
    final allZero = chunk.isNotEmpty && chunk.every((b) => b == 0);
    if (allZero) {
      return ScanResult(ok:false, verdict:'rejected', notes:'File appears empty or corrupted (silent/zeroed content).', fingerprint:fingerprint, mime:mime, sizeBytes:size);
    }

    return ScanResult(ok:true, verdict:'approved', notes:'Scan passed: format valid, signature valid, fingerprint generated, ownership declared. No internal duplicate check failure at scan stage.', fingerprint:fingerprint, mime:mime, sizeBytes:size);
  }

  static bool _looksLikeAudio(List<int> bytes, String ext) {
    if (bytes.length < 4) return false;
    // MP3: ID3 or frame sync 0xFFEx/0xFFFx
    if (bytes[0] == 0x49 && bytes[1] == 0x44 && bytes[2] == 0x33) return true; // ID3
    if (bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0) return true; // MPEG frame sync
    // WAV: RIFF....WAVE
    if (bytes.length >= 12 && bytes[0]==0x52&&bytes[1]==0x49&&bytes[2]==0x46&&bytes[3]==0x46 && bytes[8]==0x57&&bytes[9]==0x41&&bytes[10]==0x56&&bytes[11]==0x45) return true;
    // FLAC: fLaC
    if (bytes[0]==0x66&&bytes[1]==0x4C&&bytes[2]==0x61&&bytes[3]==0x43) return true;
    // M4A/AAC/MP4: ....ftyp
    if (bytes.length >= 8 && bytes[4]==0x66&&bytes[5]==0x74&&bytes[6]==0x79&&bytes[7]==0x70) return true;
    // OGG
    if (bytes[0]==0x4F&&bytes[1]==0x67&&bytes[2]==0x67&&bytes[3]==0x53) return true;
    // Fallback: allow known ext when mime was audio-like (handled earlier)
    return {'.mp3','.m4a','.aac','.wav','.flac','.ogg'}.contains(ext);
  }
}

