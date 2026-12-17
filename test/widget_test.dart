import 'package:flutter_test/flutter_test.dart';
import 'package:lx_music/services/scan_service.dart';
import 'dart:io';

void main() {
  test('scan rejects missing file', () async {
    final r = await AudioScanService.scanFile(File('Z:/nope.mp3'), ownershipDeclared: true, rightsStatement: 'I own this music.');
    expect(r.ok, false);
  });
}
