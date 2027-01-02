import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/network/app_api_scope.dart';
import '../../../core/design_system/widgets/app_glass_surface.dart';
import '../data/weight_repository.dart';

/// Uses authenticated measurements only; preview fixtures stay in their screen.
class AnimalWeightCard extends StatefulWidget {
  const AnimalWeightCard({required this.animalId, super.key});
  final int animalId;
  @override
  State<AnimalWeightCard> createState() => _AnimalWeightCardState();
}

class _AnimalWeightCardState extends State<AnimalWeightCard> {
  CancelToken? _token;
  Object? _session;
  List<WeightMeasurement> _points = const [];
  bool _loading = false, _failed = false;
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = AppApiScope.authOf(context);
    final session = auth?.canUseApis == true ? auth!.sessionIdentity : null;
    if (identical(_session, session)) return;
    _session = session;
    _points = const [];
    _loading = false;
    _failed = false;
    _token?.cancel();
    _generation++;
    if (session != null) {
      scheduleMicrotask(() {
        if (mounted) unawaited(_load());
      });
    }
  }

  @override
  void didUpdateWidget(AnimalWeightCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animalId != oldWidget.animalId) {
      _token?.cancel();
      _generation++;
      _points = const [];
      _loading = false;
      scheduleMicrotask(() {
        if (mounted) unawaited(_load());
      });
    }
  }

  Future<void> _load() async {
    if (_loading && _token?.isCancelled == false) return;
    final auth = AppApiScope.authOf(context);
    final session = _session;
    if (auth?.canUseApis != true || session == null) return;
    final generation = ++_generation;
    final token = CancelToken();
    _token = token;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final points = await WeightRepository(
        auth!.runtime.authenticatedClient,
        isAuthenticated: () =>
            auth.canUseApis && identical(auth.sessionIdentity, session),
      ).load(widget.animalId, cancelToken: token);
      if (!mounted ||
          token.isCancelled ||
          generation != _generation ||
          !identical(session, _session)) {
        return;
      }
      setState(() {
        _points = points;
        _loading = false;
      });
    } catch (_) {
      if (!mounted ||
          token.isCancelled ||
          generation != _generation ||
          !identical(session, _session)) {
        return;
      }
      setState(() {
        _failed = true;
        _loading = false;
        _points = const [];
      });
    }
  }

  @override
  void dispose() {
    _token?.cancel();
    _generation++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppGlassSurface(
    borderRadius: BorderRadius.circular(22),
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('체중 변화', style: TextStyle(fontFamily: 'Jua', fontSize: 13)),
        const SizedBox(height: 12),
        if (_session == null)
          const Text('로그인 후 체중 기록을 확인할 수 있어요.')
        else if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_failed) ...[
          const Text('체중 기록을 불러오지 못했어요.'),
          TextButton(onPressed: _load, child: const Text('다시 시도')),
        ] else if (_points.isEmpty)
          const Text('체중 기록이 없어요.')
        else ...[
          Text(
            '최근 ${_points.last.value}g',
            style: const TextStyle(fontFamily: 'Jua'),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: '체중 측정 ${_points.length}건, 최근 ${_points.last.value}그램',
            child: SizedBox(
              height: 100,
              child: CustomPaint(painter: _WeightPainter(_points)),
            ),
          ),
          Text(
            '${_points.first.date.toIso8601String().substring(0, 10)} – ${_points.last.date.toIso8601String().substring(0, 10)}',
          ),
        ],
      ],
    ),
  );
}

class _WeightPainter extends CustomPainter {
  _WeightPainter(this.points);
  final List<WeightMeasurement> points;
  @override
  void paint(Canvas canvas, Size size) {
    final values = points.map((p) => p.value);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final start = points.first.date.millisecondsSinceEpoch;
    final span = points.last.date.millisecondsSinceEpoch - start;
    final paint = Paint()
      ..color = const Color(0xFF2F6B57)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final x = span == 0
          ? size.width / 2
          : (point.date.millisecondsSinceEpoch - start) / span * size.width;
      final y = high == low
          ? size.height / 2
          : 4 + (high - point.value) / (high - low) * (size.height - 8);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(
        Offset(x, y),
        2,
        Paint()..color = const Color(0xFF2F6B57),
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WeightPainter oldDelegate) =>
      oldDelegate.points != points;
}
