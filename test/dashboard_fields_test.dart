import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:poly_mint/data/models/classification_result.dart';
import 'package:poly_mint/data/models/polymer_info.dart';
import 'package:poly_mint/data/models/waste_transaction.dart';
import 'package:poly_mint/data/services/batch_thumbnail.dart';
import 'package:poly_mint/data/services/location_service.dart';
import 'package:poly_mint/data/services/preferences_service.dart';
import 'package:poly_mint/data/services/transaction_repository.dart';
import 'package:poly_mint/features/result/cubit/minting_cubit.dart';

/// Records what would be written to the ledger instead of writing it.
class _Capture
    implements TransactionRepository, LocationService, PreferencesService {
  WasteTransaction? minted;

  @override
  Future<bool> mint(WasteTransaction tx) async {
    minted = tx;
    return true;
  }

  @override
  Future<GeoPoint?> currentPosition() async => null;

  @override
  String get userId => 'test-user';

  @override
  String get displayName => 'Test';

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

ClassificationResult _result() => ClassificationResult(
  predictions: [
    PolymerPrediction(
      polymer: PolymerCatalog.lookup('1-PET'),
      confidence: 0.91,
    ),
    PolymerPrediction(polymer: PolymerCatalog.lookup('5-PP'), confidence: 0.05),
    PolymerPrediction(polymer: PolymerCatalog.lookup('6-PS'), confidence: 0.02),
  ],
  probabilities: const {'1-PET': 0.91, '5-PP': 0.05, '6-PS': 0.02},
  modelVersion: 'polymer7-v2-cal1',
  inferenceTime: const Duration(milliseconds: 87),
);

void main() {
  test('top3Json has the shape the dashboard reads', () {
    expect(_result().top3Json, [
      {'code': '1-PET', 'p': 0.91},
      {'code': '5-PP', 'p': 0.05},
      {'code': '6-PS', 'p': 0.02},
    ]);
  });

  test('minting writes top-3, inference time, app version and photo', () async {
    final cap = _Capture();
    final cubit = MintingCubit(
      result: _result(),
      repo: cap,
      location: cap,
      prefs: cap,
      thumbB64: 'abc=',
      appVersion: '1.1.0+2',
    );
    cubit.setWeight('1.5');
    await cubit.mint();

    final fs = cap.minted!.toFirestore();
    expect(fs['ai_top3'], _result().top3Json);
    expect(fs['inference_ms'], 87);
    expect(fs['app_version'], '1.1.0+2');
    expect(fs['thumb_b64'], 'abc=');
    expect(fs['credits_minted'], closeTo(2.25, 1e-9));
    await cubit.close();
  });

  test('new fields survive the offline queue round trip', () {
    final tx = WasteTransaction(
      id: 'r1',
      userId: 'u',
      userName: 'n',
      polymerCode: '1-PET',
      confidence: 0.91,
      weightKg: 1,
      creditsMinted: 1.5,
      co2SavedKg: 2.2,
      lat: null,
      lng: null,
      timestamp: DateTime(2026, 11, 1),
      status: TransactionStatus.verified,
      aiTop3: _result().top3Json,
      inferenceMs: 87,
      appVersion: '1.1.0+2',
      thumbB64: 'abc=',
    );
    final back = WasteTransaction.fromJson(
      jsonDecode(jsonEncode(tx.toJson())) as Map<String, dynamic>,
    );
    expect(back.aiTop3, tx.aiTop3);
    expect(back.inferenceMs, 87);
    expect(back.appVersion, '1.1.0+2');
    expect(back.thumbB64, 'abc=');
    expect(back.toFirestore()['ai_top3'], tx.aiTop3);
  });

  test('thumbnail is a small 160 px JPEG of the photo', () {
    final b64 = BatchThumbnail.encodeSync(
      File('test/fixtures/sample_photo.jpg').readAsBytesSync(),
    )!;
    expect(b64.length, lessThan(BatchThumbnail.maxBase64Length));
    final decoded = img.decodeJpg(base64Decode(b64))!;
    expect(decoded.width, BatchThumbnail.side);
    expect(decoded.height, BatchThumbnail.side);
  });

  test('an undecodable frame gives no thumbnail', () {
    expect(BatchThumbnail.encodeSync(Uint8List.fromList([1, 2, 3])), isNull);
  });
}
