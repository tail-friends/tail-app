import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/features/ui_preview/ui_preview_catalog.dart';

import 'ui_preview_test.dart' as helpers;

bool actionable(Widget w) => switch (w) {
  ButtonStyleButton() => w.onPressed != null,
  IconButton() => w.onPressed != null,
  InkWell() => w.onTap != null,
  GestureDetector() => w.onTap != null,
  Switch() => w.onChanged != null,
  Checkbox() => w.onChanged != null,
  _ => false,
};

/// Complements the screen-specific assertion tests: each initially built control
/// is scrolled into view and actually tapped from a fresh fixture. This checks
/// callbacks and runtime errors, not server completion or visual approval.
void main() {
  final report = <Map<String, dynamic>>[];
  tearDownAll(() {
    final path = Platform.environment['UI_AUDIT_REPORT'];
    if (path != null) {
      File(
        path,
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
    }
  });
  for (final entry in uiPreviewCatalog) {
    testWidgets('${entry.id} 처음 빌드된 버튼 실제 탭 점검', (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPadding);
      await helpers.host(t, entry.id);
      final controls = find
          .byWidgetPredicate(actionable)
          .evaluate()
          .map((e) => e.widget)
          .toList();
      final counts = <Type, int>{};
      final selectors = <(Type, Key?, int)>[];
      for (final w in controls) {
        final index = counts.update(
          w.runtimeType,
          (n) => n + 1,
          ifAbsent: () => 0,
        );
        selectors.add((w.runtimeType, w.key, index));
      }
      for (final selector in selectors) {
        await t.pumpWidget(const SizedBox());
        await helpers.tick(t);
        await helpers.host(t, entry.id);
        final all = find.byWidgetPredicate(
          (w) => actionable(w) && w.runtimeType == selector.$1,
        );
        final built = all.evaluate().toList();
        final f = selector.$2 == null
            ? (selector.$3 < built.length
                  ? find.byWidget(built[selector.$3].widget)
                  : find.byWidgetPredicate((_) => false))
            : find.byKey(selector.$2!);
        final record = <String, dynamic>{
          'figma': entry.id,
          'type': selector.$1.toString(),
          'key': selector.$2?.toString(),
          'index': selector.$3,
        };
        if (f.evaluate().length != 1) {
          record['result'] = 'not_built_in_fresh_fixture';
          report.add(record);
          continue;
        }
        await t.ensureVisible(f);
        await helpers.tick(t);
        if (f.hitTestable().evaluate().isEmpty) {
          record['result'] = 'not_hittable_or_modal_background';
          report.add(record);
          continue;
        }
        await t.tap(f);
        await helpers.tick(t);
        expect(t.takeException(), isNull, reason: record.toString());
        record['result'] = 'tap_no_runtime_error';
        report.add(record);
      }
      await t.pumpWidget(const SizedBox());
      await helpers.tick(t);
      expect(t.takeException(), isNull);
    });
  }
}
