import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final files =
      Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => f.path.replaceAll(r'\', '/'))
          .toList()
        ..sort();

  test('모든 로컬 에셋이 실제 Flutter 번들에 등록되고 비어 있지 않다', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final registered = manifest.listAssets().toSet();
    for (final path in files) {
      expect(registered.contains(path), isTrue, reason: 'pubspec 등록 누락: $path');
      expect(
        (await rootBundle.load(path)).lengthInBytes,
        greaterThan(0),
        reason: path,
      );
    }
  });

  test('전체 SVG를 실제 앱 렌더러로 파싱할 수 있다', () async {
    for (final path in files.where((p) => p.endsWith('.svg'))) {
      final picture = await vg.loadPicture(SvgAssetLoader(path), null);
      expect(
        picture.size.width.isFinite && picture.size.height.isFinite,
        isTrue,
        reason: path,
      );
      expect(picture.size.width, greaterThan(0), reason: path);
      expect(picture.size.height, greaterThan(0), reason: path);
      picture.picture.dispose();
    }
  });

  test('PNG·JPEG 배경과 이미지를 실제 이미지 코덱으로 디코딩할 수 있다', () async {
    for (final path in files.where(
      (p) => RegExp(r'\.(png|jpe?g|webp)$').hasMatch(p),
    )) {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(0), reason: path);
      expect(frame.image.height, greaterThan(0), reason: path);
      frame.image.dispose();
      codec.dispose();
    }
  });
  test('숨겨진 0% 진행 레이어는 파싱 후에도 화면에 잉크를 남기지 않는다', () async {
    final picture = await vg.loadPicture(
      const SvgAssetLoader('assets/images/not_eaten_layer_3479.svg'),
      null,
    );
    final image = await picture.picture.toImage(32, 32);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    for (var i = 3; i < bytes.lengthInBytes; i += 4) {
      expect(bytes.getUint8(i), 0);
    }
    image.dispose();
    picture.picture.dispose();
  });
}
