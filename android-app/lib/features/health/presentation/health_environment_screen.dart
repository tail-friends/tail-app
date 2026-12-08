import '../../../core/debug_preview/ui_preview_navigation.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../../auth/presentation/login_screen.dart';

const healthEnvironmentPreviewNotice =
    '이 화면은 Figma 디자인 미리보기입니다. 개체, 오늘 시각, 온습도, 경고, 적정 범위와 그래프는 모두 예시입니다. 실제 측정이나 센서 연결, 건강 판단, 기록 조회·저장·알림은 실행되지 않습니다. 표시된 범위를 실제 개체의 사육 기준으로 적용하지 않습니다.';
const healthEnvironmentRecordNotice = '온습도 기록 기능은 아직 연결되지 않았습니다.';
final _previewNavigators = Expando<bool>();

Future<void> showHealthEnvironmentPreview(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return;
  final navigator = Navigator.of(context);
  if (_previewNavigators[navigator] == true) return;
  _previewNavigators[navigator] = true;
  try {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('디자인 미리보기'),
        scrollable: true,
        content: const Text(healthEnvironmentPreviewNotice),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('미리보기 열기'),
          ),
        ],
      ),
    );
    if (accepted != true || !context.mounted || !navigator.mounted) return;
    final route = MaterialPageRoute<void>(
      builder: (_) => const HealthEnvironmentScreen.preview(),
    );
    await navigator.push(route);
    await route.completed;
  } finally {
    _previewNavigators[navigator] = false;
  }
}

// Static Figma display samples, not measurements, species targets or API fields.
const _metrics = [
  (label: '핫존', value: '31.5', unit: '°C'),
  (label: '쿨존', value: '22.0', unit: '°C'),
  (label: '습도', value: '38', unit: '%'),
];
const _logs = [
  (date: '10월 20일', value: '31.5 / 22.0°C · 38%'),
  (date: '10월 19일', value: '31.0 / 23.5°C · 36%'),
  (date: '10월 18일', value: '30.5 / 25.0°C · 35%'),
];
const _tabs = ['경고', '사진 체크', '진료', '온습도'];

class HealthEnvironmentScreen extends StatefulWidget {
  const HealthEnvironmentScreen.preview({super.key});
  @override
  State<HealthEnvironmentScreen> createState() => _EnvironmentState();
}

class _EnvironmentState extends State<HealthEnvironmentScreen> {
  static const _green = Color(0xFF2F6B57);
  static const _ink = Color(0xFF2B2A26);
  static const _muted = Color(0xFF736E65);
  static const _secondary = Color(0xFF6B675E);
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  bool _leaving = false;

  TextStyle _style(double size, double height, [Color color = _ink]) =>
      AppTypography.bodyRegular.copyWith(
        fontFamily: 'Jua',
        fontSize: size,
        height: height / size,
        color: color,
        letterSpacing: size == 22 ? -0.3 : 0,
      );

