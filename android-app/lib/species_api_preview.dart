import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/network/api_client.dart';
import 'core/network/api_configuration.dart';
import 'features/pets/data/species_repository.dart';
import 'features/pets/presentation/pet_registration_screen.dart';
import 'main.dart' as app;

void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  runApp(MaterialApp(theme: AppTheme.mist, home: const _SpeciesApiPreview()));
}

class _SpeciesApiPreview extends StatefulWidget {
  const _SpeciesApiPreview();
  @override
  State<_SpeciesApiPreview> createState() => _SpeciesApiPreviewState();
}

class _SpeciesApiPreviewState extends State<_SpeciesApiPreview> {
  ApiClient? _client;
  ApiSpeciesRepository? _repository;
  String? _configurationError;
  bool _approved = false;
  @override
  void dispose() {
    _client?.close(force: true);
    super.dispose();
  }

  void _open() {
    try {
      final configuration = ApiConfiguration.fromEnvironment();
      if (configuration.environment != ApiEnvironment.development) {
        throw StateError('Development preview only.');
      }
      final client = ApiClient(configuration: configuration);
      setState(() {
        _client = client;
        _repository = ApiSpeciesRepository(client);
        _approved = true;
      });
    } catch (_) {
      setState(
        () =>
            _configurationError = '승인된 개발 서버 환경 설정이 필요합니다. 예시 목록으로 대체하지 않습니다.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_approved) {
      return PetRegistrationScreen(
        speciesRepository: _repository!,
        onSpeciesSelected: (selection) {
          final identity = selection.isCustom
              ? '직접 입력 · 서버 ID 없음'
              : '서버 ID ${selection.serverId}';
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('${selection.name} · $identity')),
            );
        },
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '개발 서버의 공개 종 목록만 조회합니다. 실제 로그인·개체 저장은 실행하지 않습니다. 승인된 개발 서버 주소를 설정한 뒤 확인해 주세요.',
              ),
              if (_configurationError != null) Text(_configurationError!),
              TextButton(onPressed: _open, child: const Text('개발 서버 종 목록 확인')),
            ],
          ),
        ),
      ),
    );
  }
}
