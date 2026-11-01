import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// A small JPEG of the batch photo, stored on the ledger record so the
/// dashboard can show what was actually weighed and classified.
///
/// The record is a Firestore document (1 MB limit) that every dashboard
/// visitor downloads, so the thumbnail is kept to a few kilobytes: the same
/// centre square the classifier sees, scaled to [side] px.
class BatchThumbnail {
  const BatchThumbnail._();

  static const int side = 160;
  static const int quality = 60;

  /// Largest base64 string we will put on a record; bigger means something
  /// went wrong, and the record is better saved without a photo.
  static const int maxBase64Length = 40 * 1024;

  /// Base64 JPEG, or null if [frame] can't be decoded. Runs off the UI isolate.
  static Future<String?> fromFrame(Uint8List frame) =>
      compute(encodeSync, frame);

  /// Synchronous body of [fromFrame]; public for tests.
  static String? encodeSync(Uint8List frame) {
    try {
      return _encode(frame);
    } catch (_) {
      return null; // corrupt or unsupported frame: save the record without a photo
    }
  }

  static String? _encode(Uint8List frame) {
    final decoded = img.decodeImage(frame);
    if (decoded == null) return null;
    final oriented = img.bakeOrientation(decoded);
    final s = math.min(oriented.width, oriented.height);
    final square = img.copyCrop(
      oriented,
      x: (oriented.width - s) ~/ 2,
      y: (oriented.height - s) ~/ 2,
      width: s,
      height: s,
    );
    final small = img.copyResize(
      square,
      width: side,
      height: side,
      interpolation: img.Interpolation.average,
    );
    final b64 = base64Encode(img.encodeJpg(small, quality: quality));
    return b64.length <= maxBase64Length ? b64 : null;
  }
}
