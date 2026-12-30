import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/network/app_api_scope.dart';
import '../../home/presentation/home_screen.dart';
import '../../pets/presentation/animal_list_screen.dart';
import '../../habitat/presentation/enclosure_list_screen.dart';
import '../../guide/presentation/husbandry_guide_screen.dart';
import 'auth_controller.dart';
import 'login_screen.dart';
import 'privacy_consent_sheet.dart';

/// This navigator is replaced on session transitions, removing old private routes.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthController? _controller;
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Object? _navigatorIdentity;
  bool? _navigatorReady;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = AppApiScope.authOf(context);
    if (identical(_controller, next)) return;
    _controller?.removeListener(_changed);
    _controller = next;
    next?.addListener(_changed);
    scheduleMicrotask(() {
      if (mounted && identical(_controller, next)) unawaited(next?.restore());
    });
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c == null) return const LoginScreen();
    if (_navigatorReady != c.canUseApis ||
        !identical(_navigatorIdentity, c.sessionIdentity)) {
      _navigatorReady = c.canUseApis;
      _navigatorIdentity = c.sessionIdentity;
      _navigatorKey = GlobalKey<NavigatorState>();
    }
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) {
        if (_navigatorKey.currentState?.canPop() == true) {
          _navigatorKey.currentState!.pop();
        }
      },
      child: Navigator(
        key: _navigatorKey,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ListenableBuilder(
            listenable: c,
            builder: (context, _) => c.canUseApis
                ? switch (settings.name) {
                    '/animals' => const AnimalListScreen(),
                    '/enclosures' => const EnclosureListScreen(),
                    '/species-guide' => const HusbandryGuideScreen.service(),
                    _ => _root(c),
                  }
                : _root(c),
          ),
        ),
      ),
    );
  }

  Widget _root(AuthController c) {
    if (c.canUseApis) return const HomeScreen();
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: c.phase == AuthPhase.consent
                ? SafeArea(
                    child: PrivacyConsentSheet.service(
                      onSubmit: c.saveConsents,
                      busy: c.consentBusy,
                    ),
                  )
                : LoginScreen(
                    onLogin: c.login,
                    busy: c.busy || c.cleanupRequired,
                  ),
          ),
          if (c.busy || c.consentBusy) const LinearProgressIndicator(),
          if (c.message != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(c.message!, key: const ValueKey('auth_message')),
              ),
            ),
          if (c.phase == AuthPhase.error)
            TextButton(onPressed: c.restore, child: const Text('세션 다시 확인')),
          if (c.phase == AuthPhase.consent ||
              c.phase == AuthPhase.error ||
              c.cleanupRequired)
            TextButton(
              onPressed: c.busy ? null : c.logout,
              child: const Text('로그인 취소 및 세션 정리'),
            ),
        ],
      ),
    );
  }
}
