// Run only as an explicitly selected Debug test target on a local emulator.
// This driver wraps the real preview app; it does not replace feature widgets.
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tail_friends/core/design_system/font_license.dart';
import 'package:tail_friends/core/design_system/design_system.dart';
import 'package:tail_friends/core/debug_preview/ui_preview_navigation.dart';
import 'package:tail_friends/features/ui_preview/ui_preview_catalog.dart';
import 'package:tail_friends/main.dart' as app;

final _navigatorKey = GlobalKey<NavigatorState>();
final _errors = <String>[];
String _screen = '';

void _walk(Element root, void Function(Element) action) {
  action(root);
  root.visitChildren((e) => _walk(e, action));
}

NavigatorState _navigator() {
  return _navigatorKey.currentState!;
}

bool _visible(Element element) {
  var visible = element.mounted;
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget case Offstage(offstage: true)) visible = false;
    return visible;
  });
  return visible;
}

Future<void> _frame() async {
  await Future<void>.delayed(const Duration(milliseconds: 600));
  await WidgetsBinding.instance.endOfFrame;
}

Map<String, Object?> _status() {
  final assets = <Map<String, Object?>>[];
  final texts = <String>[];
  final inputs = <String>[];
  _walk(_navigatorKey.currentContext! as Element, (e) {
    if (!_visible(e)) return;
    final w = e.widget;
    if (w is Text && w.data != null) texts.add(w.data!);
    if (w is EditableText) inputs.add(w.controller.text);
    String? path;
    if (w is SvgPicture && w.bytesLoader is SvgAssetLoader) {
      path = (w.bytesLoader as SvgAssetLoader).assetName;
    } else if (w is Image && w.image is AssetImage) {
      path = (w.image as AssetImage).assetName;
    }
    if (path == null) return;
    final box = e.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    final offset = box.localToGlobal(Offset.zero);
    assets.add({
      'path': path,
      'x': offset.dx,
      'y': offset.dy,
      'width': box.size.width,
      'height': box.size.height,
    });
  });
  return {
    'screen': _screen,
    'errors': List<String>.of(_errors),
    'texts': texts,
    'input_values': inputs,
    'keyboard_bottom': MediaQuery.viewInsetsOf(
      _navigatorKey.currentContext!,
    ).bottom,
    'assets': assets,
  };
}

Future<ServiceExtensionResponse> _command(Map<String, String> args) async {
  try {
    switch (args['action']) {
      case 'bounds':
        Rect? bounds;
        _walk(_navigatorKey.currentContext! as Element, (element) {
          if (!_visible(element) ||
              element.widget.key != ValueKey<String>(args['key']!)) {
            return;
          }
          final box = element.findRenderObject();
          if (box is RenderBox && box.attached && box.hasSize) {
            bounds = box.localToGlobal(Offset.zero) & box.size;
          }
        });
        return ServiceExtensionResponse.result(
          jsonEncode({'x': bounds?.center.dx, 'y': bounds?.center.dy}),
        );
      case 'open':
        _navigator().popUntil((r) => r.isFirst);
        await _frame();
        _errors.clear();
        _screen = args['id']!;
        final entry = uiPreviewCatalog.singleWhere((e) => e.id == _screen);
        unawaited(
          _navigator().push<void>(
            MaterialPageRoute<void>(
              settings: RouteSettings(name: '/ui-preview/$_screen'),
              builder: entry.builder,
            ),
          ),
        );
        await _frame();
      case 'scroll':
        final scrolls = <ScrollableState>[];
        _walk(_navigatorKey.currentContext! as Element, (e) {
          if (!_visible(e)) return;
          if (e is StatefulElement && e.state is ScrollableState) {
            final s = e.state as ScrollableState;
            if (axisDirectionToAxis(s.axisDirection) != Axis.vertical ||
                !s.position.hasContentDimensions ||
                !s.position.maxScrollExtent.isFinite ||
                e.findAncestorWidgetOfExactType<ListWheelScrollView>() !=
                    null) {
              return;
            }
            scrolls.add(s);
          }
        });
        if (scrolls.isNotEmpty) {
          final s = scrolls.last;
          s.position.jumpTo(
            s.position.maxScrollExtent * double.parse(args['fraction'] ?? '1'),
          );
        }
        await _frame();
      case 'assets':
        final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
        final paths = args['paths'] == null
            ? manifest.listAssets()
            : (jsonDecode(args['paths']!) as List).cast<String>();
        final missing = <Map<String, String>>[];
        final empty = <String>[];
        for (final path in paths) {
          try {
            final bytes = await rootBundle.load(path);
            if (bytes.lengthInBytes == 0) empty.add(path);
          } catch (error) {
            missing.add({'path': path, 'error': '$error'});
          }
        }
        return ServiceExtensionResponse.result(
          jsonEncode({
            'manifest': manifest.listAssets(),
            'missing': missing,
            'empty': empty,
          }),
        );
      case 'svg':
        final paths = (jsonDecode(args['paths']!) as List).cast<String>();
        final results = <Map<String, Object?>>[];
        for (final path in paths) {
          try {
            final picture = await vg.loadPicture(SvgAssetLoader(path), null);
            final recorder = ui.PictureRecorder();
            final canvas = Canvas(recorder);
            canvas.scale(32 / picture.size.width, 32 / picture.size.height);
            canvas.drawPicture(picture.picture);
            final raster = recorder.endRecording();
            final image = await raster.toImage(32, 32);
            final data = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            var ink = 0;
            for (var i = 3; i < data!.lengthInBytes; i += 4) {
              if (data.getUint8(i) > 0) ink++;
            }
            results.add({
              'path': path,
              'ink': ink,
              'width': picture.size.width,
              'height': picture.size.height,
            });
            image.dispose();
            raster.dispose();
            picture.picture.dispose();
          } catch (error) {
            results.add({'path': path, 'error': '$error'});
          }
        }
        return ServiceExtensionResponse.result(
          jsonEncode({'results': results}),
        );
    }
    return ServiceExtensionResponse.result(jsonEncode(_status()));
  } catch (error, stack) {
    return ServiceExtensionResponse.result(
      jsonEncode({'driverError': '$error', 'stack': '$stack'}),
    );
  }
}

void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  WidgetsFlutterBinding.ensureInitialized();
  registerDesignSystemLicenses();
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    _errors.add(details.exceptionAsString());
    original?.call(details); // Keep the actual error visible; never hide it.
  };
  registerExtension('ext.tail.visualAudit', (_, args) => _command(args));
  runApp(
    MaterialApp(
      navigatorKey: _navigatorKey,
      theme: AppTheme.mist,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => UiPreviewNavigationScope(
        ids: uiPreviewCatalog.map((e) => e.id).toSet(),
        open: (context, id) async {
          final entry = uiPreviewCatalog.singleWhere((e) => e.id == id);
          await Navigator.of(
            context,
          ).push<void>(MaterialPageRoute<void>(builder: entry.builder));
        },
        child: child!,
      ),
      home: const Scaffold(
        body: Center(child: Text('Debug native visual audit')),
      ),
    ),
  );
}
