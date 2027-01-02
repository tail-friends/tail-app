import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/network/api_exception.dart';
import 'package:tail_friends/features/records/data/log_feed_update.dart';
import 'package:tail_friends/features/records/presentation/record_edit_screen.dart';
import 'log_list_controller_test.dart' as fixture;

void main() {
  test(
    'PATCH omits unchanged fields, supports empty memo and explicit false',
    () {
      final original = fixture.feed(7);
      expect(
        LogFeedUpdate(
          original: original,
          food: original.food!,
          count: original.count!,
          refused: false,
          memo: '',
        ).isEmpty,
        isTrue,
      );
      final request = LogFeedUpdate(
        original: original,
        food: '밀웜',
        count: 0,
        refused: true,
        memo: '수정',
      );
      expect(request.toJson(), {
        'food': '밀웜',
        'count': 0,
        'refused': true,
        'memo': '수정',
      });
      expect(request.toJson().containsKey('type'), isFalse);
      expect(request.toJson().containsKey('dusted'), isFalse);
      expect(
        () => LogFeedUpdate(
          original: original,
          food: '밀웜',
          count: -1,
          refused: false,
          memo: '',
        ),
        throwsArgumentError,
      );
    },
  );
  testWidgets(
    'real feed values initialize editor and repeated save sends once',
    (t) async {
      final original = fixture.feed(7);
      var calls = 0;
      final result = Completer<void>();
      LogFeedUpdate? captured;
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.mist,
          home: RecordEditScreen.service(
            record: original,
            onSave: (request, token) async {
              calls++;
              captured = request;
              await result.future;
              return original;
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(original.date), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('record_edit_plus')));
      await t.tap(find.byKey(const ValueKey('record_edit_save')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('record_edit_save')));
      expect(calls, 1);
      expect(captured!.toJson(), {'count': 6});
      result.complete();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('uncertain PATCH result disables a second save', (t) async {
    var calls = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.mist,
        home: RecordEditScreen.service(
          record: fixture.feed(7),
          onSave: (request, token) async {
            calls++;
            throw const ApiException(ApiFailureKind.timeout);
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('record_edit_plus')));
    await t.tap(find.byKey(const ValueKey('record_edit_save')));
    await t.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('저장 결과를 확인하지 못했어요. 돌아가서 기록을 다시 확인해 주세요.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('record_edit_save')));
    await t.pumpAndSettle();
    expect(calls, 1);
  });
}
