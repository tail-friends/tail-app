import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/network/app_api_scope.dart';
import '../data/today_repository.dart';
import 'today_tasks_screen.dart';

class TodayTasksService extends StatefulWidget {
  const TodayTasksService({super.key});
  @override
  State<TodayTasksService> createState() => _TodayTasksServiceState();
}

class _TodayTasksServiceState extends State<TodayTasksService> {
  Object? _session;
  CancelToken? _token;
  TodaySnapshot? _data;
  bool _failed = false;
  int _generation = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = AppApiScope.authOf(context);
    final session = auth?.canUseApis == true ? auth!.sessionIdentity : null;
    if (identical(session, _session)) return;
    _session = session;
    _token?.cancel();
    _token = null;
    _generation++;
    _data = null;
    _failed = false;
    if (session != null) {
      scheduleMicrotask(() {
        if (mounted) unawaited(_load());
      });
    }
  }

  Future<void> _load() async {
    if (_token != null) return;
    final auth = AppApiScope.authOf(context);
    final session = _session;
    if (auth?.canUseApis != true || session == null) return;
    final token = CancelToken();
    final generation = ++_generation;
    _token = token;
    setState(() {
      _failed = false;
      _data = null;
    });
    try {
      final data = await TodayRepository(
        auth!.runtime.authenticatedClient,
        isAuthenticated: () =>
            auth.canUseApis && identical(session, auth.sessionIdentity),
      ).load(cancelToken: token);
      if (!mounted || token.isCancelled || generation != _generation) return;
      setState(() {
        _data = data;
      });
    } catch (_) {
      if (!mounted || token.isCancelled || generation != _generation) return;
      setState(() {
        _failed = true;
      });
    } finally {
      if (identical(_token, token)) _token = null;
    }
  }

  @override
  void dispose() {
    _token?.cancel();
    _generation++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_data case final data?) return TodayTasksScreen.data(data);
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppBar(title: const Text('오늘 할 일')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_session == null)
                  const Text('로그인 후 오늘 할 일을 확인할 수 있어요.')
                else if (_failed) ...[
                  const Text('오늘 할 일을 불러오지 못했어요.'),
                  TextButton(onPressed: _load, child: const Text('다시 시도')),
                ] else
                  const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
