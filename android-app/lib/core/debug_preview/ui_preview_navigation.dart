import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

typedef UiPreviewOpener =
    Future<void> Function(BuildContext context, String id);

/// Exists only in the explicitly launched UI preview application.
/// Feature widgets keep their existing fallback outside this scope.
class UiPreviewNavigationScope extends InheritedWidget {
  const UiPreviewNavigationScope({
    required this.open,
    required this.ids,
    required super.child,
    super.key,
  });
  final UiPreviewOpener open;
  final Set<String> ids;

  static UiPreviewNavigationScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UiPreviewNavigationScope>();

  @override
  bool updateShouldNotify(UiPreviewNavigationScope oldWidget) =>
      open != oldWidget.open || ids != oldWidget.ids;
}

bool tryOpenUiPreview(BuildContext context, String id) {
  if (!kDebugMode || !context.mounted) return false;
  final scope = UiPreviewNavigationScope.maybeOf(context);
  if (scope == null || !scope.ids.contains(id)) return false;
  if (ModalRoute.of(context)?.settings.name != '/ui-preview/$id') {
    // The owner guards duplicate pushes until route completion.
    unawaited(scope.open(context, id));
  }
  return true;
}

void openUiPreviewOr(BuildContext context, String id, VoidCallback fallback) {
  if (!tryOpenUiPreview(context, id)) fallback();
}

void openUiPreviewTabOr(
  BuildContext context,
  String tab,
  VoidCallback fallback,
) {
  final id = switch (tab) {
    'habitat' => '02',
    'records' => '08',
    'pets' => '06-0',
    'profile' => '09',
    _ => '',
  };
  openUiPreviewOr(context, id, fallback);
}