  void _notice(String message) {
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
      );
  }

  void _back() {
    if (_leaving) return;
    _leaving = true;
    _messenger.currentState?.removeCurrentSnackBar();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const LoginScreen();
    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ScaffoldMessenger(
          key: _messenger,
          child: Scaffold(
            backgroundColor: const Color(0xFFFAF7F0),
            body: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Image.asset(
                    'assets/images/batch_cleaning_background.png',
                    fit: BoxFit.fitWidth,
                    excludeFromSemantics: true,
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    key: const ValueKey('environment_scroll'),
                    padding: EdgeInsets.fromLTRB(
                      24,
                      math.max(4, 58 - MediaQuery.paddingOf(context).top),
                      24,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 18),
                        _tabBar(),
                        const SizedBox(height: 18),
                        _current(),
                        const SizedBox(height: 18),
                        _week(),
                        const SizedBox(height: 18),
                        _history(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
    key: const ValueKey('environment_header'),
    children: [
      Semantics(
        label: '뒤로가기',
        button: true,
        excludeSemantics: true,
        onTap: _back,
        child: GestureDetector(
          key: const ValueKey('environment_back'),
          behavior: HitTestBehavior.opaque,
          onTap: _back,
          child: SizedBox(
            width: 50,
            height: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppGlassSurface(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox.square(
                  dimension: 36,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/terms_chevron_left.svg',
                      width: 16,
                      height: 16,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            '건강 관리',
            textAlign: TextAlign.center,
            style: _style(14, 20),
          ),
        ),
      ),
      Semantics(
        label: '기록',
        button: true,
        excludeSemantics: true,
        onTap: () => openUiPreviewOr(
          context,
          '05-f',
          () => _notice(healthEnvironmentRecordNotice),
        ),
        child: GestureDetector(
          key: const ValueKey('environment_record'),
          behavior: HitTestBehavior.opaque,
          onTap: () => openUiPreviewOr(
            context,
            '05-f',
            () => _notice(healthEnvironmentRecordNotice),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: AppGlassSurface(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  width: 50,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Text(
                      '기록',
                      textAlign: TextAlign.center,
                      style: _style(12, 17, _secondary),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _tabBar() => AppGlassSurface(
    key: const ValueKey('environment_tabs'),
    borderRadius: BorderRadius.circular(999),
    gradient: AppColors.glassSoftGradient,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: Semantics(
                key: ValueKey('environment_tab_$i'),
                label: _tabs[i],
                button: true,
                selected: i == 3,
                excludeSemantics: true,
                onTap: () {
                  if (i != 3) {
                    openUiPreviewOr(
                      context,
                      const ['11', '11-0', '11-3', '11-4'][i],
                      () => _notice('다른 탭은 아직 연결되지 않았습니다.'),
                    );
                  }
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (i != 3) {
                      openUiPreviewOr(
                        context,
                        const ['11', '11-0', '11-3', '11-4'][i],
                        () => _notice('다른 탭은 아직 연결되지 않았습니다.'),
                      );
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 45),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Container(
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(
                          vertical: i == 3 ? 9 : 10,
                        ),
                        decoration: i == 3
                            ? BoxDecoration(
                                color: _green,
                                border: Border.all(
                                  color: const Color(0xE6E6E1D6),
                                ),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A3D2E1F),
                                    offset: Offset(0, 2),
                                    blurRadius: 8,
                                  ),
                                ],
                              )
                            : null,
                        child: Text(
                          _tabs[i],
                          textAlign: TextAlign.center,
                          style: _style(12, 17, i == 3 ? Colors.white : _muted),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _glass(String key, EdgeInsets padding, Widget child) =>
      AppGlassSurface(
        key: ValueKey(key),
        borderRadius: BorderRadius.circular(22),
        gradient: AppColors.glassSoftGradient,
        padding: padding,
        boxShadow: const [
          BoxShadow(
            color: Color(0x143D3329),
            offset: Offset(0, 12),
            blurRadius: 32,
          ),
        ],
        child: child,
      );

  Widget _current() => _glass(
    'environment_current',
    const EdgeInsets.all(19),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final time = Text(
              '욱이 사육장 · 오늘 오전 9:00',
              style: _style(11, 16, _muted),
            );
            final badge = Semantics(
              label: '디자인 예시 경고: 쿨존 낮음',
              excludeSemantics: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E2C2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  child: Text('쿨존 낮음', style: _style(11, 16, _green)),
                ),
              ),
            );
            if (MediaQuery.textScalerOf(context).scale(11) > 13.2) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  time,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: badge),
                ],
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: time),
                const SizedBox(width: 8),
                badge,
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (MediaQuery.textScalerOf(context).scale(22) > 26.4) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _metrics.length; i++) ...[
                    if (i != 0) const SizedBox(height: 10),
                    _metric(i),
                  ],
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _metrics.length; i++) ...[
                  if (i != 0) const SizedBox(width: 10),
                  Expanded(child: _metric(i)),
                ],
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _metric(int index) {
    final example = _metrics[index];
    final content = Padding(
      padding: EdgeInsets.symmetric(vertical: index == 1 ? 12 : 13),
      child: Column(
        children: [
          Text(
            example.label,
            style: _style(
              11,
              16,
              index == 1 ? const Color(0xFF555149) : _muted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  example.value,
                  style: _style(22, 26, index == 1 ? _green : _ink),
                ),
                const SizedBox(width: 2),
                Text(
                  example.unit,
                  style: _style(
                    11,
                    16,
                    index == 1 ? const Color(0xFF555149) : _secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label: '디자인 예시 ${example.label}: ${example.value}${example.unit}',
      excludeSemantics: true,
      child: index == 1
          ? DecoratedBox(
              key: ValueKey('environment_metric_$index'),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E2C2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: content,
            )
          : AppGlassSurface(
              key: ValueKey('environment_metric_$index'),
              borderRadius: BorderRadius.circular(14),
              child: content,
            ),
    );
  }

  Widget _week() => _glass(
    'environment_week',
    const EdgeInsets.all(19),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('최근 7일 · 쿨존 온도', style: _style(12, 17, _secondary)),
        const SizedBox(height: 10),
        Semantics(
          label: '디자인 예시 최근 7일 쿨존 온도 그래프. 실제 측정이 아닙니다.',
          excludeSemantics: true,
          child: AspectRatio(
            key: const ValueKey('environment_graph'),
            aspectRatio: 304 / 90,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 304,
                height: 90,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 20,
                      child: SvgPicture.asset(
                        'assets/images/health_environment_band.svg',
                        width: 304,
                        height: 30,
                      ),
                    ),
                    Positioned(
                      left: 7.2,
                      top: 32.3,
                      child: SvgPicture.asset(
                        'assets/images/health_environment_line.svg',
                        width: 287.618,
                        height: 38.454,
                      ),
                    ),
                    Positioned(
                      left: 290.05,
                      top: 66,
                      child: SvgPicture.asset(
                        'assets/images/health_environment_dot.svg',
                        width: 7.94771,
                        height: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('초록 띠는 적정 범위(24–27°C)예요', style: _style(11, 16, _muted)),
      ],
    ),
  );

  Widget _history() => _glass(
    'environment_logs',
    const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
    Column(
      children: [
        for (var i = 0; i < _logs.length; i++) ...[
          if (i != 0)
            const Divider(height: 1, thickness: 1, color: Color(0xFFE6E1D6)),
          Semantics(
            label: '디자인 예시 기록: ${_logs[i].date}, ${_logs[i].value}',
            excludeSemantics: true,
            child: Padding(
              key: ValueKey('environment_log_$i'),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final date = Text(_logs[i].date, style: _style(13, 18));
                  final value = Text(
                    _logs[i].value,
                    style: _style(13, 18, _secondary),
                  );
                  if (constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(13) > 15.6) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        date,
                        const SizedBox(height: 8),
                        Align(alignment: Alignment.centerRight, child: value),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: date),
                      const SizedBox(width: 12),
                      value,
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
