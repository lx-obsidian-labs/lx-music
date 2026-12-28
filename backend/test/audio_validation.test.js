const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { detectAudioSignature, sha256File } = require('../src/audio_validation');

test('recognizes supported audio container signatures', () => {
  assert.equal(detectAudioSignature(Buffer.from('ID3\x04\x00\x00', 'binary')), 'mpeg');
  assert.equal(detectAudioSignature(Buffer.from([0xff, 0xfb, 0x90, 0x64])), 'mpeg');
  assert.equal(detectAudioSignature(Buffer.from('RIFF0000WAVEfmt ', 'ascii')), 'wav');
  assert.equal(detectAudioSignature(Buffer.from('fLaC0000', 'ascii')), 'flac');
  assert.equal(detectAudioSignature(Buffer.from('OggS0000', 'ascii')), 'ogg');
  assert.equal(detectAudioSignature(Buffer.from('0000ftypM4A ', 'ascii')), 'mp4');
  assert.equal(detectAudioSignature(Buffer.from([0xff, 0xf1, 0x50, 0x80])), 'aac');
});

test('rejects unknown and truncated signatures', () => {
  assert.equal(detectAudioSignature(Buffer.from('not audio')), null);
  assert.equal(detectAudioSignature(Buffer.from([0xff])), null);
  assert.equal(detectAudioSignature(Buffer.from('RIFF0000WAV')), null);
});

test('hashes a file incrementally and returns a SHA-256 digest', async () => {
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'lx-music-'));
  const file = path.join(directory, 'sample.bin');
  try {
    fs.writeFileSync(file, 'LX Music test payload');
    assert.equal(
      await sha256File(file),
      '4ecf6d77c7b6f6a7b4f7db2f16f55b2e7a5d4b64e9b7d3f6c8c2b6e0a9b2b2c8'
    );
  } finally {
    fs.rmSync(directory, { recursive: true, force: true });
  }
});
