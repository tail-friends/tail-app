import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';

void main() {
  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('좁은 화면에서 긴 기록 문구·시간이 잘리거나 넘치지 않는다: $scale', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 640);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      const title = '치토의 급여 및 칼슘 더스팅 기록';
      const meta = '귀뚜라미 5마리 · 먹이에 대한 반응과 관찰한 내용을 길게 남긴 디자인 예시입니다.';
      const time = '오후 8:00 · 10월 20일';
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.mist,
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: AppRecordRow(title: title, meta: meta, trailing: time),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final value in [title, meta, time]) {
        final paragraph = t.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(value),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, false, reason: value);
        expect(paragraph.size.width, lessThanOrEqualTo(272));
      }
      expect(t.takeException(), isNull);
    });
  }
}
