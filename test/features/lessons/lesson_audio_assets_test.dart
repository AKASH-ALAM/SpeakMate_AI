import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/features/lessons/data/local_asset_lesson_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every referenced audio asset is bundled as a readable MP3', () async {
    final pack = await LocalAssetLessonRepository().loadPublishedLesson(
      'a1_w1_d1',
    );

    expect(pack.audioAssets, isNotEmpty);
    for (final asset in pack.audioAssets) {
      final data = await rootBundle.load('assets/${asset.assetKey}');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      expect(
        bytes.length,
        greaterThan(1024),
        reason: '${asset.assetKey} should contain audible sample audio',
      );
      final hasId3Tag =
          bytes.length >= 3 &&
          bytes[0] == 0x49 &&
          bytes[1] == 0x44 &&
          bytes[2] == 0x33;
      final hasFrameSync =
          bytes.length >= 2 && bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0;
      expect(
        hasId3Tag || hasFrameSync,
        isTrue,
        reason: '${asset.assetKey} should start with an MP3 header',
      );
    }
  });
}
